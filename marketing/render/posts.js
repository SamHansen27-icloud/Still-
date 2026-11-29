// Renders Instagram carousel slides (1080x1350 PNG): node marketing/render/posts.js
const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1080, height: 1350 } });
  await p.goto('file://' + path.join(__dirname, 'posts.html'));
  await p.evaluate(() => document.fonts.ready);
  for (const [set, name] of [['how', 'carousel-1-how-it-works'], ['verses', 'carousel-2-five-verses']]) {
    const n = await p.evaluate((s) => window.count(s), set);
    for (let i = 0; i < n; i++) {
      await p.evaluate(([s, i, n]) => window.show(s, i, n), [set, i, n]);
      await p.evaluate(() => document.fonts.ready);
      await p.screenshot({ path: path.join(__dirname, '..', 'posts', `${name}-${String(i + 1).padStart(2, '0')}.png`) });
    }
  }
  await b.close();
})();
