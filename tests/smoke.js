// Beatbot smoke test: loads index.html in headless Chrome at phone sizes and checks core features.
// Exits non-zero on any failure so the live deploy is skipped.
const path = require('path');
const { chromium } = require('playwright-core');
const FILE = 'file://' + path.resolve(__dirname, '..', 'index.html');
const CHROME = process.env.CHROME_PATH || '/usr/bin/google-chrome';
(async () => {
  const browser = await chromium.launch({ executablePath: CHROME, args: ['--autoplay-policy=no-user-gesture-required'] });
  const failures = [];
  for (const [name, vp] of [['portrait', { width: 390, height: 844 }], ['landscape', { width: 844, height: 390 }]]) {
    const page = await browser.newPage({ viewport: vp, isMobile: true, hasTouch: true });
    const errs = [];
    page.on('pageerror', e => errs.push(e.message));
    page.on('console', m => { if (m.type() === 'error' && !/favicon|net::ERR/.test(m.text())) errs.push(m.text()); });
    const fail = msg => failures.push(`${name}: ${msg}`);
    await page.goto(FILE); await page.waitForTimeout(1500);
    // Instruments
    const labels = await page.evaluate(() => [...document.querySelectorAll('#ovInstRow .kd-kit')].map(e => e.textContent.trim()));
    for (const want of ['Piano', 'Bass', 'Strings', 'Horns', 'Drums']) if (!labels.includes(want)) fail(`instrument "${want}" missing (got ${labels.join(',')})`);
    // Pads
    const pads = await page.$$eval('.sq', els => els.filter(e => { const r = e.getBoundingClientRect(); return r.width > 0 && r.height > 0; }).length);
    if (pads < 6) fail(`only ${pads} drum pads visible`);
    // Tempo button
    if (!(await page.locator('#ovTempoBtn').isVisible().catch(() => false))) fail('tempo button not visible');
    // Grid notes on a tonal instrument
    try {
      await page.click('.ov-dot.add');
      await page.locator('#ovInstRow .kd-kit', { hasText: /^Piano$/ }).click(); await page.waitForTimeout(400);
      const row = page.locator('#gridDrawer .grid-steps.tonal').first();
      for (const i of [1, 3, 5]) { await row.locator(':scope > *').nth(i).click(); await page.waitForTimeout(150); }
      const on = await row.evaluate(r => [...r.children].map((c, i) => c.classList.contains('on') ? i : null).filter(x => x !== null).join(','));
      if (on !== '1,3,5') fail(`grid notes drew as [${on}], expected [1,3,5]`);
    } catch (e) { fail('grid test could not run: ' + e.message.split('\n')[0]); }
    // Safety rule: no visible Clear/Delete buttons near instruments
    const danger = await page.evaluate(() => [...document.querySelectorAll('#ovInstRow button, #gridDrawer button, .sq')].filter(e => e.offsetParent && /^(clear|delete)\b/i.test(e.textContent.trim())).map(e => e.textContent.trim()));
    if (danger.length) fail('visible Clear/Delete near instruments: ' + danger.join(','));
    if (errs.length) fail('page errors: ' + [...new Set(errs)].join(' | '));
    await page.close();
  }
  await browser.close();
  if (failures.length) { console.error('SMOKE TEST FAILED\n' + failures.join('\n')); process.exit(1); }
  console.log('Smoke test passed (portrait + landscape).');
})().catch(e => { console.error(e); process.exit(1); });
