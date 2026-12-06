// Діагностика семантики Flutter web на екрані «Товари» і «Профіль».
module.exports = async ({ page, wait }) => {
  const dump = async () => console.log((await page.evaluate(() => [...document.querySelectorAll('flt-semantics')].map(e => {
    const r = e.getBoundingClientRect(); return `${e.getAttribute('role') || '-'}|${(e.getAttribute('aria-label') || '').slice(0, 40)}|${Math.round(r.x)},${Math.round(r.y)},${Math.round(r.width)}x${Math.round(r.height)}`;
  }).filter(s => !s.startsWith('-||')))).join('\n'));
  await page.evaluate(() => { const p = document.querySelector('flt-semantics-placeholder'); if (p) p.click(); }); await wait(800);
  const tab = async n => { const b = await page.getByRole('tab', { name: n }).boundingBox(); await page.mouse.click(b.x + b.width / 2, b.y + b.height / 2); await wait(1500); };
  await tab('Товари'); console.log('=== Товари'); await dump();
  await tab('Профіль'); console.log('=== Профіль'); await dump();
};
