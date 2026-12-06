// Контактний аркуш усіх скриншотів (для швидкої перевірки): node tool/contact_sheet.js <тека> <out.png>
const fs = require('fs'), path = require('path');
const { chromium } = require('playwright-core');
const [dir, out] = process.argv.slice(2);
(async () => {
  const files = fs.readdirSync(dir).filter(f => f.endsWith('.png')).sort();
  const cells = files.map(f => `<figure><img src="data:image/png;base64,${fs.readFileSync(path.join(dir, f)).toString('base64')}"><figcaption>${f}</figcaption></figure>`).join('');
  const b = await chromium.launch({ channel: 'msedge' });
  const p = await b.newPage({ viewport: { width: 1200, height: 800 } });
  await p.setContent(`<style>body{margin:4px;font:11px Segoe UI;display:flex;flex-wrap:wrap;gap:4px}figure{margin:0;width:142px}img{width:142px;height:250px;object-fit:contain;background:#ddd}</style>${cells}`);
  await p.screenshot({ path: out, fullPage: true });
  await b.close();
})();
