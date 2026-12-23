// Kleis Graph Editor — Domain-Agnostic
//
// Graph editor for building graph() EditorNode ASTs.
// Component definitions are loaded from /api/templates at startup.
// Any .kleist template with "ports" metadata becomes a graph-editable component.
//
// Data model:
//   - Components: typed entities with ports placed at (x,y) on canvas
//   - Nets: sets of connected ports (rows in the incidence matrix)
//   - Incidence matrix: signed sparse COO (nets x ports)

// ---------------------------------------------------------------------------
// Component definitions — loaded from server at init
// ---------------------------------------------------------------------------

import { mountExplorer } from './graphExplorer.js';

let COMPONENT_DEFS = {};
let PALETTE_SECTIONS = [];

const DOMAIN_FILTER = new URLSearchParams(window.location.search).get('domain');

const domainConfig = {
    routing_mode: 'orthogonal',
    junction_style: 'dot',
    multi_port_strategy: 'trunk_branch',
    edge_decoration: 'none',
    edge_direction: 'undirected',
};

function parsePorts(portStr) {
    const ports = {};
    for (const segment of portStr.split(';')) {
        const [name, coords] = segment.split(':');
        if (!name || !coords) continue;
        const [x, y] = coords.split(',').map(Number);
        ports[name.trim()] = [x, y];
    }
    return ports;
}

function parseParams(paramStr) {
    if (!paramStr) return [];
    const params = [];
    for (const segment of paramStr.split(';')) {
        const parts = segment.split(':');
        if (parts.length < 3) continue;
        const [name, type, defaultVal] = parts.map(s => s.trim());
        params.push({
            name,
            type,
            default: type === 'int' ? parseInt(defaultVal, 10) : parseFloat(defaultVal),
        });
    }
    return params;
}

function categoryLabel(cat) {
    const suffix = cat.split('_').slice(1).join(' ');
    return suffix.charAt(0).toUpperCase() + suffix.slice(1);
}

async function loadComponentDefs() {
    const res = await fetch('/api/templates');
    const templates = await res.json();

    COMPONENT_DEFS = {};
    const sectionMap = {};

    for (const t of templates) {
        const meta = t.metadata || {};

        if (t.name.startsWith('__domain_')) {
            if (DOMAIN_FILTER && !t.name.includes(DOMAIN_FILTER)) continue;
            for (const key of Object.keys(domainConfig)) {
                if (meta[key]) domainConfig[key] = meta[key];
            }
            for (const key of Object.keys(meta)) {
                if (key.startsWith('verify_') || key.startsWith('sim_')) domainConfig[key] = meta[key];
            }
            continue;
        }

        if (!meta.ports) continue;

        const cat = t.category || 'other';
        if (DOMAIN_FILTER && !cat.startsWith(DOMAIN_FILTER)) continue;

        COMPONENT_DEFS[t.name] = {
            label: t.glyph || t.name,
            svg: t.svg ? `/${t.svg}` : null,
            w: Number.parseInt(meta.graph_width, 10) || 64,
            h: Number.parseInt(meta.graph_height, 10) || 32,
            ports: parsePorts(meta.ports),
            params: parseParams(meta.params),
            componentType: meta.component_type || null,
            causalityType: meta.causality_type || null,
            showState: meta.show_state === 'true',
            stateParam: meta.state_param || null,
            stateStyle: meta.state_style || 'value',
        };

        if (!sectionMap[cat]) sectionMap[cat] = [];
        sectionMap[cat].push(t.name);
    }

    PALETTE_SECTIONS = Object.entries(sectionMap).map(([cat, items]) => ({
        title: categoryLabel(cat),
        items,
    }));
}

// ---------------------------------------------------------------------------
// Graph state
// ---------------------------------------------------------------------------

let nextComponentId = 0;
let nextNetId = 0;

const graphState = {
    components: [],   // { id, type, x, y, rotation, params: {name: value} }
    nets: [],         // { id, label, connections: [{componentId, portName}] }
};

let interactionMode = 'place';   // 'place' | 'connect' | 'move'
let selectedPaletteType = null;
let selectedComponentId = null;
let selectedNetId = null;
let connectStartPort = null;      // { componentId, portName, x, y }
let dragState = null;             // { componentId, offsetX, offsetY }
let wireDragState = null;         // { netId, axis, mode, wpIndices, startMouse, startValues }

// ---------------------------------------------------------------------------
// DOM references
// ---------------------------------------------------------------------------

const canvas = document.getElementById('graphCanvas');
const canvasContainer = document.getElementById('canvasContainer');
const componentsLayer = document.getElementById('componentsLayer');
const wiresLayer = document.getElementById('wiresLayer');
const simOverlayLayer = document.getElementById('simOverlayLayer');
const previewLayer = document.getElementById('previewLayer');
const palettePanel = document.getElementById('palettePanel');
const outputContent = document.getElementById('outputContent');
const statusBar = document.getElementById('statusBar');
const gridRect = document.getElementById('gridRect');
const showComponentIds = document.getElementById('showComponentIds');
const componentIdsLayer = document.getElementById('componentIdsLayer');
const zoomIndicator = document.getElementById('zoomIndicator');

// ---------------------------------------------------------------------------
// Pan & Zoom state
// ---------------------------------------------------------------------------

const viewState = { x: 0, y: 0, zoom: 1 };
const ZOOM_MIN = 0.25;
const ZOOM_MAX = 4;
const ZOOM_STEP = 0.1;
let panState = null; // { startClientX, startClientY, startViewX, startViewY }
let spaceHeld = false;

function applyViewBox() {
    const rect = canvasContainer.getBoundingClientRect();
    if (rect.width === 0 || rect.height === 0) return;
    const w = rect.width / viewState.zoom;
    const h = rect.height / viewState.zoom;
    canvas.setAttribute('viewBox', `${viewState.x} ${viewState.y} ${w} ${h}`);
    gridRect.setAttribute('x', viewState.x - 200);
    gridRect.setAttribute('y', viewState.y - 200);
    gridRect.setAttribute('width', w + 400);
    gridRect.setAttribute('height', h + 400);
    scheduleComponentIds();
    if (zoomIndicator) zoomIndicator.textContent = `${Math.round(viewState.zoom * 100)}%`;
}

function zoomAtPoint(clientX, clientY, newZoom) {
    newZoom = Math.max(ZOOM_MIN, Math.min(ZOOM_MAX, newZoom));
    const rect = canvasContainer.getBoundingClientRect();
    const mouseXFrac = (clientX - rect.left) / rect.width;
    const mouseYFrac = (clientY - rect.top) / rect.height;
    const oldW = rect.width / viewState.zoom;
    const oldH = rect.height / viewState.zoom;
    const newW = rect.width / newZoom;
    const newH = rect.height / newZoom;
    viewState.x += (oldW - newW) * mouseXFrac;
    viewState.y += (oldH - newH) * mouseYFrac;
    viewState.zoom = newZoom;
    applyViewBox();
}

function fitToContent() {
    if (graphState.components.length === 0) {
        viewState.x = 0;
        viewState.y = 0;
        viewState.zoom = 1;
        applyViewBox();
        return;
    }
    let minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity;
    for (const comp of graphState.components) {
        const { w, h } = getComponentSize(comp);
        minX = Math.min(minX, comp.x);
        minY = Math.min(minY, comp.y);
        maxX = Math.max(maxX, comp.x + w);
        maxY = Math.max(maxY, comp.y + h);
    }
    const pad = 60;
    const contentW = maxX - minX + pad * 2;
    const contentH = maxY - minY + pad * 2;
    const rect = canvasContainer.getBoundingClientRect();
    const scaleX = rect.width / contentW;
    const scaleY = rect.height / contentH;
    viewState.zoom = Math.max(ZOOM_MIN, Math.min(ZOOM_MAX, Math.min(scaleX, scaleY)));
    viewState.x = minX - pad;
    viewState.y = minY - pad;
    applyViewBox();
}

// ---------------------------------------------------------------------------
// Palette
// ---------------------------------------------------------------------------

function buildPalette() {
    palettePanel.innerHTML = '';
    for (const section of PALETTE_SECTIONS) {
        const div = document.createElement('div');
        div.className = 'palette-section';
        div.innerHTML = `<h3>${section.title}</h3><div class="palette-grid"></div>`;
        const grid = div.querySelector('.palette-grid');
        for (const type of section.items) {
            const def = COMPONENT_DEFS[type];
            if (!def) continue;
            const item = document.createElement('div');
            item.className = 'palette-item' + (type === selectedPaletteType ? ' selected' : '');
            item.dataset.type = type;
            item.innerHTML = `<img src="${def.svg}" alt="${type}"><span>${def.label}</span>`;
            item.addEventListener('click', () => selectPaletteItem(type));
            grid.appendChild(item);
        }
        palettePanel.appendChild(div);
    }
}

function selectPaletteItem(type) {
    selectedPaletteType = type;
    document.querySelectorAll('.palette-item').forEach(el => {
        el.classList.toggle('selected', el.dataset.type === type);
    });
    setMode('place');
    updateStatus();
}

// ---------------------------------------------------------------------------
// Property Panel — edit component parameters
// ---------------------------------------------------------------------------

function updatePropertyPanel() {
    const content = document.getElementById('propertyContent');
    if (!content) return;

    if (!selectedComponentId) {
        content.innerHTML = '<span class="empty-msg">Select a component</span>';
        return;
    }

    const comp = graphState.components.find(c => c.id === selectedComponentId);
    if (!comp) {
        content.innerHTML = '<span class="empty-msg">Select a component</span>';
        return;
    }

    const def = COMPONENT_DEFS[comp.type];
    if (!def || !def.params || def.params.length === 0) {
        content.innerHTML = `<span class="empty-msg">${comp.type} — no parameters</span>`;
        return;
    }

    if (!comp.params) comp.params = {};

    let html = '';
    for (const p of def.params) {
        const val = comp.params[p.name] ?? p.default;
        const step = p.type === 'int' ? '1' : 'any';
        html += `<div class="prop-row">
            <label>${p.name}</label>
            <input type="number" step="${step}" value="${val}"
                   data-comp-id="${comp.id}" data-param="${p.name}" data-ptype="${p.type}">
            <span class="prop-type">${p.type}</span>
        </div>`;
    }
    content.innerHTML = html;

    content.querySelectorAll('input[type="number"]').forEach(input => {
        input.addEventListener('change', (e) => {
            const c = graphState.components.find(c => c.id === e.target.dataset.compId);
            if (!c) return;
            if (!c.params) c.params = {};
            const raw = e.target.value;
            c.params[e.target.dataset.param] = e.target.dataset.ptype === 'int'
                ? parseInt(raw, 10) : parseFloat(raw);
            updateOutput();
        });
    });
}

// ---------------------------------------------------------------------------
// Verify — generic data-driven structural checks from domainConfig.verify_*
// ---------------------------------------------------------------------------

function verifyGraph() {
    const results = [];

    const compTypes = graphState.components.map(c => {
        const def = COMPONENT_DEFS[c.type];
        return { id: c.id, type: c.type, componentType: def?.componentType || c.type };
    });

    // verify_bipartite: "GroupA,B | GroupC,D"
    if (domainConfig.verify_bipartite) {
        const [groupAStr, groupBStr] = domainConfig.verify_bipartite.split('|').map(s => s.trim());
        const groupA = new Set(groupAStr.split(',').map(s => s.trim()));
        const groupB = new Set(groupBStr.split(',').map(s => s.trim()));

        let pass = true;
        let failMsg = '';
        for (const net of graphState.nets) {
            if (net.connections.length < 2) continue;
            const types = net.connections.map(conn => {
                const ct = compTypes.find(c => c.id === conn.componentId);
                return ct ? ct.componentType : '?';
            });
            const hasA = types.some(t => groupA.has(t));
            const hasB = types.some(t => groupB.has(t));
            const allA = types.every(t => groupA.has(t));
            const allB = types.every(t => groupB.has(t));
            if ((hasA && hasB) && !allA && !allB) continue;
            if (allA || allB) {
                pass = false;
                failMsg = `Net ${net.label}: connects components of the same group`;
                break;
            }
        }
        results.push({ rule: 'Bipartite structure', pass, msg: failMsg || 'Arcs correctly cross between groups' });
    }

    // verify_exactly_one: "Type"
    for (const key of Object.keys(domainConfig)) {
        const match = key.match(/^verify_exactly_one(?:_(\w+))?$/);
        if (!match) continue;
        const requiredType = domainConfig[key];
        const count = compTypes.filter(c => c.componentType === requiredType).length;
        results.push({
            rule: `Exactly one ${requiredType}`,
            pass: count === 1,
            msg: count === 1 ? `Found 1 ${requiredType}` : `Found ${count} ${requiredType}(s), expected exactly 1`,
        });
    }

    // verify_requires_type: "Type"
    if (domainConfig.verify_requires_type) {
        const reqType = domainConfig.verify_requires_type;
        const count = compTypes.filter(c => c.componentType === reqType).length;
        results.push({
            rule: `Requires ${reqType}`,
            pass: count >= 1,
            msg: count >= 1 ? `Found ${count} ${reqType}(s)` : `No ${reqType} found — at least one required`,
        });
    }

    // verify_no_isolated: "true"
    if (domainConfig.verify_no_isolated === 'true') {
        const connectedIds = new Set();
        for (const net of graphState.nets) {
            for (const conn of net.connections) connectedIds.add(conn.componentId);
        }
        const isolated = graphState.components.filter(c => !connectedIds.has(c.id));
        results.push({
            rule: 'No isolated components',
            pass: isolated.length === 0,
            msg: isolated.length === 0 ? 'All components connected' : `${isolated.length} isolated component(s): ${isolated.map(c => c.id).join(', ')}`,
        });
    }

    // verify_all_connected: "true" (all nodes reachable from each other via undirected traversal)
    if (domainConfig.verify_all_connected === 'true' && graphState.components.length > 0) {
        const adj = {};
        for (const c of graphState.components) adj[c.id] = new Set();
        for (const net of graphState.nets) {
            const ids = net.connections.map(conn => conn.componentId);
            for (let i = 0; i < ids.length; i++) {
                for (let j = i + 1; j < ids.length; j++) {
                    if (adj[ids[i]]) adj[ids[i]].add(ids[j]);
                    if (adj[ids[j]]) adj[ids[j]].add(ids[i]);
                }
            }
        }
        const visited = new Set();
        const queue = [graphState.components[0].id];
        visited.add(queue[0]);
        while (queue.length > 0) {
            const cur = queue.shift();
            for (const neighbor of (adj[cur] || [])) {
                if (!visited.has(neighbor)) { visited.add(neighbor); queue.push(neighbor); }
            }
        }
        const unreachable = graphState.components.filter(c => !visited.has(c.id));
        results.push({
            rule: 'All connected',
            pass: unreachable.length === 0,
            msg: unreachable.length === 0 ? 'Graph is fully connected' : `${unreachable.length} unreachable component(s)`,
        });
    }

    // verify_causality: "true" (bond graph junction causality)
    if (domainConfig.verify_causality === 'true') {
        let allOk = true;
        let failMsg = '';
        for (const comp of graphState.components) {
            const def = COMPONENT_DEFS[comp.type];
            if (!def || !def.causalityType) continue;
            const ct = def.causalityType;
            if (ct === 'constrained_0junc' || ct === 'constrained_1junc') {
                const connectedNets = graphState.nets.filter(n =>
                    n.connections.some(c => c.componentId === comp.id));
                if (connectedNets.length > 0) {
                    const causalCount = connectedNets.filter(n => n.causal).length;
                    if (causalCount === 0 && connectedNets.length > 1) {
                        allOk = false;
                        failMsg = `${comp.id} (${comp.type}): no causal strokes assigned`;
                    }
                }
            }
        }
        results.push({
            rule: 'Causality constraints',
            pass: allOk,
            msg: allOk ? 'Junction causality OK' : failMsg,
        });
    }

    if (!domainConfig.verify_theory) {
        showVerifyResults(results);
        return;
    }

    const inc = buildIncidenceMatrixJS();
    const payload = {
        domain: domainConfig.verify_theory,
        components: graphState.components.map(c => {
            const def = COMPONENT_DEFS[c.type];
            return {
                type: c.type,
                component_type: def?.componentType || null,
                params: c.params || {},
            };
        }),
        incidence: { entries: inc.entries, v: inc.v, p: inc.p },
        port_labels: inc.port_labels,
    };

    showVerifyResults(results, true);

    fetch('/api/verify_graph', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload),
    })
    .then(r => r.json())
    .then(resp => {
        const z3Results = (resp.results || []).map(r => ({
            rule: `Z3: ${r.name}`,
            pass: r.passed,
            msg: r.passed ? 'Verified' : (r.error || 'Failed'),
        }));
        showVerifyResults([...results, ...z3Results]);
    })
    .catch(err => {
        showVerifyResults([...results, {
            rule: 'Z3 verification',
            pass: false,
            msg: `Server error: ${err.message}`,
        }]);
    });
}

function showVerifyResults(results, loading) {
    const panel = document.getElementById('verifyResults');
    if (!panel) return;

    const allPass = results.every(r => r.pass);
    let title = allPass ? 'All checks passed' : 'Issues found';
    if (loading) title += ' (Z3 running...)';
    let html = `<h3>${title}</h3>`;
    for (const r of results) {
        const icon = r.pass ? '<span class="vr-pass">&#10003;</span>' : '<span class="vr-fail">&#10007;</span>';
        html += `<div class="vr-item">${icon}<div><strong>${r.rule}</strong><br>${r.msg}</div></div>`;
    }
    if (loading) {
        html += '<div class="vr-item" style="color:#6c757d">Running Z3 verification...</div>';
    }
    html += '<button class="vr-close" id="verifyClose">Close</button>';
    panel.innerHTML = html;
    panel.classList.add('visible');

    document.getElementById('verifyClose').addEventListener('click', () => {
        panel.classList.remove('visible');
    });
}

// ---------------------------------------------------------------------------
// Simulation
// ---------------------------------------------------------------------------

const simState = {
    active: false,
    state: null,     // current state vector (f64 per component)
    enabled: [],     // indices of active components (from server)
    history: [],     // step history [{step, fired, name}]
    stepCount: 0,
    lastFired: null, // last fired component index (for round-robin)
    playing: false,
    playTimer: null,
    playGeneration: 0,
    speed: 2,        // steps per second (index into SPEED_STOPS)
    // Continuous simulation state (populated by /api/simulate_setup)
    simMode: null,
    aMatrix: null,
    bMatrix: null,
    inputs: null,
    dt: null,
    tauMin: null,    // fastest time scale from theory (eigenvalue-adaptive)
    stateMap: null,
    inputMap: null,
    time: 0,         // accumulated simulation time
    chunkSize: 100,  // integration steps per server call
    trajectory: [],  // [{t, state: [v0, v1, ...]}] oscilloscope memory
    scopeWindow: { tDiv: null, vDiv: null, tOffset: 0, autoScale: true },
};

const SPEED_STOPS = [1, 2, 5, 10, 30, 60];

function getSimMode() {
    return domainConfig.sim_mode || null;
}

let explorer;

function initialState() {
    return graphState.components.map(c => {
        const sp = COMPONENT_DEFS[c.type]?.stateParam;
        return sp && c.params?.[sp] != null ? Number(c.params[sp]) : 0;
    });
}

function explorationSnapshot() {
    const { domain, components, incidence, port_labels } = buildSimRequest();
    const graph = { domain, components, incidence, port_labels, state: initialState() };
    return { graph, names: graphState.components.map(c => c.id) };
}

function buildSimRequest(action) {
    const components = graphState.components.map(c => ({
        type: c.type,
        component_type: COMPONENT_DEFS[c.type]?.componentType || null,
        params: c.params || null,
    }));

    const incData = buildIncidenceData();

    return {
        domain: domainConfig.verify_theory || DOMAIN_FILTER || 'unknown',
        components,
        incidence: incData.incidence,
        port_labels: incData.port_labels,
        state: simState.state || initialState(),
        action,
        last_fired: simState.lastFired,
    };
}

function buildIncidenceData() {
    const inc = buildIncidenceMatrixJS();
    return {
        incidence: { entries: inc.entries, v: inc.v, p: inc.p },
        port_labels: inc.port_labels,
    };
}

async function simulateStep() {
    if (simState.simMode === 'continuous') {
        return simulateStepContinuous();
    }
    const req = buildSimRequest({ type: 'Step' });
    try {
        const resp = await fetch('/api/simulate_graph', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(req),
        });
        const data = await resp.json();
        if (data.error) {
            showSimStatus(`Error: ${data.error}`, 'halted');
            return false;
        }
        simState.state = data.state;
        simState.enabled = data.enabled;
        simState.lastFired = data.fired ?? simState.lastFired;
        simState.stepCount++;
        if (data.fired != null) {
            simState.history.push({
                step: simState.stepCount,
                fired: data.fired,
                name: graphState.components[data.fired]?.type || `c${data.fired}`,
            });
        }
        updateSimPanel();
        renderStateOverlay();
        highlightEnabled();
        if (data.halted) {
            showSimStatus(`Halted: ${data.halt_reason}`, 'halted');
            return false;
        }
        return true;
    } catch (e) {
        showSimStatus(`Fetch error: ${e.message}`, 'halted');
        return false;
    }
}

async function simulateStepContinuous() {
    if (!simState.aMatrix || !simState.bMatrix) {
        showSimStatus('No setup data — reset first', 'halted');
        return false;
    }
    const gen = simState.playGeneration;
    const compactState = simState.stateMap.map(ci => simState.state[ci] || 0);
    const req = buildSimRequest({ type: 'Step' });
    req.state = compactState;
    req.sim_mode = 'continuous';
    req.a_matrix = simState.aMatrix;
    req.b_matrix = simState.bMatrix;
    req.inputs = simState.inputs;
    req.dt = simState.dt;
    req.chunk_size = simState.chunkSize;
    req.sim_time = simState.time || 0;
    try {
        const resp = await fetch('/api/simulate_graph', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(req),
        });
        if (simState.playGeneration !== gen && simState.playing === false) {
            return false;
        }
        const data = await resp.json();
        if (data.error) {
            showSimStatus(`Error: ${data.error}`, 'halted');
            return false;
        }
        // Accumulate trajectory and update state
        if (data.time_series && data.time_series.length > 0) {
            for (const sample of data.time_series) {
                simState.stepCount++;
                simState.time += simState.dt;
                simState.trajectory.push({
                    t: simState.time,
                    state: sample.state.slice(),
                });
            }
            const finalSample = data.time_series[data.time_series.length - 1];
            for (let i = 0; i < simState.stateMap.length; i++) {
                const ci = simState.stateMap[i];
                if (ci >= 0 && ci < simState.state.length) {
                    simState.state[ci] = finalSample.state[i];
                }
            }
        }
        updateSimPanel();
        renderStateOverlay();
        renderOscilloscope();
        const t = simState.time;
        const tStr = t < 0.001 ? `${(t * 1e6).toFixed(1)}us`
                   : t < 1     ? `${(t * 1e3).toFixed(2)}ms`
                   :             `${t.toFixed(4)}s`;
        showSimStatus(`t = ${tStr}, step ${simState.stepCount}`, 'running');
        return true;
    } catch (e) {
        showSimStatus(`Fetch error: ${e.message}`, 'halted');
        return false;
    }
}

function startPlayback() {
    if (simState.playing) return;
    simState.playing = true;
    simState.playGeneration++;
    const gen = simState.playGeneration;
    updatePlayButton();
    const sps = SPEED_STOPS[simState.speed];
    const interval = Math.round(1000 / sps);
    showSimStatus(`Playing at ${speedLabelText()}`, 'running');
    simState.playTimer = setInterval(async () => {
        if (simState.playGeneration !== gen) return;
        const ok = await simulateStep();
        if (simState.playGeneration !== gen) return;
        if (!ok) stopPlayback();
    }, interval);
}

function stopPlayback() {
    if (!simState.playing) return;
    simState.playing = false;
    simState.playGeneration++;
    if (simState.playTimer) {
        clearInterval(simState.playTimer);
        simState.playTimer = null;
    }
    updatePlayButton();
    if (simState.enabled && simState.enabled.length > 0) {
        showSimStatus(`Paused at step ${simState.stepCount}`, 'running');
    }
}

function togglePlayback() {
    if (simState.playing) {
        stopPlayback();
    } else {
        startPlayback();
    }
}

function speedLabelText() {
    const sps = SPEED_STOPS[simState.speed];
    if (simState.simMode === 'continuous' && simState.tauMin != null) {
        return `${sps} τ/s`;
    }
    return `${sps} sps`;
}

function updateSpeedLabel() {
    const label = document.getElementById('simSpeedLabel');
    if (label) label.textContent = speedLabelText();
}

function setSimSpeed(idx) {
    simState.speed = Math.max(0, Math.min(SPEED_STOPS.length - 1, idx));
    updateSpeedLabel();
    if (simState.playing) {
        clearInterval(simState.playTimer);
        const sps = SPEED_STOPS[simState.speed];
        const interval = Math.round(1000 / sps);
        showSimStatus(`Playing at ${speedLabelText()}`, 'running');
        simState.playTimer = setInterval(async () => {
            const ok = await simulateStep();
            if (!ok) stopPlayback();
        }, interval);
    }
}

function updatePlayButton() {
    const playBtn = document.getElementById('simPlay');
    const pauseBtn = document.getElementById('simPause');
    if (playBtn) playBtn.style.display = simState.playing ? 'none' : '';
    if (pauseBtn) pauseBtn.style.display = simState.playing ? '' : 'none';
}

async function simulateReset() {
    const mode = getSimMode();
    if (mode === 'continuous') {
        return simulateResetContinuous();
    }
    // Discrete reset (Petri nets, etc.)
    const initState = initialState();
    const req = buildSimRequest({ type: 'Reset' });
    req.state = initState;
    try {
        const resp = await fetch('/api/simulate_graph', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(req),
        });
        const data = await resp.json();
        simState.state = data.state;
        simState.enabled = data.enabled;
        simState.lastFired = null;
        simState.history = [];
        simState.stepCount = 0;
        simState.simMode = null;
        updateSimPanel();
        renderStateOverlay();
        highlightEnabled();
        showSimStatus('Reset to initial state', 'running');
    } catch (e) {
        showSimStatus(`Fetch error: ${e.message}`, 'halted');
    }
}

async function simulateResetContinuous() {
    showSimStatus('Running setup (Z3 extraction)...', 'running');
    const req = buildSimRequest({ type: 'Reset' });
    try {
        const resp = await fetch('/api/simulate_setup', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(req),
        });
        const data = await resp.json();
        if (data.error) {
            showSimStatus(`Setup error: ${data.error}`, 'halted');
            return;
        }
        simState.simMode = data.sim_mode;
        simState.aMatrix = data.a_matrix;
        simState.bMatrix = data.b_matrix;
        simState.inputs = data.input_values;
        simState.dt = data.dt || parseFloat(domainConfig.sim_dt) || 0.0001;
        simState.tauMin = data.tau_min || null;
        simState.chunkSize = data.chunk_size || 100;
        simState.stateMap = data.state_map;
        simState.inputMap = data.input_map;
        // Build full state vector (one per component), set storage elements to initial values
        const fullState = graphState.components.map(() => 0);
        if (data.state_map && data.initial_state) {
            for (let i = 0; i < data.state_map.length; i++) {
                const ci = data.state_map[i];
                if (ci >= 0 && ci < fullState.length) {
                    fullState[ci] = data.initial_state[i] || 0;
                }
            }
        }
        simState.state = fullState;
        simState.enabled = [];
        simState.lastFired = null;
        simState.history = [];
        simState.stepCount = 0;
        simState.time = 0;
        simState.trajectory = [];
        simState.scopeWindow = { tDiv: null, vDiv: null, tOffset: 0, autoScale: true };
        updateSimPanel();
        renderStateOverlay();
        renderOscilloscope();
        const ns = data.state_map?.length || 0;
        const ni = data.input_map?.length || 0;
        const tauStr = simState.tauMin != null
            ? `, τ=${formatEngineering(simState.tauMin, 's')}`
            : '';
        showSimStatus(`Setup OK: ${ns} states, ${ni} inputs, dt=${formatEngineering(simState.dt, 's')}${tauStr}`, 'running');
        updateSpeedLabel();
    } catch (e) {
        showSimStatus(`Fetch error: ${e.message}`, 'halted');
    }
}

function openSimPanel() {
    simState.active = true;
    // Initialize state from component params
    simState.state = initialState();
    simState.history = [];
    simState.stepCount = 0;
    simState.enabled = [];

    const panel = document.getElementById('simulatePanel');
    if (!panel) return;

    const isContinuous = getSimMode() === 'continuous';
    panel.innerHTML = `
        <h3>Simulation</h3>
        <div class="sim-controls">
            <button id="simStep" title="Advance one step">Step</button>
            <button id="simPlay" title="Start continuous playback">Play</button>
            <button id="simPause" title="Pause playback" style="display:none">Pause</button>
            <button id="simReset" title="Reset to initial state">Reset</button>
            <button id="simClose" title="Close simulation">Close</button>
        </div>
        <div class="sim-speed">
            <button id="simSpeedDown" title="Slower">&minus;</button>
            <span id="simSpeedLabel">${SPEED_STOPS[simState.speed]} sps</span>
            <button id="simSpeedUp" title="Faster">+</button>
        </div>
        <div class="sim-status running" id="simStatus">Ready — click Step or Play</div>
        ${isContinuous ? `
        <div id="scopeContainer" class="scope-container">
            <div class="scope-toolbar">
                <button id="scopeAutoSet" title="Auto-scale axes">AutoSet</button>
                <button id="scopeCopyTypst" title="Copy Lilaq plot to clipboard">Copy Typst</button>
            </div>
            <svg id="scopeSvg" viewBox="0 0 500 320" preserveAspectRatio="xMidYMid meet" width="100%"></svg>
        </div>` : ''}
        <div class="sim-history" id="simHistory"></div>
    `;
    panel.classList.add('visible');

    explorer?.clear();
    explorer = null;
    if (getSimMode() === 'discrete') {
        const container = document.createElement('section');
        container.className = 'state-explorer';
        panel.insertBefore(container, document.getElementById('simHistory'));
        explorer = mountExplorer(container, explorationSnapshot);
    }

    document.getElementById('simStep').addEventListener('click', () => { stopPlayback(); simulateStep(); });
    document.getElementById('simPlay').addEventListener('click', togglePlayback);
    document.getElementById('simPause').addEventListener('click', togglePlayback);
    document.getElementById('simReset').addEventListener('click', () => { stopPlayback(); simulateReset(); });
    document.getElementById('simClose').addEventListener('click', closeSimPanel);
    document.getElementById('simSpeedDown').addEventListener('click', () => setSimSpeed(simState.speed - 1));
    document.getElementById('simSpeedUp').addEventListener('click', () => setSimSpeed(simState.speed + 1));

    const autoSetBtn = document.getElementById('scopeAutoSet');
    if (autoSetBtn) autoSetBtn.addEventListener('click', () => {
        simState.scopeWindow.autoScale = true;
        renderOscilloscope();
    });
    const copyTypstBtn = document.getElementById('scopeCopyTypst');
    if (copyTypstBtn) copyTypstBtn.addEventListener('click', exportScopeTypst);

    // Drag-to-move via the title bar
    const titleBar = panel.querySelector('h3');
    if (titleBar) {
        let dragX, dragY;
        titleBar.addEventListener('mousedown', (e) => {
            dragX = e.clientX - panel.offsetLeft;
            dragY = e.clientY - panel.offsetTop;
            const onMove = (ev) => {
                panel.style.left = (ev.clientX - dragX) + 'px';
                panel.style.top = (ev.clientY - dragY) + 'px';
                panel.style.right = 'auto';
            };
            const onUp = () => {
                document.removeEventListener('mousemove', onMove);
                document.removeEventListener('mouseup', onUp);
            };
            document.addEventListener('mousemove', onMove);
            document.addEventListener('mouseup', onUp);
            e.preventDefault();
        });
    }

    simulateReset();
}

function closeSimPanel() {
    explorer?.clear();
    explorer = null;
    stopPlayback();
    simState.active = false;
    const panel = document.getElementById('simulatePanel');
    if (panel) {
        panel.classList.remove('visible');
        panel.innerHTML = '';
    }
    clearStateOverlay();
    clearEnabledHighlights();
}

function updateSimPanel() {
    const historyEl = document.getElementById('simHistory');
    if (!historyEl) return;
    if (simState.simMode === 'continuous') {
        // Show state variable values instead of fired-component history
        let html = '';
        if (simState.stateMap) {
            for (let i = 0; i < simState.stateMap.length; i++) {
                const ci = simState.stateMap[i];
                const name = graphState.components[ci]?.type || `c${ci}`;
                const val = simState.state?.[ci] ?? 0;
                html += `<div class="sim-history-item">x${i} (${name}): <strong>${val.toFixed(6)}</strong></div>`;
            }
        }
        historyEl.innerHTML = html;
        return;
    }
    let html = '';
    const recent = simState.history.slice(-20);
    for (const h of recent) {
        html += `<div class="sim-history-item">Step ${h.step}: <strong>${h.name}</strong></div>`;
    }
    if (simState.history.length > 20) {
        html = `<div class="sim-history-item" style="color:#6c757d">... ${simState.history.length - 20} earlier steps</div>` + html;
    }
    historyEl.innerHTML = html;
    historyEl.scrollTop = historyEl.scrollHeight;
}

function showSimStatus(msg, cls) {
    const el = document.getElementById('simStatus');
    if (el) {
        el.textContent = msg;
        el.className = `sim-status ${cls}`;
    }
}

function renderStateOverlay() {
    clearStateOverlay();
    if (!simState.state) return;
    for (let ci = 0; ci < graphState.components.length; ci++) {
        const comp = graphState.components[ci];
        const def = COMPONENT_DEFS[comp.type];
        if (!def?.showState) continue;
        const val = simState.state[ci] || 0;
        if (val === 0) continue;

        const { w, h } = getComponentSize(comp);
        const label = document.createElementNS('http://www.w3.org/2000/svg', 'text');
        label.setAttribute('class', 'sim-state-label');
        label.setAttribute('x', comp.x + w / 2);
        label.setAttribute('y', comp.y + h / 2 + 5);
        label.setAttribute('text-anchor', 'middle');
        label.setAttribute('font-size', '14');
        label.setAttribute('font-weight', 'bold');
        label.setAttribute('fill', '#dc3545');

        if (def.stateStyle === 'dots') {
            const n = Math.round(val);
            label.textContent = n <= 5 ? '\u25CF'.repeat(n) : String(n);
        } else {
            label.textContent = Number.isInteger(val) ? String(val) : val.toFixed(2);
        }
        simOverlayLayer.appendChild(label);
    }
}

function clearStateOverlay() {
    simOverlayLayer.innerHTML = '';
}

function highlightEnabled() {
    clearEnabledHighlights();
    if (!simState.enabled) return;
    for (const ci of simState.enabled) {
        const g = document.querySelector(`[data-comp-index="${ci}"]`);
        if (g) {
            g.classList.add('sim-enabled');
        }
    }
}

function clearEnabledHighlights() {
    document.querySelectorAll('.sim-enabled').forEach(el => el.classList.remove('sim-enabled'));
}

// ---------------------------------------------------------------------------
// Oscilloscope — SVG scope display for continuous simulation
// ---------------------------------------------------------------------------

const SCOPE_COLORS = ['#FFD700', '#00CCCC', '#CC66FF', '#66CC66'];
const SCOPE = { W: 500, H: 320, ML: 45, MR: 10, MT: 10, MB: 24 };
const SCOPE_PLOT = {
    x: SCOPE.ML, y: SCOPE.MT,
    w: SCOPE.W - SCOPE.ML - SCOPE.MR,
    h: SCOPE.H - SCOPE.MT - SCOPE.MB,
};
const SCOPE_HDIV = 10;
const SCOPE_VDIV = 8;

function autoScale125(range) {
    if (range <= 0) return 1;
    const mult = [2, 2.5, 2];
    let step = 1e-15;
    let idx = 0;
    while (step < range / SCOPE_VDIV && idx < 200) {
        step *= mult[idx % 3];
        idx++;
    }
    return step;
}

function autoScaleTime125(range) {
    if (range <= 0) return 1e-3;
    const mult = [2, 2.5, 2];
    let step = 1e-15;
    let idx = 0;
    while (step < range / SCOPE_HDIV && idx < 200) {
        step *= mult[idx % 3];
        idx++;
    }
    return step;
}

function formatEngineering(val, unit) {
    const abs = Math.abs(val);
    if (abs === 0) return `0 ${unit}`;
    if (abs >= 1)    return `${val.toPrecision(3)} ${unit}`;
    if (abs >= 1e-3) return `${(val * 1e3).toPrecision(3)} m${unit}`;
    if (abs >= 1e-6) return `${(val * 1e6).toPrecision(3)} \u00B5${unit}`;
    if (abs >= 1e-9) return `${(val * 1e9).toPrecision(3)} n${unit}`;
    return `${val.toExponential(2)} ${unit}`;
}

function renderOscilloscope() {
    const svg = document.getElementById('scopeSvg');
    if (!svg) return;

    const traj = simState.trajectory;
    const nVars = simState.stateMap?.length || 0;

    if (!traj || traj.length < 2 || nVars === 0) {
        svg.innerHTML = `<text x="${SCOPE.W/2}" y="${SCOPE.H/2}" text-anchor="middle" fill="#556" font-size="12" font-family="monospace">No data — run simulation</text>`;
        return;
    }

    const sw = simState.scopeWindow;

    // Compute data bounds
    const tMin = traj[0].t;
    const tMax = traj[traj.length - 1].t;
    const tRange = tMax - tMin;

    let vGlobalMin = Infinity, vGlobalMax = -Infinity;
    for (const sample of traj) {
        for (let vi = 0; vi < nVars; vi++) {
            const v = sample.state[vi];
            if (v < vGlobalMin) vGlobalMin = v;
            if (v > vGlobalMax) vGlobalMax = v;
        }
    }
    const vRange = vGlobalMax - vGlobalMin;

    if (sw.autoScale || sw.tDiv == null || sw.vDiv == null) {
        sw.tDiv = autoScaleTime125(tRange);
        sw.vDiv = autoScale125(vRange || 1);
        sw.tOffset = 0;
        sw.autoScale = false;
    }

    const tDiv = sw.tDiv;
    const vDiv = sw.vDiv;

    // Axis ranges centered on data
    const vMid = (vGlobalMax + vGlobalMin) / 2;
    const vHalf = vDiv * SCOPE_VDIV / 2;
    const vLo = vMid - vHalf;
    const vHi = vMid + vHalf;

    const tHi = tMax;
    const tLo = tHi - tDiv * SCOPE_HDIV;

    const px = SCOPE_PLOT;

    // Build SVG content
    let parts = [];

    // Background
    parts.push(`<rect x="${px.x}" y="${px.y}" width="${px.w}" height="${px.h}" fill="#0d0d1a" rx="2"/>`);

    // Minor gridlines (1/5 of a division)
    for (let i = 0; i <= SCOPE_HDIV * 5; i++) {
        const x = px.x + (i / (SCOPE_HDIV * 5)) * px.w;
        parts.push(`<line x1="${x}" y1="${px.y}" x2="${x}" y2="${px.y + px.h}" class="scope-grid-minor"/>`);
    }
    for (let i = 0; i <= SCOPE_VDIV * 5; i++) {
        const y = px.y + (i / (SCOPE_VDIV * 5)) * px.h;
        parts.push(`<line x1="${px.x}" y1="${y}" x2="${px.x + px.w}" y2="${y}" class="scope-grid-minor"/>`);
    }

    // Major gridlines
    for (let i = 0; i <= SCOPE_HDIV; i++) {
        const x = px.x + (i / SCOPE_HDIV) * px.w;
        parts.push(`<line x1="${x}" y1="${px.y}" x2="${x}" y2="${px.y + px.h}" class="scope-grid-major"/>`);
    }
    for (let i = 0; i <= SCOPE_VDIV; i++) {
        const y = px.y + (i / SCOPE_VDIV) * px.h;
        parts.push(`<line x1="${px.x}" y1="${y}" x2="${px.x + px.w}" y2="${y}" class="scope-grid-major"/>`);
    }

    // Center crosshair (brighter)
    const cx = px.x + px.w / 2;
    const cy = px.y + px.h / 2;
    parts.push(`<line x1="${cx}" y1="${px.y}" x2="${cx}" y2="${px.y + px.h}" class="scope-grid-center"/>`);
    parts.push(`<line x1="${px.x}" y1="${cy}" x2="${px.x + px.w}" y2="${cy}" class="scope-grid-center"/>`);

    // Clip path for traces
    parts.push(`<defs><clipPath id="scopeClip"><rect x="${px.x}" y="${px.y}" width="${px.w}" height="${px.h}"/></clipPath></defs>`);

    // Traces — one polyline per state variable
    const plotW = px.w;
    for (let vi = 0; vi < nVars; vi++) {
        const color = SCOPE_COLORS[vi % SCOPE_COLORS.length];
        const points = [];

        if (traj.length <= plotW) {
            // Few samples: direct point-to-point
            for (const sample of traj) {
                const sx = px.x + ((sample.t - tLo) / (tHi - tLo)) * px.w;
                const sy = px.y + px.h - ((sample.state[vi] - vLo) / (vHi - vLo)) * px.h;
                points.push(`${sx.toFixed(1)},${sy.toFixed(1)}`);
            }
            parts.push(`<polyline points="${points.join(' ')}" stroke="${color}" class="scope-trace" clip-path="url(#scopeClip)"/>`);
        } else {
            // Min/max envelope downsampling
            const segParts = [];
            const bucketSize = traj.length / plotW;
            for (let col = 0; col < plotW; col++) {
                const iStart = Math.floor(col * bucketSize);
                const iEnd = Math.min(Math.floor((col + 1) * bucketSize), traj.length);
                let mn = Infinity, mx = -Infinity;
                for (let j = iStart; j < iEnd; j++) {
                    const v = traj[j].state[vi];
                    if (v < mn) mn = v;
                    if (v > mx) mx = v;
                }
                const sx = px.x + ((col + 0.5) / plotW) * px.w;
                const syMin = px.y + px.h - ((mn - vLo) / (vHi - vLo)) * px.h;
                const syMax = px.y + px.h - ((mx - vLo) / (vHi - vLo)) * px.h;
                if (Math.abs(syMin - syMax) < 0.5) {
                    segParts.push(`${sx.toFixed(1)},${syMin.toFixed(1)}`);
                } else {
                    segParts.push(`${sx.toFixed(1)},${syMax.toFixed(1)}`);
                    segParts.push(`${sx.toFixed(1)},${syMin.toFixed(1)}`);
                }
            }
            parts.push(`<polyline points="${segParts.join(' ')}" stroke="${color}" class="scope-trace" clip-path="url(#scopeClip)"/>`);
        }
    }

    // Axis labels — time (bottom)
    const tDivStr = formatEngineering(tDiv, 's');
    parts.push(`<text x="${px.x}" y="${SCOPE.H - 2}" class="scope-readout" fill="#8888aa">${tDivStr}/div</text>`);

    // Axis labels — value/div (bottom right, per channel)
    const vDivStr = formatEngineering(vDiv, '');
    for (let vi = 0; vi < nVars; vi++) {
        const color = SCOPE_COLORS[vi % SCOPE_COLORS.length];
        const ci = simState.stateMap[vi];
        const label = graphState.components[ci]?.type || `x${vi}`;
        const xPos = SCOPE.W - SCOPE.MR - vi * 90 - 5;
        parts.push(`<text x="${xPos}" y="${SCOPE.H - 2}" class="scope-readout" fill="${color}" text-anchor="end">${label}: ${vDivStr}/div</text>`);
    }

    // Current time (top right)
    const tStr = formatEngineering(simState.time, 's');
    parts.push(`<text x="${SCOPE.W - SCOPE.MR}" y="${SCOPE.MT + 12}" class="scope-readout" fill="#aaaacc" text-anchor="end">t = ${tStr}</text>`);

    // Y-axis tick labels
    for (let i = 0; i <= SCOPE_VDIV; i++) {
        const v = vHi - (i / SCOPE_VDIV) * (vHi - vLo);
        const y = px.y + (i / SCOPE_VDIV) * px.h;
        const vStr = Math.abs(v) < 1e-12 ? '0' : v.toPrecision(2);
        parts.push(`<text x="${px.x - 3}" y="${y + 3}" class="scope-axis-label" text-anchor="end">${vStr}</text>`);
    }

    svg.innerHTML = parts.join('\n');
}

function exportScopeTypst() {
    const traj = simState.trajectory;
    const nVars = simState.stateMap?.length || 0;
    if (!traj || traj.length < 2 || nVars === 0) {
        showSimStatus('No trajectory data to export', 'halted');
        return;
    }

    // Downsample to at most 500 points for readable Typst output
    const maxPts = 500;
    const step = traj.length <= maxPts ? 1 : Math.ceil(traj.length / maxPts);
    const sampled = [];
    for (let i = 0; i < traj.length; i += step) sampled.push(traj[i]);
    if (sampled[sampled.length - 1] !== traj[traj.length - 1]) sampled.push(traj[traj.length - 1]);

    const tArr = sampled.map(s => s.t.toPrecision(6)).join(', ');

    const typstColors = ['yellow', 'eastern', 'purple', 'green'];
    let plots = '';
    for (let vi = 0; vi < nVars; vi++) {
        const ci = simState.stateMap[vi];
        const label = graphState.components[ci]?.type || `x${vi}`;
        const vArr = sampled.map(s => s.state[vi].toPrecision(6)).join(', ');
        const color = typstColors[vi % typstColors.length];
        plots += `  lq.plot(\n    (${tArr}),\n    (${vArr}),\n    label: "${label}",\n    stroke: ${color},\n  ),\n`;
    }

    const typst = `#import "@preview/lilaq:0.3.0" as lq\n\n#lq.diagram(\n  width: 12cm,\n  height: 8cm,\n  x-label: "Time (s)",\n  y-label: "Value",\n${plots})\n`;

    navigator.clipboard.writeText(typst).then(() => {
        showSimStatus('Typst (Lilaq) copied to clipboard!', 'running');
        setTimeout(() => {
            if (simState.active) {
                const t = simState.time;
                const tFmt = t < 0.001 ? `${(t * 1e6).toFixed(1)}us`
                           : t < 1     ? `${(t * 1e3).toFixed(2)}ms`
                           :             `${t.toFixed(4)}s`;
                showSimStatus(`t = ${tFmt}, step ${simState.stepCount}`, 'running');
            }
        }, 2000);
    }).catch(() => {
        showSimStatus('Clipboard write failed', 'halted');
    });
}

// ---------------------------------------------------------------------------
// Mode management
// ---------------------------------------------------------------------------

function setMode(mode) {
    interactionMode = mode;
    document.getElementById('modePlace').classList.toggle('active', mode === 'place');
    document.getElementById('modeConnect').classList.toggle('active', mode === 'connect');
    document.getElementById('modeMove').classList.toggle('active', mode === 'move');

    canvas.style.cursor = mode === 'place' ? 'crosshair' : mode === 'connect' ? 'pointer' : 'grab';

    if (mode !== 'connect') {
        connectStartPort = null;
        clearPreview();
        clearPortHighlights();
    }
    updateStatus();
}

function updateStatus() {
    const sel = selectedComponentId ? ` | Selected: ${selectedComponentId}`
               : selectedNetId ? ` | Selected wire: ${selectedNetId}`
               : '';
    const messages = {
        place: `Place \u2014 click canvas to add ${selectedPaletteType}`,
        connect: connectStartPort
            ? `Connect \u2014 click a second port to complete wire (Esc to cancel)`
            : `Connect \u2014 click a port to start a wire`,
        move: `Move \u2014 drag a component to reposition`,
    };
    statusBar.textContent = `${messages[interactionMode] || interactionMode}${sel}`;
}

// ---------------------------------------------------------------------------
// Port geometry helpers (rotation-aware)
// ---------------------------------------------------------------------------

function rotatePoint(rx, ry, rotation) {
    const steps = ((rotation % 360) + 360) % 360 / 90;
    let x = rx, y = ry;
    for (let i = 0; i < steps; i++) {
        const tmp = x;
        x = 1 - y;
        y = tmp;
    }
    return [x, y];
}

function getPortWorldPos(component, portName) {
    const def = COMPONENT_DEFS[component.type];
    const portRel = def.ports[portName];
    if (!portRel) return null;
    const rot = component.rotation || 0;
    const [rx, ry] = rotatePoint(portRel[0], portRel[1], rot);
    const w = (rot % 180 === 0) ? def.w : def.h;
    const h = (rot % 180 === 0) ? def.h : def.w;
    return {
        x: component.x + rx * w,
        y: component.y + ry * h,
    };
}

function getComponentSize(comp) {
    const def = COMPONENT_DEFS[comp.type];
    const rot = comp.rotation || 0;
    return {
        w: (rot % 180 === 0) ? def.w : def.h,
        h: (rot % 180 === 0) ? def.h : def.w,
    };
}

function findPortAt(x, y, excludeComponentId) {
    const threshold = 12 / viewState.zoom;
    let best = null;
    let bestDist = threshold;
    for (const comp of graphState.components) {
        if (comp.id === excludeComponentId) continue;
        const def = COMPONENT_DEFS[comp.type];
        for (const portName of Object.keys(def.ports)) {
            const pos = getPortWorldPos(comp, portName);
            if (!pos) continue;
            const dist = Math.hypot(x - pos.x, y - pos.y);
            if (dist < bestDist) {
                bestDist = dist;
                best = { componentId: comp.id, portName, x: pos.x, y: pos.y };
            }
        }
    }
    return best;
}

// ---------------------------------------------------------------------------
// Port exit direction (determines how wires leave a port)
// ---------------------------------------------------------------------------

const WIRE_STUB = 30;

function getPortExitDir(component, portName) {
    const def = COMPONENT_DEFS[component.type];
    const portRel = def.ports[portName];
    if (!portRel) return { dx: 1, dy: 0 };
    const rot = component.rotation || 0;
    const [rx, ry] = rotatePoint(portRel[0], portRel[1], rot);
    const dists = [
        { dir: { dx: -1, dy: 0 }, d: rx },
        { dir: { dx: 1, dy: 0 }, d: 1 - rx },
        { dir: { dx: 0, dy: -1 }, d: ry },
        { dir: { dx: 0, dy: 1 }, d: 1 - ry },
    ];
    dists.sort((a, b) => a.d - b.d);
    return dists[0].dir;
}

function computeDefaultWaypoints(compA, portNameA, compB, portNameB) {
    const a = getPortWorldPos(compA, portNameA);
    const b = getPortWorldPos(compB, portNameB);
    if (!a || !b) return [];

    if (domainConfig.routing_mode === 'direct') return [];

    const dA = getPortExitDir(compA, portNameA);
    const dB = getPortExitDir(compB, portNameB);

    const obstacles = buildObstacleList(new Set());
    if (obstacles.length > 0) {
        const routed = routeOrthogonal(a, dA, b, dB, obstacles);
        if (routed && routed.length > 2) return routed.slice(1, -1);
    }

    const aIsH = dA.dy === 0;
    const bIsH = dB.dy === 0;
    if (aIsH && bIsH) {
        const midX = snapToGrid((a.x + dA.dx * WIRE_STUB + b.x + dB.dx * WIRE_STUB) / 2);
        return [{ x: midX, y: a.y }, { x: midX, y: b.y }];
    }
    if (!aIsH && !bIsH) {
        const midY = snapToGrid((a.y + dA.dy * WIRE_STUB + b.y + dB.dy * WIRE_STUB) / 2);
        return [{ x: a.x, y: midY }, { x: b.x, y: midY }];
    }
    if (aIsH) return [{ x: b.x, y: a.y }];
    return [{ x: a.x, y: b.y }];
}

// ---------------------------------------------------------------------------
// Grid-based Dijkstra orthogonal router (obstacle-aware)
//
// Algorithm (based on jose-mdz's Orthogonal Connector):
//   1. Inflate all obstacle AABBs by SHAPE_MARGIN
//   2. Collect "rulers" (x and y coordinates) from inflated edges + endpoints
//   3. Generate candidate routing spots at ruler intersections
//   4. Remove spots that fall inside any inflated obstacle
//   5. Build a graph connecting adjacent spots orthogonally
//   6. Dijkstra shortest path with bend penalty to minimise turns
//   7. Simplify collinear intermediate points
// ---------------------------------------------------------------------------

const SHAPE_MARGIN = 10;

function getComponentAABB(comp, margin) {
    const { w, h } = getComponentSize(comp);
    return {
        x1: comp.x - margin,
        y1: comp.y - margin,
        x2: comp.x + w + margin,
        y2: comp.y + h + margin,
    };
}

function buildObstacleList(excludeIds) {
    const obstacles = [];
    for (const comp of graphState.components) {
        if (excludeIds.has(comp.id)) continue;
        obstacles.push(getComponentAABB(comp, SHAPE_MARGIN));
    }
    return obstacles;
}

function pointInsideAnyObstacle(p, obstacles) {
    for (const o of obstacles) {
        if (p.x > o.x1 && p.x < o.x2 && p.y > o.y1 && p.y < o.y2) return true;
    }
    return false;
}

function segmentClearOfObstacles(p1, p2, obstacles) {
    const minX = Math.min(p1.x, p2.x), maxX = Math.max(p1.x, p2.x);
    const minY = Math.min(p1.y, p2.y), maxY = Math.max(p1.y, p2.y);
    for (const o of obstacles) {
        if (maxX <= o.x1 || minX >= o.x2 || maxY <= o.y1 || minY >= o.y2) continue;
        const isH = Math.abs(p1.y - p2.y) < 1;
        if (isH && p1.y > o.y1 && p1.y < o.y2 && maxX > o.x1 && minX < o.x2) return false;
        if (!isH && p1.x > o.x1 && p1.x < o.x2 && maxY > o.y1 && minY < o.y2) return false;
    }
    return true;
}

function routeOrthogonal(startPt, startDir, endPt, endDir, obstacles) {
    if (obstacles.length === 0) return null;

    const stub = WIRE_STUB;
    const srcStub = { x: startPt.x + startDir.dx * stub, y: startPt.y + startDir.dy * stub };
    const dstStub = { x: endPt.x + endDir.dx * stub, y: endPt.y + endDir.dy * stub };

    const xSet = new Set();
    const ySet = new Set();
    for (const o of obstacles) {
        xSet.add(o.x1); xSet.add(o.x2);
        ySet.add(o.y1); ySet.add(o.y2);
    }
    for (const p of [startPt, srcStub, endPt, dstStub]) {
        xSet.add(p.x); ySet.add(p.y);
    }

    const xs = [...xSet].sort((a, b) => a - b);
    const ys = [...ySet].sort((a, b) => a - b);

    const spots = [];
    const key = (x, y) => `${x},${y}`;
    const spotSet = new Set();

    for (const x of xs) {
        for (const y of ys) {
            const p = { x, y };
            if (!pointInsideAnyObstacle(p, obstacles)) {
                const k = key(x, y);
                if (!spotSet.has(k)) {
                    spotSet.add(k);
                    spots.push(p);
                }
            }
        }
    }

    for (const p of [srcStub, dstStub]) {
        const k = key(p.x, p.y);
        if (!spotSet.has(k)) {
            spotSet.add(k);
            spots.push(p);
        }
    }

    const dist = new Map();
    const prev = new Map();
    const dirMap = new Map();
    const visited = new Set();

    const nodesByX = new Map();
    const nodesByY = new Map();
    for (const p of spots) {
        const k = key(p.x, p.y);
        dist.set(k, Infinity);
        if (!nodesByX.has(p.x)) nodesByX.set(p.x, []);
        nodesByX.get(p.x).push(p);
        if (!nodesByY.has(p.y)) nodesByY.set(p.y, []);
        nodesByY.get(p.y).push(p);
    }
    for (const [, arr] of nodesByX) arr.sort((a, b) => a.y - b.y);
    for (const [, arr] of nodesByY) arr.sort((a, b) => a.x - b.x);

    function getNeighbors(p) {
        const result = [];
        const colNodes = nodesByX.get(p.x) || [];
        for (const n of colNodes) {
            if (n.y === p.y) continue;
            if (segmentClearOfObstacles(p, n, obstacles)) result.push(n);
            if (n.y > p.y) break;
        }
        for (let i = colNodes.length - 1; i >= 0; i--) {
            const n = colNodes[i];
            if (n.y === p.y) continue;
            if (segmentClearOfObstacles(p, n, obstacles)) result.push(n);
            if (n.y < p.y) break;
        }
        const rowNodes = nodesByY.get(p.y) || [];
        for (const n of rowNodes) {
            if (n.x === p.x) continue;
            if (segmentClearOfObstacles(p, n, obstacles)) result.push(n);
            if (n.x > p.x) break;
        }
        for (let i = rowNodes.length - 1; i >= 0; i--) {
            const n = rowNodes[i];
            if (n.x === p.x) continue;
            if (segmentClearOfObstacles(p, n, obstacles)) result.push(n);
            if (n.x < p.x) break;
        }
        return result;
    }

    const srcKey = key(srcStub.x, srcStub.y);
    const dstKey = key(dstStub.x, dstStub.y);
    dist.set(srcKey, 0);
    const startDirLabel = startDir.dx !== 0 ? 'h' : 'v';
    dirMap.set(srcKey, startDirLabel);

    const queue = [{ k: srcKey, p: srcStub, d: 0 }];

    while (queue.length > 0) {
        let bestIdx = 0;
        for (let i = 1; i < queue.length; i++) {
            if (queue[i].d < queue[bestIdx].d) bestIdx = i;
        }
        const { k: curKey, p: curPt } = queue.splice(bestIdx, 1)[0];

        if (visited.has(curKey)) continue;
        visited.add(curKey);

        if (curKey === dstKey) break;

        const curDir = dirMap.get(curKey);
        for (const nb of getNeighbors(curPt)) {
            const nbKey = key(nb.x, nb.y);
            if (visited.has(nbKey)) continue;
            const edgeDist = Math.abs(nb.x - curPt.x) + Math.abs(nb.y - curPt.y);
            const moveDir = nb.x === curPt.x ? 'v' : 'h';
            const bendPenalty = curDir && moveDir !== curDir ? edgeDist * 0.5 : 0;
            const newDist = dist.get(curKey) + edgeDist + bendPenalty;
            if (newDist < dist.get(nbKey)) {
                dist.set(nbKey, newDist);
                prev.set(nbKey, curKey);
                dirMap.set(nbKey, moveDir);
                queue.push({ k: nbKey, p: nb, d: newDist });
            }
        }
    }

    if (!prev.has(dstKey) && srcKey !== dstKey) return null;

    const dijkPath = [];
    let cur = dstKey;
    while (cur) {
        const [px, py] = cur.split(',').map(Number);
        dijkPath.push({ x: px, y: py });
        if (cur === srcKey) break;
        cur = prev.get(cur);
    }
    dijkPath.reverse();

    const path = [startPt, ...dijkPath, endPt];
    return simplifyOrthogonalPath(path);
}

function simplifyOrthogonalPath(points) {
    if (points.length <= 2) return points;
    const result = [points[0]];
    for (let i = 1; i < points.length - 1; i++) {
        const prev = result.at(-1);
        const curr = points[i];
        const next = points[i + 1];
        const collinearX = Math.abs(prev.x - curr.x) < 1 && Math.abs(curr.x - next.x) < 1;
        const collinearY = Math.abs(prev.y - curr.y) < 1 && Math.abs(curr.y - next.y) < 1;
        if (!collinearX && !collinearY) result.push(curr);
    }
    result.push(points.at(-1));
    return result;
}

// ---------------------------------------------------------------------------
// Wire path geometry
// ---------------------------------------------------------------------------

function distToSegment(px, py, x1, y1, x2, y2) {
    const dx = x2 - x1, dy = y2 - y1;
    const lenSq = dx * dx + dy * dy;
    if (lenSq === 0) return Math.hypot(px - x1, py - y1);
    const t = Math.max(0, Math.min(1, ((px - x1) * dx + (py - y1) * dy) / lenSq));
    return Math.hypot(px - (x1 + t * dx), py - (y1 + t * dy));
}

function getNetPathPoints(net) {
    if (net.connections.length < 2) return [];
    const positions = net.connections.map(conn => {
        const comp = graphState.components.find(c => c.id === conn.componentId);
        if (!comp) return null;
        return getPortWorldPos(comp, conn.portName);
    });
    if (!positions[0] || !positions[1]) return [];
    const wps = net.waypoints || [];
    return [positions[0], ...wps, positions[1]];
}

function projectOntoPolyline(pt, polyline) {
    let bestDist = Infinity, bestPt = null, bestSegIdx = -1;
    for (let i = 0; i < polyline.length - 1; i++) {
        const p1 = polyline[i], p2 = polyline[i + 1];
        const dx = p2.x - p1.x, dy = p2.y - p1.y;
        const lenSq = dx * dx + dy * dy;
        let proj;
        if (lenSq === 0) {
            proj = { x: p1.x, y: p1.y };
        } else {
            const t = Math.max(0, Math.min(1, ((pt.x - p1.x) * dx + (pt.y - p1.y) * dy) / lenSq));
            proj = { x: p1.x + t * dx, y: p1.y + t * dy };
        }
        const d = Math.hypot(pt.x - proj.x, pt.y - proj.y);
        if (d < bestDist) {
            bestDist = d;
            bestPt = proj;
            bestSegIdx = i;
        }
    }
    return { point: bestPt, segIdx: bestSegIdx, dist: bestDist };
}

function computeTrunkBranch(net) {
    if (net.connections.length < 3) return null;
    const connData = net.connections.map(conn => {
        const comp = graphState.components.find(c => c.id === conn.componentId);
        if (!comp) return null;
        const pos = getPortWorldPos(comp, conn.portName);
        const dir = getPortExitDir(comp, conn.portName);
        return pos ? { conn, comp, pos, dir, isH: dir.dy === 0 } : null;
    }).filter(Boolean);
    if (connData.length < 3) return null;

    let maxDist = -1, trunkA = 0, trunkB = 1;
    for (let i = 0; i < connData.length; i++) {
        for (let j = i + 1; j < connData.length; j++) {
            const d = Math.hypot(connData[i].pos.x - connData[j].pos.x, connData[i].pos.y - connData[j].pos.y);
            if (d > maxDist) { maxDist = d; trunkA = i; trunkB = j; }
        }
    }

    const cA = connData[trunkA], cB = connData[trunkB];
    const trunkWps = computeDefaultWaypoints(cA.comp, cA.conn.portName, cB.comp, cB.conn.portName);
    const trunkPath = [cA.pos, ...trunkWps, cB.pos];

    const branches = [];
    for (let i = 0; i < connData.length; i++) {
        if (i === trunkA || i === trunkB) continue;
        const br = connData[i];
        const proj = projectOntoPolyline(br.pos, trunkPath);
        const jx = snapToGrid(proj.point.x);
        const jy = snapToGrid(proj.point.y);
        const junctionPt = { x: jx, y: jy };

        const brObs = buildObstacleList(new Set());
        let leg = null;
        if (brObs.length > 0 && (Math.abs(br.pos.x - jx) > 2 || Math.abs(br.pos.y - jy) > 2)) {
            const adx = Math.abs(jx - br.pos.x);
            const ady = Math.abs(jy - br.pos.y);
            let jDir;
            if (adx >= ady) {
                jDir = { dx: jx > br.pos.x ? 1 : -1, dy: 0 };
            } else {
                jDir = { dx: 0, dy: jy > br.pos.y ? 1 : -1 };
            }
            const routed = routeOrthogonal(br.pos, br.dir, junctionPt, jDir, brObs);
            if (routed && routed.length >= 2) leg = routed;
        }
        if (!leg) {
            if (Math.abs(br.pos.x - jx) < 2 && Math.abs(br.pos.y - jy) < 2) {
                leg = [br.pos, junctionPt];
            } else if (br.isH) {
                const stubX = br.pos.x + br.dir.dx * WIRE_STUB;
                if (Math.abs(jy - br.pos.y) < 2) {
                    leg = [br.pos, junctionPt];
                } else {
                    leg = [br.pos, { x: stubX, y: br.pos.y }, { x: stubX, y: jy }, junctionPt];
                }
            } else {
                const stubY = br.pos.y + br.dir.dy * WIRE_STUB;
                if (Math.abs(jx - br.pos.x) < 2) {
                    leg = [br.pos, junctionPt];
                } else {
                    leg = [br.pos, { x: br.pos.x, y: stubY }, { x: jx, y: stubY }, junctionPt];
                }
            }
        }
        branches.push({ leg, junction: junctionPt });
    }

    return { trunkPath, branches };
}

function getMultiNetLegs(net) {
    if (net.connections.length < 3) return [];
    if (domainConfig.multi_port_strategy === 'trunk_branch') {
        const tb = computeTrunkBranch(net);
        if (!tb) return [];
        const legs = [tb.trunkPath];
        for (const br of tb.branches) legs.push(br.leg);
        return { legs, junctions: tb.branches.map(b => b.junction), isTrunkBranch: true };
    }
    const connData = net.connections.map(conn => {
        const comp = graphState.components.find(c => c.id === conn.componentId);
        if (!comp) return null;
        const pos = getPortWorldPos(comp, conn.portName);
        const dir = getPortExitDir(comp, conn.portName);
        return pos ? { conn, pos, dir, isH: dir.dy === 0 } : null;
    }).filter(Boolean);
    if (connData.length < 3) return [];
    const jx = snapToGrid(connData.reduce((s, c) => s + c.pos.x, 0) / connData.length);
    const jy = snapToGrid(connData.reduce((s, c) => s + c.pos.y, 0) / connData.length);
    const junction = { x: jx, y: jy };
    const legs = connData.map(({ conn, pos, dir, isH }) => {
        const legObs = buildObstacleList(new Set());
        if (legObs.length > 0 && (Math.abs(pos.x - jx) > 2 || Math.abs(pos.y - jy) > 2)) {
            const adx = Math.abs(jx - pos.x);
            const ady = Math.abs(jy - pos.y);
            let jDir;
            if (adx >= ady) {
                jDir = { dx: jx > pos.x ? 1 : -1, dy: 0 };
            } else {
                jDir = { dx: 0, dy: jy > pos.y ? 1 : -1 };
            }
            const routed = routeOrthogonal(pos, dir, junction, jDir, legObs);
            if (routed && routed.length >= 2) return routed;
        }
        if (Math.abs(pos.x - jx) < 2 && Math.abs(pos.y - jy) < 2) {
            return [pos, junction];
        }
        if (isH) {
            const stubX = pos.x + dir.dx * WIRE_STUB;
            return [pos, { x: stubX, y: pos.y }, { x: stubX, y: jy }, junction];
        }
        const stubY = pos.y + dir.dy * WIRE_STUB;
        return [pos, { x: pos.x, y: stubY }, { x: jx, y: stubY }, junction];
    });
    return { legs, junctions: [junction], isTrunkBranch: false };
}

function buildSvgPathD(points, crossings) {
    if (points.length < 2) return '';
    if (!crossings || crossings.length === 0) {
        let d = `M${points[0].x},${points[0].y}`;
        for (let i = 1; i < points.length; i++) d += ` L${points[i].x},${points[i].y}`;
        return d;
    }
    let d = `M${points[0].x},${points[0].y}`;
    for (let i = 0; i < points.length - 1; i++) {
        const p1 = points[i], p2 = points[i + 1];
        const segCrossings = crossings.filter(c => c.segIdx === i);
        if (segCrossings.length === 0) {
            d += ` L${p2.x},${p2.y}`;
            continue;
        }
        const isH = Math.abs(p1.y - p2.y) < 1;
        if (isH) {
            segCrossings.sort((a, b) => (p2.x > p1.x ? 1 : -1) * (a.x - b.x));
        } else {
            segCrossings.sort((a, b) => (p2.y > p1.y ? 1 : -1) * (a.y - b.y));
        }
        for (const c of segCrossings) {
            const R = 6;
            if (isH) {
                const dir = p2.x > p1.x ? 1 : -1;
                d += ` L${c.x - R * dir},${c.y}`;
                d += ` A${R},${R} 0 0 ${dir > 0 ? 1 : 0} ${c.x + R * dir},${c.y}`;
            } else {
                const dir = p2.y > p1.y ? 1 : -1;
                d += ` L${c.x},${c.y - R * dir}`;
                d += ` A${R},${R} 0 0 ${dir > 0 ? 0 : 1} ${c.x},${c.y + R * dir}`;
            }
        }
        d += ` L${p2.x},${p2.y}`;
    }
    return d;
}

const DECORATION_MARKER_ID = {
    arrow: 'arrowhead',
    half_arrow: 'half_arrow',
    inhibitor: 'inhibitor',
    causal_bar: 'causal_bar',
};

function applyEdgeMarkers(pathEl, isSelected, net) {
    const dec = domainConfig.edge_decoration;
    const suffix = isSelected ? '-selected' : '';

    if (dec !== 'none') {
        const markerId = DECORATION_MARKER_ID[dec] || dec;
        pathEl.setAttribute('marker-end', `url(#${markerId}${suffix})`);
    }

    if (net && net.causal) {
        const barId = `causal_bar${suffix}`;
        if (net.causal === 'start') {
            pathEl.setAttribute('marker-start', `url(#${barId})`);
        } else if (net.causal === 'end') {
            pathEl.setAttribute('marker-end', `url(#causal_bar${suffix})`);
        }
    }
}

function segIsHorizontal(p1, p2) {
    return Math.abs(p1.y - p2.y) <= Math.abs(p1.x - p2.x);
}

function findSegmentAt(x, y, threshold = 8 / viewState.zoom) {
    for (const net of graphState.nets) {
        if (net.connections.length === 2) {
            const pts = getNetPathPoints(net);
            for (let i = 0; i < pts.length - 1; i++) {
                if (distToSegment(x, y, pts[i].x, pts[i].y, pts[i + 1].x, pts[i + 1].y) < threshold) {
                    const isH = segIsHorizontal(pts[i], pts[i + 1]);
                    return { net, segIndex: i, axis: isH ? 'y' : 'x', canDrag: true };
                }
            }
        } else {
            const multiResult = getMultiNetLegs(net);
            if (multiResult && multiResult.legs) {
                for (const leg of multiResult.legs) {
                    for (let i = 0; i < leg.length - 1; i++) {
                        if (distToSegment(x, y, leg[i].x, leg[i].y, leg[i + 1].x, leg[i + 1].y) < threshold) {
                            return { net, segIndex: -1, axis: null, canDrag: false };
                        }
                    }
                }
            }
        }
    }
    return null;
}

function findWaypointAt(x, y, threshold = 10 / viewState.zoom) {
    for (const net of graphState.nets) {
        const wps = net.waypoints;
        if (!wps) continue;
        for (let i = 0; i < wps.length; i++) {
            if (Math.hypot(x - wps[i].x, y - wps[i].y) < threshold) {
                return { net, wpIndex: i };
            }
        }
    }
    return null;
}

function findNetAt(x, y) {
    const seg = findSegmentAt(x, y);
    return seg ? seg.net : null;
}

function collapseZeroLengthSegments(net) {
    const wps = net.waypoints;
    if (!wps || wps.length < 2) return;
    let i = 0;
    while (i < wps.length - 1) {
        if (Math.abs(wps[i].x - wps[i + 1].x) < 2 && Math.abs(wps[i].y - wps[i + 1].y) < 2) {
            wps.splice(i, 2);
            if (i > 0) i--;
        } else {
            i++;
        }
    }
}

function collapseCollinearSegments(net) {
    if (!net.waypoints || net.waypoints.length === 0) return;
    const pts = getNetPathPoints(net);
    if (pts.length < 3) return;
    const keep = [];
    for (let i = 0; i < net.waypoints.length; i++) {
        const prev = i === 0 ? pts[0] : net.waypoints[i - 1];
        const curr = net.waypoints[i];
        const next = i === net.waypoints.length - 1 ? pts[pts.length - 1] : net.waypoints[i + 1];
        const sameX = Math.abs(prev.x - curr.x) < 2 && Math.abs(curr.x - next.x) < 2;
        const sameY = Math.abs(prev.y - curr.y) < 2 && Math.abs(curr.y - next.y) < 2;
        if (!sameX && !sameY) keep.push(curr);
    }
    net.waypoints = keep;
}

function cleanupNet(net) {
    collapseZeroLengthSegments(net);
    collapseCollinearSegments(net);
}

function autoRouteNet(net) {
    if (net.connections.length === 2) {
        const cA = graphState.components.find(c => c.id === net.connections[0].componentId);
        const cB = graphState.components.find(c => c.id === net.connections[1].componentId);
        if (cA && cB) {
            net.waypoints = computeDefaultWaypoints(cA, net.connections[0].portName, cB, net.connections[1].portName);
        }
    } else {
        net.waypoints = [];
    }
}

function autoRouteAllNets() {
    for (const net of graphState.nets) {
        autoRouteNet(net);
    }
    renderAll();
    updateOutput();
}

function findComponentAt(x, y) {
    for (let i = graphState.components.length - 1; i >= 0; i--) {
        const comp = graphState.components[i];
        const { w, h } = getComponentSize(comp);
        if (x >= comp.x && x <= comp.x + w && y >= comp.y && y <= comp.y + h) {
            return comp;
        }
    }
    return null;
}

// ---------------------------------------------------------------------------
// Snap to grid
// ---------------------------------------------------------------------------

function snapToGrid(val, gridSize = 20) {
    return Math.round(val / gridSize) * gridSize;
}

// ---------------------------------------------------------------------------
// Place component
// ---------------------------------------------------------------------------

function placeComponent(type, x, y) {
    const def = COMPONENT_DEFS[type];
    if (!def) return;
    const cx = snapToGrid(x - def.w / 2);
    const cy = snapToGrid(y - def.h / 2);
    const params = {};
    for (const p of def.params) params[p.name] = p.default;
    const comp = { id: `c${nextComponentId++}`, type, x: cx, y: cy, rotation: 0, params };
    graphState.components.push(comp);
    selectedComponentId = comp.id;
    renderAll();
    updatePropertyPanel();
    updateOutput();
    updateStatus();
}

// ---------------------------------------------------------------------------
// Connect ports
// ---------------------------------------------------------------------------

function connectPorts(portA, portB) {
    const netA = findNetForPort(portA.componentId, portA.portName);
    const netB = findNetForPort(portB.componentId, portB.portName);

    if (netA && netB && netA.id === netB.id) return;

    function autoWaypoints(net) {
        if (net.connections.length !== 2) { net.waypoints = []; return; }
        const cA = graphState.components.find(c => c.id === net.connections[0].componentId);
        const cB = graphState.components.find(c => c.id === net.connections[1].componentId);
        net.waypoints = (cA && cB)
            ? computeDefaultWaypoints(cA, net.connections[0].portName, cB, net.connections[1].portName)
            : [];
    }

    if (netA && netB) {
        for (const conn of netB.connections) {
            if (!netA.connections.some(c => c.componentId === conn.componentId && c.portName === conn.portName)) {
                netA.connections.push(conn);
            }
        }
        autoWaypoints(netA);
        graphState.nets = graphState.nets.filter(n => n.id !== netB.id);
    } else if (netA) {
        netA.connections.push({ componentId: portB.componentId, portName: portB.portName });
        autoWaypoints(netA);
    } else if (netB) {
        netB.connections.push({ componentId: portA.componentId, portName: portA.portName });
        autoWaypoints(netB);
    } else {
        const compA = graphState.components.find(c => c.id === portA.componentId);
        const compB = graphState.components.find(c => c.id === portB.componentId);
        const wps = (compA && compB)
            ? computeDefaultWaypoints(compA, portA.portName, compB, portB.portName)
            : [];
        graphState.nets.push({
            id: `n${nextNetId++}`,
            label: `n${nextNetId - 1}`,
            connections: [
                { componentId: portA.componentId, portName: portA.portName },
                { componentId: portB.componentId, portName: portB.portName },
            ],
            waypoints: wps,
        });
    }

    renderAll();
    updateOutput();
}

function findNetForPort(componentId, portName) {
    return graphState.nets.find(n =>
        n.connections.some(c => c.componentId === componentId && c.portName === portName)
    );
}

// ---------------------------------------------------------------------------
// Delete / Rotate / Clear
// ---------------------------------------------------------------------------

function clearSelection() {
    selectedComponentId = null;
    selectedNetId = null;
    updatePropertyPanel();
}

function deleteSelected() {
    if (selectedNetId) {
        graphState.nets = graphState.nets.filter(n => n.id !== selectedNetId);
        selectedNetId = null;
        renderAll();
        updateOutput();
        updateStatus();
        return;
    }
    if (selectedComponentId) {
        graphState.nets = graphState.nets.map(net => ({
            ...net,
            connections: net.connections.filter(c => c.componentId !== selectedComponentId)
        })).filter(net => net.connections.length >= 2);

        graphState.components = graphState.components.filter(c => c.id !== selectedComponentId);
        selectedComponentId = null;
        renderAll();
        updateOutput();
        updateStatus();
        return;
    }
    statusBar.textContent = 'Nothing selected \u2014 click a component or wire first';
    setTimeout(updateStatus, 2000);
}

function rotateSelected() {
    if (!selectedComponentId) {
        statusBar.textContent = 'Nothing selected \u2014 click a component first';
        setTimeout(updateStatus, 2000);
        return;
    }
    const comp = graphState.components.find(c => c.id === selectedComponentId);
    if (!comp) return;
    comp.rotation = ((comp.rotation || 0) + 90) % 360;
    renderAll();
    updateOutput();
}

function toggleCausalStroke() {
    if (!selectedNetId) {
        statusBar.textContent = 'No wire selected \u2014 click a wire first, then press K';
        setTimeout(updateStatus, 2000);
        return;
    }
    const net = graphState.nets.find(n => n.id === selectedNetId);
    if (!net) return;
    if (!net.causal) net.causal = 'end';
    else if (net.causal === 'end') net.causal = 'start';
    else net.causal = null;
    statusBar.textContent = net.causal ? `Causal stroke: ${net.causal}` : 'Causal stroke removed';
    setTimeout(updateStatus, 2000);
    renderAll();
    updateOutput();
}

function clearAll() {
    graphState.components = [];
    graphState.nets = [];
    nextComponentId = 0;
    nextNetId = 0;
    selectedComponentId = null;
    connectStartPort = null;
    renderAll();
    updateOutput();
}

// ---------------------------------------------------------------------------
// SVG rendering
// ---------------------------------------------------------------------------

function renderAll() {
    renderComponents();
    routedSegments = renderWires();
    scheduleComponentIds();
}

// Reuse the routed segments, including multi-terminal legs. Measuring SVG
// text after all DOM writes keeps one layout pass per animation frame.
let routedSegments = [];
let labelFrame = null;
function scheduleComponentIds() {
    if (!showComponentIds.checked || labelFrame !== null) return;
    labelFrame = requestAnimationFrame(() => {
        labelFrame = null;
        if (showComponentIds.checked) drawComponentIds();
    });
}

showComponentIds.addEventListener('change', () => {
    renderComponents(); // Add or remove native hover titles without changing the graph.
    componentIdsLayer.replaceChildren();
    scheduleComponentIds();
});

function drawComponentIds() {
    componentIdsLayer.replaceChildren();
    const scale = canvas.getScreenCTM()?.a;
    if (!scale) return;
    // Work in graph coordinates. Keep text readable at Fit and modest at high zoom.
    const px = 1 / scale;
    componentIdsLayer.setAttribute('font-size', Math.min(18 * px, Math.max(12 * px, 12)));
    const groups = [...componentsLayer.querySelectorAll('.component-group')];
    const labels = groups.map(group => {
        const text = document.createElementNS(canvas.namespaceURI, 'text');
        text.textContent = group.dataset.id;
        componentIdsLayer.appendChild(text);
        return text;
    });
    const sizes = labels.map(text => text.getBBox());
    const nodes = groups.map(group => {
        // Group bounds include the rotated symbol, its template label and its ports.
        const box = group.getBBox();
        const { e, f } = group.transform.baseVal.getItem(0).matrix;
        return new DOMRect(box.x + e, box.y + f, box.width, box.height);
    });
    const obstacles = [
        ...nodes,
        ...[...wiresLayer.querySelectorAll('.net-label')].map(el => DOMRect.fromRect(el.getBBox())),
        ...routedSegments.map(({ p1, p2 }) =>
            new DOMRect(p1.x, p1.y, p2.x - p1.x, p2.y - p1.y)),
    ];
    const view = canvas.viewBox.baseVal;
    const gap = 4 * px + 1;
    const margin = 1.5 * px + 1;
    const fits = box => box.left >= view.x && box.right <= view.x + view.width &&
        box.top >= view.y && box.bottom <= view.y + view.height &&
        !obstacles.some(other => box.left < other.right + margin && box.right > other.left - margin &&
            box.top < other.bottom + margin && box.bottom > other.top - margin);

    // Prefer centered captions. Offset to either side when a wire leaves a port.
    // If no nearby space is free, the component's title still gives the full ID.
    labels.forEach((text, i) => {
        const node = nodes[i];
        const { x, y, width, height } = sizes[i];
        const cx = node.x + node.width / 2;
        const cy = node.y + node.height / 2;
        const positions = [];
        for (const top of [node.bottom + gap, node.top - gap - height]) {
            for (const left of [cx - width / 2, cx + gap, cx - gap - width]) {
                positions.push(new DOMRect(left, top, width, height));
            }
        }
        for (const left of [node.right + gap, node.left - gap - width]) {
            for (const top of [cy - height / 2, cy + gap, cy - gap - height]) {
                positions.push(new DOMRect(left, top, width, height));
            }
        }
        const box = positions.find(fits);
        if (!box) {
            text.remove();
            return;
        }
        text.setAttribute('x', box.x - x);
        text.setAttribute('y', box.y - y);
        obstacles.push(box);
    });
}


function renderComponents() {
    componentsLayer.innerHTML = '';
    for (let ci = 0; ci < graphState.components.length; ci++) {
        const comp = graphState.components[ci];
        const def = COMPONENT_DEFS[comp.type];
        const rot = comp.rotation || 0;
        const { w, h } = getComponentSize(comp);
        const g = document.createElementNS('http://www.w3.org/2000/svg', 'g');
        g.setAttribute('class', 'component-group' + (comp.id === selectedComponentId ? ' selected' : ''));
        g.setAttribute('data-id', comp.id);
        g.setAttribute('data-comp-index', ci);
        g.setAttribute('transform', `translate(${comp.x}, ${comp.y})`);

        const rect = document.createElementNS('http://www.w3.org/2000/svg', 'rect');
        rect.setAttribute('class', 'component-outline');
        rect.setAttribute('x', '-4');
        rect.setAttribute('y', '-4');
        rect.setAttribute('width', w + 8);
        rect.setAttribute('height', h + 8);
        rect.setAttribute('rx', '3');
        rect.setAttribute('fill', 'none');
        rect.setAttribute('stroke', 'transparent');
        rect.setAttribute('stroke-width', '1.5');
        g.appendChild(rect);

        const imgGroup = document.createElementNS('http://www.w3.org/2000/svg', 'g');
        if (rot !== 0) {
            imgGroup.setAttribute('transform',
                `translate(${w / 2}, ${h / 2}) rotate(${rot}) translate(${-def.w / 2}, ${-def.h / 2})`
            );
        }
        if (showComponentIds.checked) {
            const title = document.createElementNS(canvas.namespaceURI, 'title');
            title.textContent = comp.id;
            imgGroup.appendChild(title);
        }
        const img = document.createElementNS('http://www.w3.org/2000/svg', 'image');
        img.setAttribute('href', def.svg);
        img.setAttribute('width', def.w);
        img.setAttribute('height', def.h);
        imgGroup.appendChild(img);
        g.appendChild(imgGroup);

        const label = document.createElementNS('http://www.w3.org/2000/svg', 'text');
        label.setAttribute('class', 'component-label');
        label.setAttribute('x', w / 2);
        label.setAttribute('y', h + 14);
        label.textContent = def.label;
        g.appendChild(label);

        for (const portName of Object.keys(def.ports)) {
            const pos = getPortWorldPos(comp, portName);
            if (!pos) continue;
            const circle = document.createElementNS('http://www.w3.org/2000/svg', 'circle');
            circle.setAttribute('class', 'port-circle');
            circle.setAttribute('cx', pos.x - comp.x);
            circle.setAttribute('cy', pos.y - comp.y);
            circle.setAttribute('r', '5');
            circle.dataset.componentId = comp.id;
            circle.dataset.portName = portName;

            const title = document.createElementNS('http://www.w3.org/2000/svg', 'title');
            title.textContent = portName;
            circle.appendChild(title);

            g.appendChild(circle);
        }

        componentsLayer.appendChild(g);
    }
}

function collectAllWireSegments() {
    const segments = [];
    for (const net of graphState.nets) {
        if (net.connections.length < 2) continue;
        if (net.connections.length === 2) {
            const pts = getNetPathPoints(net);
            for (let i = 0; i < pts.length - 1; i++) {
                segments.push({ netId: net.id, p1: pts[i], p2: pts[i + 1] });
            }
        } else {
            const multiResult = getMultiNetLegs(net);
            if (multiResult && multiResult.legs) {
                for (const leg of multiResult.legs) {
                    for (let i = 0; i < leg.length - 1; i++) {
                        segments.push({ netId: net.id, p1: leg[i], p2: leg[i + 1] });
                    }
                }
            }
        }
    }
    return segments;
}

function findWireCrossings(allSegments) {
    const crossMap = new Map();
    for (let a = 0; a < allSegments.length; a++) {
        const sa = allSegments[a];
        const aH = Math.abs(sa.p1.y - sa.p2.y) < 1;
        const aV = Math.abs(sa.p1.x - sa.p2.x) < 1;
        if (!aH && !aV) continue;
        for (let b = a + 1; b < allSegments.length; b++) {
            const sb = allSegments[b];
            if (sb.netId === sa.netId) continue;
            const bH = Math.abs(sb.p1.y - sb.p2.y) < 1;
            const bV = Math.abs(sb.p1.x - sb.p2.x) < 1;
            if (!bH && !bV) continue;
            if (aH === bH) continue;
            const h = aH ? sa : sb;
            const v = aH ? sb : sa;
            const hy = h.p1.y;
            const hx1 = Math.min(h.p1.x, h.p2.x);
            const hx2 = Math.max(h.p1.x, h.p2.x);
            const vx = v.p1.x;
            const vy1 = Math.min(v.p1.y, v.p2.y);
            const vy2 = Math.max(v.p1.y, v.p2.y);
            if (vx > hx1 + 2 && vx < hx2 - 2 && hy > vy1 + 2 && hy < vy2 - 2) {
                const pt = { x: vx, y: hy };
                const hKey = `${h.netId}:${h.p1.x},${h.p1.y}-${h.p2.x},${h.p2.y}`;
                if (!crossMap.has(hKey)) crossMap.set(hKey, []);
                crossMap.get(hKey).push(pt);
            }
        }
    }
    return crossMap;
}

function getCrossingsForPath(points, netId, crossMap) {
    const result = [];
    for (let i = 0; i < points.length - 1; i++) {
        const segKey = `${netId}:${points[i].x},${points[i].y}-${points[i + 1].x},${points[i + 1].y}`;
        const hits = crossMap.get(segKey);
        if (hits) {
            for (const pt of hits) result.push({ segIdx: i, x: pt.x, y: pt.y });
        }
    }
    return result;
}

function renderWires() {
    wiresLayer.innerHTML = '';

    const allSegs = collectAllWireSegments();
    const crossMap = findWireCrossings(allSegs);

    for (const net of graphState.nets) {
        if (net.connections.length < 2) continue;

        const isSel = net.id === selectedNetId;
        const wireClass = isSel ? 'wire wire-selected' : 'wire';

        if (net.connections.length === 2) {
            const pts = getNetPathPoints(net);
            if (pts.length < 2) continue;
            const crossings = getCrossingsForPath(pts, net.id, crossMap);

            const path = document.createElementNS('http://www.w3.org/2000/svg', 'path');
            path.setAttribute('class', wireClass);
            path.setAttribute('d', buildSvgPathD(pts, crossings));
            path.dataset.netId = net.id;
            applyEdgeMarkers(path, isSel, net);
            wiresLayer.appendChild(path);

            for (let i = 0; i < pts.length - 1; i++) {
                const isH = segIsHorizontal(pts[i], pts[i + 1]);
                const hitLine = document.createElementNS('http://www.w3.org/2000/svg', 'line');
                hitLine.setAttribute('x1', pts[i].x);
                hitLine.setAttribute('y1', pts[i].y);
                hitLine.setAttribute('x2', pts[i + 1].x);
                hitLine.setAttribute('y2', pts[i + 1].y);
                const dragClass = domainConfig.routing_mode === 'direct' ? '' : (isH ? 'draggable-h' : 'draggable-v');
                hitLine.setAttribute('class', `wire-seg ${dragClass}`);
                hitLine.dataset.netId = net.id;
                hitLine.dataset.segIndex = i;
                wiresLayer.appendChild(hitLine);
            }

            const wps = net.waypoints || [];
            for (let i = 0; i < wps.length; i++) {
                const dot = document.createElementNS('http://www.w3.org/2000/svg', 'circle');
                dot.setAttribute('class', 'wire-bend' + (isSel ? ' visible' : ''));
                dot.setAttribute('cx', wps[i].x);
                dot.setAttribute('cy', wps[i].y);
                dot.setAttribute('r', '4');
                dot.dataset.netId = net.id;
                dot.dataset.wpIndex = i;
                wiresLayer.appendChild(dot);
            }

            const labelPt = pts[0];
            const labelEl = document.createElementNS('http://www.w3.org/2000/svg', 'text');
            labelEl.setAttribute('class', 'net-label');
            labelEl.setAttribute('x', labelPt.x + 8);
            labelEl.setAttribute('y', labelPt.y - 8);
            labelEl.textContent = net.label;
            wiresLayer.appendChild(labelEl);
        } else {
            const multiResult = getMultiNetLegs(net);
            if (multiResult && multiResult.legs) {
                for (const leg of multiResult.legs) {
                    const legCrossings = getCrossingsForPath(leg, net.id, crossMap);
                    const path = document.createElementNS('http://www.w3.org/2000/svg', 'path');
                    path.setAttribute('class', wireClass);
                    path.setAttribute('d', buildSvgPathD(leg, legCrossings));
                    path.dataset.netId = net.id;
                    applyEdgeMarkers(path, isSel, net);
                    wiresLayer.appendChild(path);
                }
                if (domainConfig.junction_style === 'dot') {
                    for (const jpt of multiResult.junctions) {
                        const dot = document.createElementNS('http://www.w3.org/2000/svg', 'circle');
                        dot.setAttribute('cx', jpt.x);
                        dot.setAttribute('cy', jpt.y);
                        dot.setAttribute('r', '4');
                        dot.setAttribute('fill', isSel ? '#5568d3' : '#2c3e50');
                        wiresLayer.appendChild(dot);
                    }
                }
            }

            const firstPos = (() => {
                const conn = net.connections[0];
                const comp = graphState.components.find(c => c.id === conn.componentId);
                return comp ? getPortWorldPos(comp, conn.portName) : null;
            })();
            if (firstPos) {
                const labelEl = document.createElementNS('http://www.w3.org/2000/svg', 'text');
                labelEl.setAttribute('class', 'net-label');
                labelEl.setAttribute('x', firstPos.x + 8);
                labelEl.setAttribute('y', firstPos.y - 8);
                labelEl.textContent = net.label;
                wiresLayer.appendChild(labelEl);
            }
        }
    }
    return allSegs;
}

function clearPreview() {
    previewLayer.innerHTML = '';
}

function clearPortHighlights() {
    document.querySelectorAll('.port-circle.highlight').forEach(el => el.classList.remove('highlight'));
}

// ---------------------------------------------------------------------------
// Canvas event handling
// ---------------------------------------------------------------------------

function getSVGPoint(e) {
    const pt = canvas.createSVGPoint();
    pt.x = e.clientX;
    pt.y = e.clientY;
    const svgPt = pt.matrixTransform(canvas.getScreenCTM().inverse());
    return { x: svgPt.x, y: svgPt.y };
}

canvas.addEventListener('mousedown', (e) => {
    // Pan: middle-click or Space+left-click
    if (e.button === 1 || (e.button === 0 && spaceHeld)) {
        e.preventDefault();
        panState = {
            startClientX: e.clientX,
            startClientY: e.clientY,
            startViewX: viewState.x,
            startViewY: viewState.y,
        };
        canvas.style.cursor = 'grabbing';
        return;
    }

    const pt = getSVGPoint(e);
    const clickedComp = findComponentAt(pt.x, pt.y);

    // Connect mode: handle port clicks; if no port hit, fall through to select/drag
    if (interactionMode === 'connect') {
        const port = findPortAt(pt.x, pt.y);
        if (port) {
            if (!connectStartPort) {
                connectStartPort = port;
                const circle = document.querySelector(
                    `.port-circle[data-component-id="${port.componentId}"][data-port-name="${port.portName}"]`
                );
                if (circle) circle.classList.add('highlight');
                updateStatus();
            } else {
                if (port.componentId === connectStartPort.componentId && port.portName === connectStartPort.portName) return;
                connectPorts(connectStartPort, port);
                connectStartPort = null;
                clearPreview();
                clearPortHighlights();
                updateStatus();
            }
            return;
        }
        // No port clicked — fall through to selection/drag below
    }

    // Clicking a component selects it and starts drag (works in ANY mode)
    if (clickedComp) {
        clearSelection();
        selectedComponentId = clickedComp.id;
        dragState = { componentId: clickedComp.id, offsetX: pt.x - clickedComp.x, offsetY: pt.y - clickedComp.y };
        canvas.style.cursor = 'grabbing';
        renderAll();
        updatePropertyPanel();
        updateStatus();
        return;
    }

    // Clicking a waypoint dot: treat as dragging its outgoing segment (orthogonal only)
    const wpHit = findWaypointAt(pt.x, pt.y);
    if (wpHit && wpHit.net.connections.length === 2 && domainConfig.routing_mode !== 'direct') {
        clearSelection();
        selectedNetId = wpHit.net.id;
        const net = wpHit.net;
        const wps = net.waypoints || [];
        const wi = wpHit.wpIndex;
        const outSegIdx = wi + 1;
        const pts = getNetPathPoints(net);
        const isH = segIsHorizontal(pts[outSegIdx], pts[outSegIdx + 1]);
        const axis = isH ? 'y' : 'x';
        const indices = [wi];
        if (wi + 1 < wps.length) indices.push(wi + 1);
        wireDragState = {
            netId: net.id, axis, mode: 'mid',
            wpIndices: indices,
            startMouse: axis === 'x' ? pt.x : pt.y,
            startValues: indices.map(idx => axis === 'x' ? wps[idx].x : wps[idx].y),
        };
        canvas.style.cursor = axis === 'x' ? 'ew-resize' : 'ns-resize';
        renderAll();
        updateStatus();
        return;
    }

    // Clicking a wire: start segment drag (orthogonal only)
    const seg = findSegmentAt(pt.x, pt.y);
    if (seg) {
        clearSelection();
        selectedNetId = seg.net.id;
        if (seg.canDrag && seg.net.connections.length === 2 && domainConfig.routing_mode !== 'direct') {
            const wps = seg.net.waypoints || [];
            const pts = getNetPathPoints(seg.net);
            const i = seg.segIndex;
            const isFirst = (i === 0);
            const isLast = (i === pts.length - 2);
            const isMid = !isFirst && !isLast;

            if (isMid) {
                const wpI = i - 1, wpJ = i;
                const indices = [];
                if (wpI >= 0 && wpI < wps.length) indices.push(wpI);
                if (wpJ >= 0 && wpJ < wps.length && wpJ !== wpI) indices.push(wpJ);
                wireDragState = {
                    netId: seg.net.id, axis: seg.axis, mode: 'mid',
                    wpIndices: indices,
                    startMouse: seg.axis === 'x' ? pt.x : pt.y,
                    startValues: indices.map(idx => seg.axis === 'x' ? wps[idx].x : wps[idx].y),
                };
            } else {
                wireDragState = {
                    netId: seg.net.id, axis: seg.axis,
                    mode: isFirst ? 'first' : 'last',
                    startMouse: seg.axis === 'x' ? pt.x : pt.y,
                };
            }
            canvas.style.cursor = seg.axis === 'x' ? 'ew-resize' : 'ns-resize';
        }
        renderAll();
        updateStatus();
        return;
    }

    // Clicking empty canvas in place mode adds a component
    if (interactionMode === 'place') {
        placeComponent(selectedPaletteType, pt.x, pt.y);
        return;
    }

    // Clicking empty canvas deselects
    clearSelection();
    renderAll();
    updateStatus();
});

canvas.addEventListener('mousemove', (e) => {
    if (panState) {
        const dx = (e.clientX - panState.startClientX) / viewState.zoom;
        const dy = (e.clientY - panState.startClientY) / viewState.zoom;
        viewState.x = panState.startViewX - dx;
        viewState.y = panState.startViewY - dy;
        applyViewBox();
        return;
    }

    const pt = getSVGPoint(e);

    if (interactionMode === 'connect' && connectStartPort) {
        clearPreview();
        const comp = graphState.components.find(c => c.id === connectStartPort.componentId);
        let previewPts;
        if (comp) {
            const a = { x: connectStartPort.x, y: connectStartPort.y };
            const b = { x: pt.x, y: pt.y };

            if (domainConfig.routing_mode === 'direct') {
                previewPts = [a, b];
            } else {
                const dA = getPortExitDir(comp, connectStartPort.portName);
                const targetPort = findPortAt(pt.x, pt.y, connectStartPort.componentId);
                const targetComp = targetPort ? graphState.components.find(c => c.id === targetPort.componentId) : null;
                const dB = targetComp ? getPortExitDir(targetComp, targetPort.portName) : null;
                const aIsH = dA.dy === 0;
                const bIsH = dB ? dB.dy === 0 : aIsH;

                if (aIsH && bIsH) {
                    const stubB = dB ? b.x + dB.dx * WIRE_STUB : b.x;
                    const midX = snapToGrid((a.x + dA.dx * WIRE_STUB + stubB) / 2);
                    previewPts = [a, { x: midX, y: a.y }, { x: midX, y: b.y }, b];
                } else if (!aIsH && !bIsH) {
                    const stubB = dB ? b.y + dB.dy * WIRE_STUB : b.y;
                    const midY = snapToGrid((a.y + dA.dy * WIRE_STUB + stubB) / 2);
                    previewPts = [a, { x: a.x, y: midY }, { x: b.x, y: midY }, b];
                } else if (aIsH) {
                    previewPts = [a, { x: b.x, y: a.y }, b];
                } else {
                    previewPts = [a, { x: a.x, y: b.y }, b];
                }
            }
        } else {
            previewPts = [{ x: connectStartPort.x, y: connectStartPort.y }, { x: pt.x, y: pt.y }];
        }
        const path = document.createElementNS('http://www.w3.org/2000/svg', 'path');
        path.setAttribute('class', 'wire-preview');
        path.setAttribute('d', buildSvgPathD(previewPts));
        applyEdgeMarkers(path, false);
        previewLayer.appendChild(path);
    }

    if (wireDragState) {
        const net = graphState.nets.find(n => n.id === wireDragState.netId);
        if (!net || !net.waypoints) { /* skip */ }
        else if (wireDragState.mode === 'mid') {
            const mouseVal = wireDragState.axis === 'x' ? pt.x : pt.y;
            const delta = mouseVal - wireDragState.startMouse;
            for (let k = 0; k < wireDragState.wpIndices.length; k++) {
                const wi = wireDragState.wpIndices[k];
                const newVal = snapToGrid(wireDragState.startValues[k] + delta);
                if (wireDragState.axis === 'x') net.waypoints[wi].x = newVal;
                else net.waypoints[wi].y = newVal;
            }
            renderAll();
        } else if (wireDragState.mode === 'first' || wireDragState.mode === 'last') {
            const mouseVal = wireDragState.axis === 'x' ? pt.x : pt.y;
            const snapped = snapToGrid(mouseVal);
            if (!wireDragState.inserted) {
                const pts = getNetPathPoints(net);
                if (wireDragState.mode === 'first') {
                    const port = pts[0];
                    const wp0 = net.waypoints[0];
                    if (wireDragState.axis === 'y') {
                        net.waypoints.splice(0, 0, { x: port.x, y: snapped });
                        if (wp0) wp0.y = snapped;
                    } else {
                        net.waypoints.splice(0, 0, { x: snapped, y: port.y });
                        if (wp0) wp0.x = snapped;
                    }
                } else {
                    const port = pts[pts.length - 1];
                    const wpLast = net.waypoints[net.waypoints.length - 1];
                    if (wireDragState.axis === 'y') {
                        net.waypoints.push({ x: port.x, y: snapped });
                        if (wpLast) wpLast.y = snapped;
                    } else {
                        net.waypoints.push({ x: snapped, y: port.y });
                        if (wpLast) wpLast.x = snapped;
                    }
                }
                const newWps = net.waypoints;
                const idxA = wireDragState.mode === 'first' ? 0 : newWps.length - 2;
                const idxB = wireDragState.mode === 'first' ? 1 : newWps.length - 1;
                wireDragState.inserted = true;
                wireDragState.mode = 'mid';
                wireDragState.wpIndices = [idxA, idxB];
                wireDragState.startMouse = mouseVal;
                wireDragState.startValues = [
                    wireDragState.axis === 'x' ? newWps[idxA].x : newWps[idxA].y,
                    wireDragState.axis === 'x' ? newWps[idxB].x : newWps[idxB].y,
                ];
            }
            renderAll();
        }
    }

    if (dragState) {
        const comp = graphState.components.find(c => c.id === dragState.componentId);
        if (comp) {
            comp.x = snapToGrid(pt.x - dragState.offsetX);
            comp.y = snapToGrid(pt.y - dragState.offsetY);
            for (const net of graphState.nets) {
                if (net.connections.some(c => c.componentId === dragState.componentId)) {
                    autoRouteNet(net);
                }
            }
            renderAll();
        }
    }
});

canvas.addEventListener('mouseup', () => {
    if (panState) {
        panState = null;
        const cursors = { place: 'crosshair', connect: 'pointer', move: 'grab' };
        canvas.style.cursor = cursors[interactionMode] || 'default';
        return;
    }
    const hadDrag = wireDragState || dragState;
    if (wireDragState) {
        const net = graphState.nets.find(n => n.id === wireDragState.netId);
        if (net) cleanupNet(net);
    }
    wireDragState = null;
    dragState = null;
    if (hadDrag) {
        const cursors = { place: 'crosshair', connect: 'pointer', move: 'grab' };
        canvas.style.cursor = cursors[interactionMode] || 'default';
        renderAll();
        updateOutput();
    }
});

canvas.addEventListener('dblclick', (e) => {
    const pt = getSVGPoint(e);

    // Double-click a waypoint dot: remove it and its neighbor to merge segments (orthogonal only)
    const wpHit = findWaypointAt(pt.x, pt.y);
    if (wpHit && wpHit.net.connections.length === 2 && domainConfig.routing_mode !== 'direct') {
        const net = wpHit.net;
        const wps = net.waypoints;
        if (wps.length <= 2) {
            const connA = net.connections[0], connB = net.connections[1];
            const compA = graphState.components.find(c => c.id === connA.componentId);
            const compB = graphState.components.find(c => c.id === connB.componentId);
            if (compA && compB) {
                net.waypoints = computeDefaultWaypoints(compA, connA.portName, compB, connB.portName);
            }
        } else {
            const idx = wpHit.wpIndex;
            const removeStart = Math.max(0, idx - 1);
            const removeCount = Math.min(2, wps.length - removeStart);
            wps.splice(removeStart, removeCount);
        }
        cleanupNet(net);
        renderAll();
        updateOutput();
        return;
    }

    // Double-click a segment: insert a waypoint pair to split it into 3 (orthogonal only)
    const seg = findSegmentAt(pt.x, pt.y);
    if (seg && seg.net.connections.length === 2 && domainConfig.routing_mode !== 'direct') {
        const net = seg.net;
        const pts = getNetPathPoints(net);
        const si = seg.segIndex;
        const p1 = pts[si], p2 = pts[si + 1];
        const isH = segIsHorizontal(p1, p2);

        if (isH) {
            const midX = snapToGrid((p1.x + p2.x) / 2);
            net.waypoints.splice(si, 0,
                { x: midX, y: p1.y },
                { x: midX, y: p1.y }
            );
        } else {
            const midY = snapToGrid((p1.y + p2.y) / 2);
            net.waypoints.splice(si, 0,
                { x: p1.x, y: midY },
                { x: p1.x, y: midY }
            );
        }
        cleanupNet(net);
        selectedNetId = net.id;
        renderAll();
        updateOutput();
    }
});

canvas.addEventListener('contextmenu', (e) => e.preventDefault());

// ---------------------------------------------------------------------------
// Wheel zoom
// ---------------------------------------------------------------------------

canvas.addEventListener('wheel', (e) => {
    e.preventDefault();
    const delta = -Math.sign(e.deltaY) * ZOOM_STEP;
    zoomAtPoint(e.clientX, e.clientY, viewState.zoom + delta);
}, { passive: false });

// Prevent browser zoom on Ctrl+wheel over the canvas container
canvasContainer.addEventListener('wheel', (e) => {
    if (e.ctrlKey) e.preventDefault();
}, { passive: false });

// ---------------------------------------------------------------------------
// Keyboard shortcuts
// ---------------------------------------------------------------------------

document.addEventListener('keydown', (e) => {
    if ((e.ctrlKey || e.metaKey) && e.key === 's') {
        e.preventDefault();
        saveGraph();
        return;
    }
    const tag = e.target.tagName;
    if (tag === 'INPUT' || tag === 'TEXTAREA' || tag === 'SELECT') return;
    if (e.key === ' ') { spaceHeld = true; canvas.style.cursor = 'grab'; e.preventDefault(); return; }
    if (e.key === 'p' || e.key === 'P') setMode('place');
    else if (e.key === 'c' || e.key === 'C') setMode('connect');
    else if (e.key === 'm' || e.key === 'M') setMode('move');
    else if (e.key === 'r' || e.key === 'R') rotateSelected();
    else if (e.key === 'k' || e.key === 'K') toggleCausalStroke();
    else if (e.key === 'Delete' || e.key === 'Backspace') deleteSelected();
    else if (e.key === 'Escape') {
        connectStartPort = null;
        clearPreview();
        clearPortHighlights();
        clearSelection();
        renderAll();
        updateStatus();
    }
});

document.addEventListener('keyup', (e) => {
    if (e.key === ' ') {
        spaceHeld = false;
        const cursors = { place: 'crosshair', connect: 'pointer', move: 'grab' };
        canvas.style.cursor = cursors[interactionMode] || 'default';
    }
});

// ---------------------------------------------------------------------------
// Toolbar buttons
// ---------------------------------------------------------------------------

document.getElementById('modePlace').addEventListener('click', () => setMode('place'));
document.getElementById('modeConnect').addEventListener('click', () => setMode('connect'));
document.getElementById('modeMove').addEventListener('click', () => setMode('move'));
document.getElementById('btnDelete').addEventListener('click', deleteSelected);
document.getElementById('btnClear').addEventListener('click', clearAll);
document.getElementById('btnExportTypst').addEventListener('click', copyTypstToClipboard);

const btnRotate = document.getElementById('btnRotate');
if (btnRotate) btnRotate.addEventListener('click', rotateSelected);

const btnCleanWires = document.getElementById('btnCleanWires');
if (btnCleanWires) btnCleanWires.addEventListener('click', autoRouteAllNets);

const btnVerify = document.getElementById('btnVerify');
if (btnVerify) btnVerify.addEventListener('click', verifyGraph);

const btnSave = document.getElementById('btnSave');
if (btnSave) btnSave.addEventListener('click', saveGraph);
const btnSaveAs = document.getElementById('btnSaveAs');
if (btnSaveAs) btnSaveAs.addEventListener('click', saveGraphAs);
const btnLoad = document.getElementById('btnLoad');
if (btnLoad) btnLoad.addEventListener('click', showLoadDialog);

// Simulate button is wired in initApp() after loadComponentDefs() populates domainConfig

document.getElementById('btnZoomIn').addEventListener('click', () => {
    const rect = canvasContainer.getBoundingClientRect();
    zoomAtPoint(rect.left + rect.width / 2, rect.top + rect.height / 2, viewState.zoom + ZOOM_STEP);
});
document.getElementById('btnZoomOut').addEventListener('click', () => {
    const rect = canvasContainer.getBoundingClientRect();
    zoomAtPoint(rect.left + rect.width / 2, rect.top + rect.height / 2, viewState.zoom - ZOOM_STEP);
});
document.getElementById('btnFit').addEventListener('click', fitToContent);

// ---------------------------------------------------------------------------
// Output panel
// ---------------------------------------------------------------------------

let activeTab = 'matrix';
const astOptions = document.getElementById('astOptions');
const astComponentIds = document.getElementById('astComponentIds');
astComponentIds.addEventListener('change', updateOutput);

document.querySelectorAll('.output-tab').forEach(tab => {
    tab.addEventListener('click', () => {
        document.querySelectorAll('.output-tab').forEach(t => t.classList.remove('active'));
        tab.classList.add('active');
        activeTab = tab.dataset.tab;
        astOptions.hidden = activeTab !== 'ast';
        updateOutput();
    });
});

function updateOutput() {
    explorer?.graphChanged();
    try {
        if (activeTab === 'matrix') outputContent.innerHTML = renderMatrixHTML();
        else if (activeTab === 'ast') {
            const ast = buildEditorAST({ includeComponentIds: astComponentIds.checked });
            // IDs from loaded graphs are text, including any markup-like characters.
            const pre = document.createElement('pre');
            pre.textContent = JSON.stringify(ast, null, 2);
            outputContent.replaceChildren(pre);
        }
        else if (activeTab === 'typst') outputContent.innerHTML = `<pre>${generateTypst()}</pre>`;
    } catch (e) {
        const error = document.createElement('pre');
        error.style.color = '#dc3545';
        error.textContent = `Error: ${e.message}`;
        outputContent.replaceChildren(error);
    }
}

// ---------------------------------------------------------------------------
// Incidence matrix generation
// ---------------------------------------------------------------------------

function buildIncidenceMatrix() {
    return buildIncidenceMatrixJS();
}

function buildPortIndex() {
    const ports = [];
    for (let ci = 0; ci < graphState.components.length; ci++) {
        const comp = graphState.components[ci];
        const def = COMPONENT_DEFS[comp.type];
        if (!def) continue;
        for (const pname of Object.keys(def.ports)) {
            ports.push({ ci, portName: pname });
        }
    }
    return ports;
}

function buildIncidenceMatrixJS() {
    const portIndex = buildPortIndex();
    const v = graphState.nets.length;
    const p = portIndex.length;
    const entries = [];

    for (let ni = 0; ni < graphState.nets.length; ni++) {
        const net = graphState.nets[ni];
        for (let ci_conn = 0; ci_conn < net.connections.length; ci_conn++) {
            const conn = net.connections[ci_conn];
            const ci = graphState.components.findIndex(c => c.id === conn.componentId);
            if (ci < 0) continue;
            const def = COMPONENT_DEFS[graphState.components[ci].type];
            if (!def) continue;
            const pi = portIndex.findIndex(e => e.ci === ci && e.portName === conn.portName);
            if (pi < 0) continue;
            const value = ci_conn === 0 ? 1 : -1;
            entries.push({ net: ni, port: pi, value });
        }
    }
    const port_labels = portIndex.map(e => `${e.ci}:${e.portName}`);
    return {
        entries, v, p, nnz: entries.length,
        net_labels: graphState.nets.map(n => n.label),
        port_labels,
    };
}

function cooToDense(inc) {
    const dense = Array.from({ length: inc.v }, () => Array(inc.p).fill(0));
    for (const e of inc.entries) dense[e.net][e.port] = e.value;
    return dense;
}

function renderMatrixHTML() {
    if (graphState.components.length === 0) {
        return '<pre style="color:#666">Place components and connect their ports to see the incidence matrix.</pre>';
    }

    const inc = buildIncidenceMatrix();
    const dense = cooToDense(inc);
    let html = '<table class="matrix-table"><tr><th></th>';
    for (const label of inc.port_labels) {
        const [ci, pname] = label.split(':');
        const comp = graphState.components[parseInt(ci, 10)];
        const shortType = comp ? (COMPONENT_DEFS[comp.type]?.label || comp.type) : ci;
        html += `<th>${shortType}<sub>${ci}</sub>:${pname}</th>`;
    }
    html += '</tr>';
    for (let i = 0; i < inc.v; i++) {
        html += `<tr><th>${inc.net_labels[i]}</th>`;
        for (let j = 0; j < inc.p; j++) {
            const val = dense[i][j];
            const cls = val > 0 ? 'pos' : val < 0 ? 'neg' : 'zero';
            html += `<td class="${cls}">${val}</td>`;
        }
        html += '</tr>';
    }
    html += '</table>';

    html += `<pre style="margin-top:12px;color:#888">V=${inc.v} nets, P=${inc.p} ports, nnz=${inc.nnz}</pre>`;
    return html;
}

// ---------------------------------------------------------------------------
// EditorNode AST generation
// ---------------------------------------------------------------------------

function buildEditorAST({ includeComponentIds = false } = {}) {
    const ast = buildEditorASTJS();
    if (!includeComponentIds) return ast;

    // ADR-037: keep graph's four arguments and every child operation unchanged.
    // Rebuild in the same order as args[1].List after every edit or load.
    const ids = graphState.components.map(c => c.id);
    if (ids.some(id => typeof id !== 'string' || !id.trim()) || new Set(ids).size !== ids.length) {
        throw new Error('Component IDs must be nonempty, unique strings to include them in the AST.');
    }
    ast.Operation.metadata = { 'kleis.graph': { component_ids: ids } };
    return ast;
}

function buildEditorASTJS() {
    const inc = buildIncidenceMatrixJS();

    const flatTriples = [];
    for (const e of inc.entries) {
        flatTriples.push({ Const: String(e.net) });
        flatTriples.push({ Const: String(e.port) });
        flatTriples.push({ Const: String(e.value) });
    }
    const topologyNode = {
        Operation: {
            name: 'SparseMatrix',
            args: [
                { Const: String(inc.v) },
                { Const: String(inc.p) },
                { List: flatTriples }
            ]
        }
    };

    const componentNodes = graphState.components.map(comp => {
        const args = [];
        if (comp.params) {
            const def = COMPONENT_DEFS[comp.type];
            if (def && def.params) {
                for (const p of def.params) {
                    args.push({ Const: String(comp.params[p.name] ?? p.default) });
                }
            }
        }
        return { Operation: { name: comp.type, args } };
    });

    const netLabels = graphState.nets.map(net => ({ Const: `"${net.label}"` }));
    const portLabels = inc.port_labels.map(l => ({ Const: `"${l}"` }));

    return {
        Operation: {
            name: 'graph',
            args: [
                topologyNode,
                { List: componentNodes },
                { List: netLabels },
                { List: portLabels }
            ]
        }
    };
}

// ---------------------------------------------------------------------------
// Typst schematic export
// ---------------------------------------------------------------------------

// 1 canvas pixel = 0.02cm in Typst output
const PX_TO_CM = 0.02;

function pxToCm(px) {
    return (px * PX_TO_CM).toFixed(2);
}

function generateTypst() {
    if (graphState.components.length === 0) return '// Place components to generate Typst';

    // Compute bounding box to size the page
    let minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity;
    for (const comp of graphState.components) {
        const { w, h } = getComponentSize(comp);
        minX = Math.min(minX, comp.x);
        minY = Math.min(minY, comp.y);
        maxX = Math.max(maxX, comp.x + w);
        maxY = Math.max(maxY, comp.y + h);
    }
    const margin = 40;
    const pageW = Math.max(8, Math.ceil((maxX - minX + margin * 2) * PX_TO_CM));
    const pageH = Math.max(6, Math.ceil((maxY - minY + margin * 2) * PX_TO_CM));
    const offX = minX - margin;
    const offY = minY - margin;

    let lines = [
        `#set page(width: ${pageW}cm, height: ${pageH}cm, margin: 0.5cm)`,
        '#set text(size: 8pt)',
        '',
    ];

    for (const comp of graphState.components) {
        const def = COMPONENT_DEFS[comp.type];
        const { w, h } = getComponentSize(comp);
        const dx = pxToCm(comp.x - offX);
        const dy = pxToCm(comp.y - offY);
        const tw = pxToCm(w);
        const th = pxToCm(h);
        const svgPath = (def.svg || '').replace(/^\//, '');
        const rot = comp.rotation || 0;

        if (rot !== 0) {
            lines.push(`#place(dx: ${dx}cm, dy: ${dy}cm, rotate(${rot}deg, image("${svgPath}", width: ${pxToCm(def.w)}cm, height: ${pxToCm(def.h)}cm)))`);
        } else {
            lines.push(`#place(dx: ${dx}cm, dy: ${dy}cm, image("${svgPath}", width: ${tw}cm, height: ${th}cm))`);
        }
    }

    lines.push('');

    function typstArrowhead(from, to) {
        const s = (v) => `${pxToCm(v)}cm`;
        const dx = to.x - from.x;
        const dy = to.y - from.y;
        const len = Math.hypot(dx, dy);
        if (len < 1) return null;
        const ux = dx / len, uy = dy / len;
        const headLen = 8;
        const headW = 4;
        const bx = to.x - ux * headLen, by = to.y - uy * headLen;
        const p1x = bx - uy * headW, p1y = by + ux * headW;
        const p2x = bx + uy * headW, p2y = by - ux * headW;
        return `#polygon(fill: black, (${s(to.x)}, ${s(to.y)}), (${s(p1x)}, ${s(p1y)}), (${s(p2x)}, ${s(p2y)}))`;
    }

    function typstCausalBar(from, to) {
        const s = (v) => `${pxToCm(v)}cm`;
        const dx = to.x - from.x;
        const dy = to.y - from.y;
        const len = Math.hypot(dx, dy);
        if (len < 1) return null;
        const ux = dx / len, uy = dy / len;
        const barW = 6;
        const p1x = to.x - uy * barW, p1y = to.y + ux * barW;
        const p2x = to.x + uy * barW, p2y = to.y - ux * barW;
        return `#line(start: (${s(p1x)}, ${s(p1y)}), end: (${s(p2x)}, ${s(p2y)}), stroke: 1pt)`;
    }

    function typstLines(pts, net) {
        const s = (v) => `${pxToCm(v)}cm`;
        const result = [];
        for (let i = 0; i < pts.length - 1; i++) {
            result.push(`#line(start: (${s(pts[i].x)}, ${s(pts[i].y)}), end: (${s(pts[i + 1].x)}, ${s(pts[i + 1].y)}), stroke: 0.5pt)`);
        }
        if (domainConfig.edge_decoration !== 'none' && pts.length >= 2) {
            const head = typstArrowhead(pts[pts.length - 2], pts[pts.length - 1]);
            if (head) result.push(head);
        }
        if (net && net.causal && pts.length >= 2) {
            if (net.causal === 'end') {
                const bar = typstCausalBar(pts[pts.length - 2], pts[pts.length - 1]);
                if (bar) result.push(bar);
            } else if (net.causal === 'start') {
                const bar = typstCausalBar(pts[1], pts[0]);
                if (bar) result.push(bar);
            }
        }
        return result;
    }

    for (const net of graphState.nets) {
        if (net.connections.length < 2) continue;

        if (net.connections.length === 2) {
            const pts = getNetPathPoints(net);
            const shifted = pts.map(p => ({ x: p.x - offX, y: p.y - offY }));
            lines.push(...typstLines(shifted, net));
        } else {
            const multiResult = getMultiNetLegs(net);
            if (multiResult && multiResult.legs) {
                for (const leg of multiResult.legs) {
                    const shifted = leg.map(p => ({ x: p.x - offX, y: p.y - offY }));
                    lines.push(...typstLines(shifted, net));
                }
            }
        }
    }

    return lines.join('\n');
}

function copyTypstToClipboard() {
    const typst = generateTypst();
    navigator.clipboard.writeText(typst).then(() => {
        statusBar.textContent = 'Typst copied to clipboard!';
        setTimeout(updateStatus, 2000);
    });
}

// ---------------------------------------------------------------------------
// Save / Load
// ---------------------------------------------------------------------------

let currentFilePath = null;

function getGraphStateForSave() {
    const domain = DOMAIN_FILTER || 'unknown';
    return {
        domain,
        components: graphState.components.map(c => {
            const def = COMPONENT_DEFS[c.type];
            return {
                id: c.id,
                type: c.type,
                component_type: def?.componentType || c.type,
                x: c.x,
                y: c.y,
                rotation: c.rotation || 0,
                params: c.params || {},
            };
        }),
        nets: graphState.nets.map(n => ({
            id: n.id,
            label: n.label || n.id,
            connections: n.connections,
            waypoints: n.waypoints || [],
            causal: n.causal || null,
        })),
    };
}

async function saveGraph() {
    if (!currentFilePath) {
        saveGraphAs();
        return;
    }
    await doSave(currentFilePath);
}

async function saveGraphAs() {
    const defaultName = currentFilePath
        ? currentFilePath.split('/').pop().replace('.kleis', '')
        : 'untitled';
    const startDir = currentFilePath
        ? currentFilePath.substring(0, currentFilePath.lastIndexOf('/'))
        : null;
    openFilePicker('save', startDir || null, defaultName, (path) => {
        doSave(path);
    });
}

async function doSave(path) {
    const payload = getGraphStateForSave();
    payload.path = path;
    statusBar.textContent = `Saving to ${path}...`;
    try {
        const resp = await fetch('/api/save_graph', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(payload),
        });
        const data = await resp.json();
        if (data.ok) {
            currentFilePath = data.path;
            statusBar.textContent = `Saved: ${data.path}`;
        } else {
            statusBar.textContent = `Save failed: ${data.error}`;
        }
    } catch (e) {
        statusBar.textContent = `Save error: ${e.message}`;
    }
    setTimeout(updateStatus, 3000);
}

async function showLoadDialog() {
    const domain = DOMAIN_FILTER || 'unknown';
    const startDir = currentFilePath
        ? currentFilePath.substring(0, currentFilePath.lastIndexOf('/'))
        : null;
    openFilePicker('load', startDir || null, null, (path) => {
        loadGraphFromPath(path);
    });
}

let filePickerState = { mode: null, currentDir: null, onConfirm: null };

async function openFilePicker(mode, startDir, defaultName, onConfirm) {
    const domain = DOMAIN_FILTER || 'unknown';
    filePickerState = { mode, currentDir: null, onConfirm };

    const overlay = document.getElementById('filePickerOverlay');
    const title = document.getElementById('filePickerTitle');
    const inputRow = document.getElementById('filePickerInputRow');
    const input = document.getElementById('filePickerInput');
    const confirmBtn = document.getElementById('filePickerConfirm');

    const isSave = mode === 'save';
    title.textContent = isSave ? 'Save Graph As' : 'Open Graph';
    inputRow.style.display = isSave ? 'flex' : 'none';
    confirmBtn.style.display = isSave ? 'inline-block' : 'none';
    confirmBtn.textContent = 'Save';
    confirmBtn.className = isSave ? 'fp-primary' : '';

    if (isSave) {
        input.value = defaultName || 'untitled';
    }

    overlay.classList.add('visible');

    const dir = startDir || (domain ? `api_domain:${domain}` : 'examples');
    await navigateFilePicker(dir);

    if (isSave) {
        setTimeout(() => { input.focus(); input.select(); }, 50);
    }
}

async function navigateFilePicker(dir) {
    const list = document.getElementById('filePickerList');
    list.innerHTML = '<div class="file-picker-empty">Loading...</div>';

    let url;
    if (dir.startsWith('api_domain:')) {
        url = `/api/list_graphs?domain=${encodeURIComponent(dir.substring(11))}`;
    } else {
        url = `/api/list_graphs?dir=${encodeURIComponent(dir)}`;
    }

    try {
        const resp = await fetch(url);
        const data = await resp.json();
        filePickerState.currentDir = data.current_dir;
        renderFilePickerContents(data);
    } catch (e) {
        list.innerHTML = `<div class="file-picker-empty">Error: ${e.message}</div>`;
    }
}

function renderFilePickerContents(data) {
    const list = document.getElementById('filePickerList');
    const input = document.getElementById('filePickerInput');
    const confirmBtn = document.getElementById('filePickerConfirm');
    const overlay = document.getElementById('filePickerOverlay');
    const title = document.getElementById('filePickerTitle');
    const isSave = filePickerState.mode === 'save';

    const shortDir = data.current_dir || 'examples';
    title.textContent = (isSave ? 'Save Graph As' : 'Open Graph') + ` \u2014 ${shortDir}`;

    list.innerHTML = '';

    if (data.parent != null) {
        const li = document.createElement('li');
        li.innerHTML = '<span class="fp-icon">\u{1F4C1}</span><span class="fp-name">..</span>';
        li.addEventListener('click', () => navigateFilePicker(data.parent));
        list.appendChild(li);
    }

    for (const dir of data.dirs) {
        const li = document.createElement('li');
        li.innerHTML = `<span class="fp-icon">\u{1F4C1}</span><span class="fp-name">${dir.name}/</span>`;
        li.addEventListener('click', () => navigateFilePicker(dir.path));
        list.appendChild(li);
    }

    for (const file of data.files) {
        const li = document.createElement('li');
        li.innerHTML = `<span class="fp-icon">\u{1F4C4}</span><span class="fp-name">${file.name}</span><span class="fp-path">.kleis</span>`;
        li.addEventListener('click', () => {
            if (isSave) {
                input.value = file.name;
                list.querySelectorAll('li').forEach(el => el.classList.remove('fp-active'));
                li.classList.add('fp-active');
            } else {
                overlay.classList.remove('visible');
                filePickerState.onConfirm(file.path);
            }
        });
        if (!isSave) {
            li.addEventListener('dblclick', () => {
                overlay.classList.remove('visible');
                filePickerState.onConfirm(file.path);
            });
        }
        list.appendChild(li);
    }

    if (data.dirs.length === 0 && data.files.length === 0) {
        list.innerHTML += '<div class="file-picker-empty">Empty directory</div>';
    }

    const doConfirm = () => {
        const name = input.value.trim();
        if (!name) return;
        overlay.classList.remove('visible');
        const path = `${filePickerState.currentDir}/${name}.kleis`;
        filePickerState.onConfirm(path);
    };

    confirmBtn.onclick = doConfirm;
    input.onkeydown = (e) => {
        if (e.key === 'Enter') doConfirm();
        if (e.key === 'Escape') overlay.classList.remove('visible');
    };
}

document.getElementById('filePickerCancel').addEventListener('click', () => {
    document.getElementById('filePickerOverlay').classList.remove('visible');
});
document.getElementById('filePickerOverlay').addEventListener('click', (e) => {
    if (e.target === e.currentTarget) {
        e.currentTarget.classList.remove('visible');
    }
});

async function loadGraphFromPath(path) {
    statusBar.textContent = `Loading ${path}...`;
    try {
        const resp = await fetch(`/api/load_graph?path=${encodeURIComponent(path)}`);
        const data = await resp.json();
        if (data.error) {
            statusBar.textContent = `Load failed: ${data.error}`;
            setTimeout(updateStatus, 3000);
            return;
        }
        loadGraphState(data);
        currentFilePath = path;
        statusBar.textContent = `Loaded: ${path}`;
        setTimeout(updateStatus, 3000);
    } catch (e) {
        statusBar.textContent = `Load error: ${e.message}`;
        setTimeout(updateStatus, 3000);
    }
}

function loadGraphState(data) {
    graphState.components = [];
    graphState.nets = [];
    nextComponentId = 0;
    nextNetId = 0;

    if (data.components) {
        for (const c of data.components) {
            const comp = {
                id: c.id || `c${nextComponentId}`,
                type: c.type,
                x: c.x || 0,
                y: c.y || 0,
                rotation: c.rotation || 0,
                params: c.params || {},
            };
            graphState.components.push(comp);
            const idNum = Number.parseInt(comp.id.replace(/\D/g, ''), 10);
            if (!Number.isNaN(idNum) && idNum >= nextComponentId) nextComponentId = idNum + 1;
        }
    }

    if (data.nets) {
        for (const n of data.nets) {
            const net = {
                id: n.id || `n${nextNetId}`,
                label: n.label || n.id || `n${nextNetId}`,
                connections: (n.connections || []).map(c => ({
                    componentId: c.componentId,
                    portName: c.portName,
                })),
                waypoints: n.waypoints || [],
            };
            if (n.causal) net.causal = n.causal;
            graphState.nets.push(net);
            const idNum = Number.parseInt(net.id.replace(/\D/g, ''), 10);
            if (!Number.isNaN(idNum) && idNum >= nextNetId) nextNetId = idNum + 1;
        }
    }

    selectedComponentId = null;
    selectedNetId = null;
    connectStartPort = null;

    autoRouteAllNets();
    fitToContent();
    renderAll();
    updateOutput();
}

// ---------------------------------------------------------------------------
// Initialize
// ---------------------------------------------------------------------------

(async function initApp() {
    statusBar.textContent = 'Loading component definitions...';
    await loadComponentDefs();

    const btnSimulate = document.getElementById('btnSimulate');
    if (btnSimulate) {
        if (getSimMode()) {
            btnSimulate.addEventListener('click', openSimPanel);
        } else {
            btnSimulate.style.display = 'none';
        }
    }

    if (DOMAIN_FILTER) {
        const label = DOMAIN_FILTER.replace(/_/g, ' ').replace(/\b\w/g, c => c.toUpperCase());
        const h1 = document.querySelector('header h1');
        if (h1) h1.textContent = `Kleis Graph Editor \u2014 ${label}`;
        document.title = `Kleis Graph Editor \u2014 ${label}`;
    }

    const types = Object.keys(COMPONENT_DEFS);
    if (types.length > 0) selectedPaletteType = types[0];

    buildPalette();
    applyViewBox();
    renderAll();
    updateOutput();
    updateStatus();

    window.addEventListener('resize', () => applyViewBox());
})();
