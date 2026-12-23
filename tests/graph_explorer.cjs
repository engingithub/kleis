// Run against a local release server from the Kleis root.
// KLEIS_TEST_URL=http://127.0.0.1:3000 node tests/graph_explorer.cjs
const assert = require('node:assert/strict');
const { chromium } = require('playwright');

async function test(browser) {
    const page = await browser.newPage({ viewport: { width: 1350, height: 900 } });
    page.setDefaultTimeout(10000);
    const url = (process.env.KLEIS_TEST_URL || 'http://127.0.0.1:3000') + '/static/graph_editor.html?domain=';
    const errors = [];
    page.on('pageerror', error => errors.push(error.message));
    await page.goto(url + 'petri');
    await page.click('#btnLoad');
    await page.locator("#filePickerList .fp-name", {hasText: "petri-nets"}).click();
    await page.locator('#filePickerList .fp-name', { hasText: 'graph-editor' }).click();
    const loaded = page.waitForResponse(r => r.url().includes('/api/load_graph?'));
    await page.locator('#filePickerList .fp-name', { hasText: 'linear' }).click();
    assert.equal((await loaded).ok(), true);
    await page.click('#btnSimulate');
    const panel = page.locator('#simulatePanel');
    const explore = panel.getByRole('button', { name: 'Explore from start' });
    const picker = panel.getByLabel('Reachable state');
    const status = panel.locator('.explore-summary');
    await panel.getByText('Reset to initial state').waitFor();
    await panel.locator('#simStep').click();
    await panel.getByText('Step 1:', { exact: false }).waitFor();
    await explore.click();
    await status.filter({hasText: 'Complete search'}).waitFor();
    assert.match(await status.innerText(), /3 states · 2 edges · 1 terminal · 0 deadlocks · No cycles/);
    await panel.getByRole('button', {name: 'c1 → S1'}).click();
    await panel.getByRole('button', {name: 'c3 → S2'}).click();
    assert.equal(await picker.inputValue(), '2');
    assert.match(await panel.locator('.explore-detail').innerText(), /S0 → c1 → S1 → c3 → S2/);
    assert.equal(await panel.locator('.sim-history-item').count(), 1);
    await panel.locator('#simStep').click();
    await panel.getByText('Halted: completed').waitFor();
    await panel.locator('input[name=limit]').fill('2');
    await explore.click();
    await status.filter({hasText: 'Partial search'}).waitFor();
    assert.match(await status.innerText(), /state limit/);
    assert.match(await picker.innerText(), /not fully explored/);

    // Supply unusual states through the actual API, without editing any fixtures.
    await page.route('**/api/explore_graph', route => {
        const data = route.request().postDataJSON();
        data.state.fill(0);
        return route.continue({postData: JSON.stringify(data)});
    }, {times: 1});
    await explore.click();
    await status.filter({hasText: '1 deadlock'}).waitFor();
    assert.match(await picker.innerText(), /deadlock/);
    await page.route('**/api/explore_graph', route => route.fulfill({
        json: {limit:null,nodes:[{state:[1],expanded:true,via:null,halt_reason:null}],
            edges:[{from:0,action:1,to:0}]}
    }), { times: 1 });
    await explore.click();
    await status.filter({hasText:'Cycle found'}).waitFor();
    await page.route('**/api/explore_graph', route => route.fulfill({
        status:422,body:'invalid theory'
    }), { times: 1 });
    await explore.click();
    await status.filter({hasText:'invalid theory'}).waitFor();
    assert.equal(await picker.count(), 0);

    // Branching fixture. The trace to a sink is shorter than a path through
    // both decision points. Loading a different graph invalidates old results.
    await page.click('#btnLoad');
    const branch = page.waitForResponse(r => r.url().includes('/api/load_graph?'));
    await page.locator('#filePickerList .fp-name', {hasText: 'absent_minded_driver'}).click();
    await branch;
    await status.filter({hasText:'invalid theory'}).waitFor({state:'hidden'});
    await panel.locator('input[name=limit]').fill('256');
    await explore.click();
    await status.filter({hasText:'Complete search'}).waitFor();
    assert.match(await status.innerText(), /6 states · 5 edges · 3 terminals · 0 deadlocks/);
    await panel.getByRole('button', {name:'c1 → S1'}).click();
    assert.equal(await panel.locator('.explore-detail button').count(), 2);

    await panel.locator('#simClose').click();
    await page.goto(url + 'bond_graph');
    await page.click('#btnSimulate');
    await panel.waitFor();
    assert.equal(await explore.count(), 0);
    assert.deepEqual(errors, []);
    console.log('Graph explorer browser checks passed');
}

(async () => {
    const browser = await chromium.launch({channel: process.env.CHROME_CHANNEL || undefined});
    try { await test(browser); } finally { await browser.close(); }
})().catch(error => { console.error(error); process.exitCode = 1; });
