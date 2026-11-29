// Renders App Store screenshots: node scripts/screenshots.js  (needs Playwright)
const { chromium } = require('playwright');
const path = require('path');
const sizes = { '6.9in': { w: 440, h: 956 }, '6.5in': { w: 428, h: 926 } }; // x3 = 1320x2868, 1284x2778
(async () => {
  const browser = await chromium.launch();
  for (const [name, s] of Object.entries(sizes)) {
    const page = await browser.newPage({ viewport: { width: s.w, height: s.h }, deviceScaleFactor: 3 });
    for (let i = 1; i <= 5; i++) {
      await page.goto('file://' + path.join(__dirname, 'screenshots.html') + `?shot=s${i}`);
      await page.screenshot({ path: path.join(__dirname, '..', 'store', 'screenshots', `${name}-${i}.png`) });
    }
    await page.close();
  }
  await browser.close();
})();
