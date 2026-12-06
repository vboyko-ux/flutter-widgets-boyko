// Сценарій демонстрації ПР5: скриншоти в docs/screenshots + кадри відео в docs/_frames.
// Запуск: node ../_marchuk_tools/flutter_run_shots.js . tool/scenario.js
const fs = require('fs'), path = require('path');
module.exports = async ({ page, shot: rawShot, wait, proj }) => {
  // ---- запис кадрів (CDP screencast → 10 кадрів/с з реальною часовою шкалою) ----
  const FR = path.join(proj, 'docs', '_frames', 'run-' + Date.now()); fs.mkdirSync(FR, { recursive: true });
  const cdp = await page.context().newCDPSession(page);
  let last = null, n = 0;
  cdp.on('Page.screencastFrame', async f => { last = f.data; await cdp.send('Page.screencastFrameAck', { sessionId: f.sessionId }).catch(() => {}); });
  await cdp.send('Page.startScreencast', { format: 'jpeg', quality: 80, maxWidth: 1280, maxHeight: 860 });
  const rec = setInterval(() => { if (last) fs.writeFileSync(path.join(FR, String(n++).padStart(5, '0') + '.jpg'), Buffer.from(last, 'base64')); }, 100);

  const SH = path.join(proj, 'docs', 'screenshots'); fs.mkdirSync(SH, { recursive: true });
  const shot = async name => { await wait(700); await page.screenshot({ path: path.join(SH, name + '.png') }); console.log('shot', name); };
  const sem = async () => { await page.evaluate(() => { const p = document.querySelector('flt-semantics-placeholder'); if (p) p.click(); }).catch(() => {}); await wait(600); };
  const click = async (name, { exact = false, nth = 0, pause = 1100 } = {}) => {
    const re = exact ? new RegExp('^' + name + '$') : new RegExp(name);
    const roles = ['button', 'tab', 'link', 'checkbox', 'radio', 'option', 'switch', 'slider', 'menuitem'].map(r => page.getByRole(r, { name: re }));
    for (const loc of [...roles, page.getByText(re), page.locator('flt-semantics').filter({ hasText: re })]) {
      if (await loc.count() > nth) {
        // Flutter web постійно оновлює семантичні вузли, тож playwright не вважає їх «stable»:
        // клікаємо мишею в центр знайденого вузла.
        const b = await loc.nth(nth).boundingBox();
        if (b && b.width > 0) { await page.mouse.click(b.x + b.width / 2, b.y + b.height / 2); await wait(pause); return; }
      }
    }
    throw new Error('не знайдено: ' + name);
  };
  const box = async re => { for (const loc of [page.getByRole('group', { name: re }), page.getByText(re), page.locator('flt-semantics').filter({ hasText: re })]) if (await loc.count()) return loc.first().boundingBox(); return null; };
  const swipe = async (re, dx) => {
    const b = await box(re); if (!b) throw new Error('немає картки ' + re);
    const x = b.x + b.width / 2, y = b.y + b.height / 2;
    await page.mouse.move(x, y); await page.mouse.down();
    for (let i = 1; i <= 15; i++) { await page.mouse.move(x + dx * i / 15, y); await wait(30); }
    await page.mouse.up(); await wait(1200);
  };
  // Прокрутка через семантичний scroll-контейнер (колесо миші у headless гортає по ~30 px).
  const scroll = async dy => { for (let i = 0; i < Math.abs(dy) / 100; i++) { await page.evaluate(d => { const s = [...document.querySelectorAll('flt-semantics')].filter(e => /scroll|auto/.test(getComputedStyle(e).overflowY) && e.scrollHeight > e.clientHeight && e.getBoundingClientRect().height > 300); const el = s[s.length - 1]; if (el) el.scrollTop += d; }, Math.sign(dy) * 100); await wait(120); } await wait(1000); };
  const type = async (label, text) => {
    const b = await page.getByRole('textbox', { name: new RegExp(label) }).first().boundingBox();
    await page.mouse.click(b.x + b.width / 2, b.y + b.height / 2); await wait(500);
    await page.keyboard.press('Control+A'); await page.keyboard.type(text, { delay: 45 }); await wait(500);
  };
  const safe = async (title, fn) => { try { await fn(); } catch (e) { console.error('КРОК', title, e.message); } };

  // 0. Скелетон: перезавантажуємо і одразу йдемо в «Товари», поки mock API «думає» 1.6 с
  await safe('shimmer', async () => {
    await page.goto(page.url().split('?')[0].split('#')[0] + '?latency=6000', { waitUntil: 'load' }); await page.waitForSelector('flutter-view, flt-glass-pane', { timeout: 60000 }); await wait(400); await sem();
    await click('Товари', { exact: true, pause: 150 }); await wait(600); await page.screenshot({ path: path.join(SH, '03_shimmer_loading.png') }); await wait(5500);
    await click('Головна', { exact: true });
  });
  // 1. Головна: компактний профіль, лічильник
  await shot('01_home');
  await safe('counter', async () => { for (let i = 0; i < 5; i++) await click('Збільшити', { pause: 450 }); await wait(900); await shot('02_counter_goal'); });
  // 2. Каталог
  await safe('catalog', async () => {
    await click('Товари', { exact: true }); await shot('04_products');
    await click('У кошик', { nth: 0 }); await shot('05_added_to_cart');
    { const b = await box(/Міський велосипед/); await page.mouse.click(b.x + b.width - 20, b.y + 24); await wait(1200); }
    await swipe(/Гірський велосипед/, -260); await shot('06_swipe_favorite');
    await click('У кошик', { nth: 1 }); await click('У кошик', { nth: 1 }); await shot('07_stock_validation');
  });
  await safe('zoom', async () => {
    const b = await box(/Міський велосипед/); await page.mouse.click(b.x + b.width / 2, b.y + 110); await wait(1200);
    await shot('08_image_zoom');
    await click('Закрити');
  });
  await safe('cart', async () => { await click('Кошик'); await shot('09_cart_sheet'); await page.keyboard.press('Escape'); await wait(800); });
  await safe('filter', async () => { await click('Обране \\(', { nth: 0 }); await shot('10_filter_favorites'); await click('Усі', { exact: true }); });
  // 3. Профіль і валідація
  await safe('profile', async () => {
    await click('Профіль', { exact: true }); await shot('11_profile');
    await click('Редагувати'); await type('Email', 'vadym.boyko@'); await click('Зберегти', { exact: true }); await shot('12_profile_validation');
    await type('Email', 'vadym.boyko@example.com'); await click('Зберегти', { exact: true, pause: 300 }); await page.screenshot({ path: path.join(SH, '13_profile_saving.png') }); await wait(1500); await shot('14_profile_saved');
  });
  // 4. Вітрина компонентів
  await safe('showcase', async () => {
    await click('Вітрина', { exact: true }); await shot('15_showcase_buttons');
    await click('danger', { exact: true }); await click('isLoading', { exact: true }); await shot('16_showcase_button_loading');
    await click('isLoading', { exact: true });
    await scroll(200); await shot('17_showcase_profile');
    await click('isCompact'); await shot('18_showcase_profile_compact'); await click('isCompact');
    await scroll(250); await shot('19_showcase_counter');
    await scroll(200); await shot('19b_showcase_counter_controls'); await scroll(450); await shot('20_showcase_product_card'); await click('shimmer'); await shot('20b_showcase_shimmer');
    await scroll(600); await shot('21_design_tokens');
  });
  // 5. Темна тема й адаптивний макет
  await safe('dark', async () => { await click('Темна тема'); await click('Товари', { exact: true }); await shot('22_dark_theme'); await click('Світла тема'); });
  await safe('desktop', async () => {
    await page.setViewportSize({ width: 1280, height: 800 }); await wait(1500); await sem(); await shot('23_desktop_rail_grid');
  });
  await wait(1500);
  clearInterval(rec); await cdp.send('Page.stopScreencast').catch(() => {});
  console.log('frames', n);
};
