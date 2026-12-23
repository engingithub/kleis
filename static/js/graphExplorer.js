// A read-only snapshot. Choices here follow edges of the explored graph,
// independent of the simulation panel's playback cursor and round robin.
export function mountExplorer(container, snapshot) {
    container.innerHTML = `
        <form class="explore-controls">
            <label>State limit <input name="limit" type="number" min="1" max="4096" value="256" required></label>
            <button type="submit">Explore from start</button>
        </form>
        <div class="explore-summary" role="status"></div>
        <div class="explore-detail"></div>`;
    const form = container.querySelector('form');
    const summary = container.querySelector('.explore-summary');
    const detail = container.querySelector('.explore-detail');
    const button = form.querySelector('button');
    let controller;
    let key;

    function clear() {
        controller?.abort();
        controller = null;
        key = null;
        button.disabled = false;
        detail.replaceChildren();
        summary.textContent = '';
        summary.classList.remove('warning');
    }

    form.addEventListener('submit', async event => {
        event.preventDefault();
        clear();
        const { graph, names } = snapshot();
        if (!graph.state.length || !graph.state.every(Number.isSafeInteger)) {
            summary.textContent = 'Start with a nonempty graph and integer state values.';
            return;
        }
        key = JSON.stringify({ graph, names });
        controller = new AbortController();
        const { signal } = controller;
        button.disabled = true;
        summary.textContent = 'Exploring reachable states…';
        try {
            const response = await fetch('/api/explore_graph', {
                method: 'POST', signal,
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ ...graph, max_states: form.elements.limit.valueAsNumber }),
            });
            if (!response.ok) throw new Error(await response.text());
            const report = await response.json();
            if (!signal.aborted) renderReport(report, names, summary, detail);
        } catch (err) {
            if (!signal.aborted) summary.textContent = 'Exploration failed. ' + err.message;
        } finally {
            if (!signal.aborted) button.disabled = false;
        }
    });
    return {
        clear,
        graphChanged() {
            if (key && key !== JSON.stringify(snapshot())) clear();
        },
    };
}

// Remove vertices with no incoming edges. A remaining cycle is a possible
// infinite path, even when some choices on that path lead to a terminal.
function hasCycle(outgoing) {
    const incoming = outgoing.map(() => 0);
    for (const list of outgoing) for (const edge of list) incoming[edge.to]++;
    const queue = [];
    incoming.forEach((count, i) => { if (!count) queue.push(i); });
    for (const id of queue) {
        for (const edge of outgoing[id]) if (--incoming[edge.to] === 0) queue.push(edge.to);
    }
    return queue.length < outgoing.length;
}

function renderReport({ nodes, edges, limit }, names, summary, detail) {
    const outgoing = nodes.map(() => []);
    for (const edge of edges) outgoing[edge.from].push(edge);
    const deadlocks = nodes.filter(n => n.halt_reason === 'deadlock');
    const terminals = nodes.filter(n => n.halt_reason);
    const count = (n, noun) => `${n} ${noun}${n === 1 ? '' : 's'}`;
    const status = limit ? `Partial search (${{states:'state', edges:'edge', time:'time'}[limit]} limit)` : 'Complete search';
    const cycles = hasCycle(outgoing) ? 'Cycle found' : limit ? 'No cycle found yet' : 'No cycles';
    summary.textContent = [
        status, count(nodes.length, 'state'), count(edges.length, 'edge'),
        count(terminals.length, 'terminal'), count(deadlocks.length, 'deadlock') + (limit ? ' found so far' : ''), cycles,
    ].join(' · ');
    summary.classList.toggle('warning', Boolean(limit || deadlocks.length));

    const picker = document.createElement('select');
    picker.setAttribute('aria-label', 'Reachable state');
    nodes.forEach((n, i) => {
        const label = n.halt_reason || (!n.expanded ? 'not fully explored' : count(outgoing[i].length, 'choice'));
        picker.add(new Option(`S${i} · ${label}`, i));
    });
    const trace = document.createElement('p');
    const values = document.createElement('p');
    const choices = document.createElement('div');
    detail.replaceChildren(picker, trace, values, choices);

    function inspect(id) {
        picker.value = String(id);
        const node = nodes[id];
        const steps = [];
        for (let i = id; nodes[i].via != null;) {
            const edge = edges[nodes[i].via];
            steps.push(`${names[edge.action]} → S${i}`);
            i = edge.from;
        }
        trace.textContent = ['Shortest path from S0', ...steps.reverse()].join(' → ');
        values.textContent = node.state.flatMap((v, c) => v ? [`${names[c]} = ${v}`] : []).join(', ') || 'All values zero';
        choices.replaceChildren();
        for (const edge of outgoing[id]) {
            const next = document.createElement('button');
            next.type = 'button';
            next.textContent = `${names[edge.action]} → S${edge.to}`;
            next.addEventListener('click', () => inspect(edge.to));
            choices.append(next);
        }
    }
    picker.addEventListener('change', () => inspect(Number(picker.value)));
    inspect(deadlocks.length ? nodes.indexOf(deadlocks[0]) : 0);
}
