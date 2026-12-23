// Run against a local Kleis server with node tests/graph_component_ids.cjs
const assert = require('node:assert/strict');
const { chromium } = require('playwright');

async function test(browser) {
    const page = await browser.newPage({ viewport: { width: 1499, height: 850 } });
    page.setDefaultTimeout(8000);
    const base = process.env.KLEIS_TEST_URL || 'http://127.0.0.1:3000';
    const errors = [];
    page.on('pageerror', e => errors.push(e.message));
    const show = page.getByLabel('Show component IDs');
    const include = page.getByLabel('Include component IDs');
    const labels = page.locator('#componentIdsLayer text');
    const titles = page.locator('.component-group > g > title');
    const output = page.locator('#outputContent');
    const frame = () => page.evaluate(() => new Promise(resolve =>
        requestAnimationFrame(() => requestAnimationFrame(() => resolve()))));
    let path, custom;
    await page.route('**/api/list_graphs?*', route => route.fulfill({ json: {
        current_dir: 'examples', dirs: [], files: [{ name: 'fixture', path }]
    }}));
    await page.route('**/api/load_graph?*', route => custom
        ? route.fulfill({ json: custom }) : route.continue());
    async function load() {
        await page.click('#btnLoad');
        const response = page.waitForResponse(r => r.url().includes('/api/load_graph?'));
        await page.locator('#filePickerList .fp-name', { hasText: 'fixture' }).click();
        const data = await (await response).json();
        await page.locator('#statusBar', { hasText: 'Loaded:' }).waitFor();
        await frame();
        return data;
    }

    // Check actual screen geometry, including multi-terminal paths without hit lines.
    async function checkLayout() {
        await frame();
        const violations = await page.evaluate(() => {
            const all = selector => [...document.querySelectorAll(selector)];
            const bounds = e => e.getBoundingClientRect();
            const canvas = bounds(document.querySelector('#graphCanvas'));
            const obstacles = all('.component-outline,.component-label,.net-label').map(bounds);
            const points = [];
            for (const wire of all('#wiresLayer path.wire')) {
                const matrix = wire.getScreenCTM();
                const length = wire.getTotalLength();
                for (let i = 0; i <= length; i += 1) {
                    points.push(wire.getPointAtLength(i).matrixTransform(matrix));
                }
            }
            return all('#componentIdsLayer text').filter(text => {
                const b = bounds(text);
                const style = getComputedStyle(text);
                const transform = text.getScreenCTM();
                const bad = transform.b !== 0 || transform.c !== 0 || style.pointerEvents !== 'none' ||
                    parseFloat(style.fontSize) * transform.a < 11.9 ||
                    b.left < canvas.left || b.right > canvas.right || b.top < canvas.top || b.bottom > canvas.bottom ||
                    obstacles.some(o => b.left < o.right && b.right > o.left && b.top < o.bottom && b.bottom > o.top) ||
                    points.some(p => p.x > b.left && p.x < b.right && p.y > b.top && p.y < b.bottom);
                obstacles.push(b);
                return bad;
            }).map(text => text.textContent);
        });
        assert.deepEqual(violations, []);
    }

    let linear;
    for (const [domain, file] of [
        ['electronics', 'electronics/graph-editor/rectifier'],
        ['bond', 'bond-graph/graph-editor/rc_circuit'],
        ['petri', 'petri-nets/graph-editor/linear'],
    ]) {
        path = 'examples/' + file + '.kleis';
        await page.goto(base + '/static/graph_editor.html?domain=' + domain);
        const data = await load();
        if (domain === 'petri') linear = data;
        const ids = data.components.map(c => c.id);
        assert.equal(await show.isChecked(), false);
        assert.equal(await labels.count(), 0);
        const wires = await page.locator('#wiresLayer').innerHTML();
        await page.click('[data-tab=typst]');
        const typst = await output.textContent();
        await page.click('[data-tab=ast]');
        const ast = await output.textContent();
        await show.check();
        await checkLayout();
        assert.deepEqual(await titles.allTextContents(), ids);
        assert.deepEqual(await labels.allTextContents(), ids);
        assert.equal(await output.textContent(), ast);
        assert.equal(await page.locator('#wiresLayer').innerHTML(), wires);
        await include.check();
        const tagged = await output.textContent();
        assert.deepEqual(JSON.parse(tagged).Operation.metadata['kleis.graph'].component_ids, ids);
        await show.uncheck();
        assert.equal(await labels.count(), 0);
        assert.equal(await titles.count(), 0);
        assert.equal(await output.textContent(), tagged);
        await show.check();
        await page.click('[data-tab=typst]');
        assert.equal(await output.textContent(), typst);
        await page.click('#btnZoomOut');
        await checkLayout();
        await page.click('#btnZoomIn');
        await page.click('#btnFit');
        await checkLayout();
        console.log(domain, 'passed');
    }

    await page.click('#btnSimulate');
    await page.getByText('Reset to initial state').waitFor();
    await page.getByText('Explore from start').click();
    const summary = page.locator('.explore-summary');
    await summary.filter({ hasText: 'Complete search' }).waitFor();
    const result = await summary.textContent();
    await page.click('#simStep');
    await page.getByText('Step 1:', { exact: false }).waitFor();
    const overlay = await page.locator('#simOverlayLayer').innerHTML();
    await show.uncheck();
    await show.check();
    await checkLayout();
    assert.equal(await summary.textContent(), result);
    assert.equal(await page.locator('#simOverlayLayer').innerHTML(), overlay);
    await page.locator('#simulatePanel').getByRole('button', {name: 'Close'}).click();

    // IDs are literal text. An ID too long for the viewport remains available on hover.
    const long = 'long_'.repeat(100);
    custom = { components: [{ ...linear.components[0], id: '<b>Ω</b>' },
        { ...linear.components[4], id: long }], nets: [] };
    await load();
    await checkLayout();
    assert.deepEqual(await titles.allTextContents(), ['<b>Ω</b>', long]);
    assert.deepEqual(await labels.allTextContents(), ['<b>Ω</b>']);
    assert.equal(await page.locator('#componentIdsLayer b').count(), 0);
    await page.click('#btnClear');
    await frame();
    assert.equal(await labels.count(), 0);
    await page.locator('#graphCanvas').click({ position: { x: 250, y: 200 } });
    await page.click('#btnRotate');
    await checkLayout();
    assert.deepEqual(await labels.allTextContents(), ['c0']);
    assert.match(await page.locator('.component-group > g').getAttribute('transform'), /rotate\(90\)/);
    const before = await labels.boundingBox();
    await page.click('#modeMove');
    const symbol = await page.locator('.component-group image').boundingBox();
    await page.mouse.move(symbol.x + symbol.width / 2, symbol.y + symbol.height / 2);
    await page.mouse.down();
    await page.mouse.move(symbol.x + 160, symbol.y + 90, {steps: 5});
    await page.mouse.up();
    await checkLayout();
    assert.ok((await labels.boundingBox()).x > before.x + 80);
    await page.click('#btnDelete');
    await frame();
    assert.equal(await labels.count(), 0);
    assert.deepEqual(errors, []);
    console.log('Simulation, fallback, escaping, placement, rotation, drag and deletion passed');
}

(async () => {
    const browser = await chromium.launch({ channel: process.env.CHROME_CHANNEL || undefined });
    try { await test(browser); } finally { await browser.close(); }
})().catch(error => { console.error(error); process.exitCode = 1; });
