// Renders the marketing videos to MP4 (1080x1920, 30fps, silent).
// Usage: node marketing/render/render.js [name ...]   (needs Playwright + ffmpeg)
const { chromium } = require('playwright');
const { spawn } = require('child_process');
const path = require('path');

const FPS = 30;
const OUT = path.join(__dirname, '..', 'videos');
const JOBS = [
  ['01-pov-demo', 'demo', 'soon'],
  ['02-would-you-use-this', 'question'],
  ['03-verse-anxiety', 'verse', 'anxiety'],
  ['04-verse-rest', 'verse', 'rest'],
  ['05-verse-strength', 'verse', 'strength'],
  ['06-verse-focus', 'verse', 'focus'],
  ['07-verse-peace', 'verse', 'peace'],
  ['08-pick-the-verse', 'pick'],
  ['09-streak', 'streak'],
  ['10-pov-demo-LAUNCH', 'demo', 'live'],
];

function encoder(file) {
  const ff = spawn('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'image2pipe', '-framerate', String(FPS), '-c:v', 'png', '-i', '-',
    '-c:v', 'libx264', '-pix_fmt', 'yuv420p', '-preset', 'medium', '-crf', '18', '-movflags', '+faststart', file],
    { stdio: ['pipe', 'inherit', 'inherit'] });
  const done = new Promise((res, rej) => ff.on('close', (c) => (c === 0 ? res() : rej(new Error('ffmpeg ' + c)))));
  return { ff, done };
}

(async () => {
  const only = process.argv.slice(2);
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 1080, height: 1920 }, deviceScaleFactor: 1 });
  await page.goto('file://' + path.join(__dirname, 'video.html'));
  await page.evaluate(() => document.fonts.ready);
  for (const [file, name, arg] of JOBS) {
    if (only.length && !only.includes(file)) continue;
    const duration = await page.evaluate(([n, a]) => window.setup(n, a), [name, arg]);
    await page.evaluate(() => document.fonts.ready);
    const out = path.join(OUT, file + '.mp4');
    const { ff, done } = encoder(out);
    const frames = Math.round(duration * FPS);
    for (let i = 0; i < frames; i++) {
      await page.evaluate((t) => window.frame(t), i / FPS);
      const png = await page.screenshot({ type: 'png' });
      if (!ff.stdin.write(png)) await new Promise((r) => ff.stdin.once('drain', r));
    }
    ff.stdin.end();
    await done;
    console.log(`${file}.mp4  ${duration.toFixed(1)}s`);
  }
  await browser.close();
})();
