// Renders the app icon: node scripts/icon.js  (needs Playwright)
const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 1024, height: 1024 } });
  await page.goto('file://' + path.join(__dirname, 'screenshots.html'));
  await page.evaluate(() => {
    const w = document.querySelector('[data-window="7"]').cloneNode(true);
    w.style.cssText = 'height:880px';
    document.body.style.cssText = 'display:grid;place-items:center;background:#0f4a4c';
    document.body.replaceChildren(w);
  });
  await page.screenshot({ path: path.join(__dirname, '..', 'App/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png') });
  await browser.close();
})();
