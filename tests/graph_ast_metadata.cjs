// Run with a local Kleis server: KLEIS_TEST_URL=http://127.0.0.1:3000 node tests/graph_ast_metadata.cjs
const assert = require('node:assert/strict');
const { chromium } = require('playwright');

async function test(browser) {
    const page = await browser.newPage({ viewport: { width: 1450, height: 950 } });
    page.setDefaultTimeout(8000);
    const base = process.env.KLEIS_TEST_URL || 'http://127.0.0.1:3000';
    const errors = [];
    page.on('pageerror', e => errors.push(e.message));
    const option = page.getByLabel('Include component IDs');
    const output = page.locator('#outputContent');
    const tab = name => page.click('[data-tab=' + name + ']');
    const ast = async () => JSON.parse(await output.textContent());
    const ids = async () => (await ast()).Operation.metadata['kleis.graph'].component_ids;

    // Keep the real graph loader and templates. Limit the picker to one file.
    let path, injected;
    await page.route('**/api/list_graphs?*', route => route.fulfill({ json: {
        current_dir: 'examples', dirs: [], files: [{ name: 'fixture', path }]
    }}));
    await page.route('**/api/load_graph?*', route => injected
        ? route.fulfill({ json: injected }) : route.continue());
    async function load() {
        await page.click('#btnLoad');
        const response = page.waitForResponse(r => r.url().includes('/api/load_graph?'));
        await page.locator('#filePickerList .fp-name', { hasText: 'fixture' }).click();
        const data = await (await response).json();
        assert.ok(data.components, JSON.stringify(data.error));
        await page.locator('#statusBar', { hasText: 'Loaded:' }).waitFor();
        return data;
    }

    let linear;
    for (const [domain, dir, name] of [
        ['electronics', 'electronics', 'rectifier'],
        ['electronics', 'electronics', 'multivibrator'],
        ['bond', 'bond-graph', 'rc_circuit'],
        ['petri', 'petri-nets', 'absent_minded_driver'],
        ['petri', 'petri-nets', 'linear'],
    ]) {
        path = 'examples/' + dir + '/graph-editor/' + name + '.kleis';
        await page.goto(base + '/static/graph_editor.html?domain=' + domain);
        const data = await load();
        if (name === 'linear') linear = data;
        assert.ok(await option.isHidden());
        const matrix = await output.innerHTML();
        await tab('typst');
        const typst = await output.textContent();
        await tab('ast');
        assert.ok(await option.isVisible());
        assert.ok(!await option.isChecked());
        const legacy = await output.textContent();
        const { Operation } = JSON.parse(legacy);
        assert.deepEqual(Object.keys(Operation).sort(), ['args', 'name']);
        assert.equal(Operation.name, 'graph');
        assert.equal(Operation.args.length, 4);
        assert.equal(Operation.args[0].Operation.name, 'SparseMatrix');
        assert.deepEqual(Operation.args[1].List.map(c => c.Operation.name), data.components.map(c => c.type));
        await option.check();
        const component_ids = data.components.map(c => c.id);
        assert.deepEqual(await ast(), { Operation: { ...Operation, metadata: { 'kleis.graph': { component_ids } } } });
        await tab('matrix');
        assert.ok(await option.isHidden());
        assert.equal(await output.innerHTML(), matrix);
        await tab('typst');
        assert.ok(await option.isHidden());
        assert.equal(await output.textContent(), typst);
        await tab('ast');
        assert.deepEqual(await ids(), component_ids);
        await option.uncheck();
        assert.equal(await output.textContent(), legacy);
        console.log(name, component_ids.length, 'IDs passed');
    }

    // Exercise a live reload with non-numeric names and reversed component order.
    await option.check();
    injected = structuredClone(linear);
    const names = ['request', 'fetch_fault', 'emergency', 'critical_stop', '<b>Ω</b>'];
    const rename = new Map(linear.components.map((c, i) => [c.id, names[i]]));
    for (const c of injected.components) c.id = rename.get(c.id);
    for (const net of injected.nets) {
        for (const port of net.connections) port.componentId = rename.get(port.componentId);
    }
    injected.components.reverse();
    await load();
    assert.deepEqual(await ids(), names.slice().reverse());
    assert.equal(await output.locator('b').count(), 0);
    assert.deepEqual((await ast()).Operation.args[1].List.map(c => c.Operation.name),
        injected.components.map(c => c.type));

    injected.nets = [];
    for (const invalid of ['   ', 'request']) {
        injected.components[0].id = invalid;
        await load();
        assert.match(await output.textContent(), /nonempty, unique strings/);
        await option.uncheck();
        assert.equal((await ast()).Operation.args[1].List.length, 5);
        await option.check();
    }
    await page.click('#btnClear');
    assert.deepEqual(await ids(), []);
    await page.locator('#graphCanvas').click({ position: { x: 200, y: 150 } });
    assert.deepEqual(await ids(), ['c0']);
    assert.deepEqual(errors, []);
    console.log('Reload, ordering, text escaping, invalid IDs, clear and placement passed');
}

(async () => {
    const browser = await chromium.launch({ channel: process.env.CHROME_CHANNEL || undefined });
    try { await test(browser); } finally { await browser.close(); }
})().catch(error => { console.error(error); process.exitCode = 1; });
