# Дизайн-система «ВелоМайстерня»

Живу версію дизайн-системи показує екран **«Вітрина»** у застосунку: на ньому всі компоненти з перемикачами параметрів, палітра та типографіка. Скриншоти: `screenshots/15…21`.

> Figma/Sketch: облікового запису Figma у студента немає, тому дизайн-систему задокументовано тут і на екрані «Вітрина». Токени нижче відповідають коду `lib/utils/constants.dart` і `lib/utils/themes.dart`, тож їх можна перенести в Figma Variables один до одного.

## Кольори

Основа — `ColorScheme.fromSeed(seedColor: #0B6E4F)` (Material 3). Додаткові кольори винесено в `ThemeExtension<AppPalette>`.

| Токен | Світла тема | Темна тема | Де використовується |
|---|---|---|---|
| seed / primary | `#0B6E4F` (seed) | похідний від seed | основні кнопки, ціни, лічильник |
| success | `#2E7D32` | `#81C784` | лічильник на максимумі |
| favorite | `#E53935` | `#FF6E6E` | серце, тло свайпу |
| shimmerBase | `#E3E7EC` | `#2A3036` | «кістки» скелетона |
| shimmerHighlight | `#F7F9FB` | `#3A424A` | відблиск shimmer |
| headerGradient | `#0B6E4F → #14A37F` | `#0A4D39 → #0F7A5E` | шапка ProfileWidget |

## Відступи, радіуси, тривалості

| Група | Токени |
|---|---|
| `Insets` | xs 4 · s 8 · m 12 · l 16 · xl 24 |
| `Radii` | s 8 (кнопки) · m 14 (картки) · l 22 (чипи, zoom) |
| `AppDurations` | fast 120 мс (натискання) · normal 300 мс · slow 600 мс (серце, відскок) · shimmer 1300 мс |
| `Breakpoints` | compact 360 · medium 600 (ProfileWidget горизонтально) · expanded 900 (NavigationRail) |

## Типографіка

Material 3 TextTheme: `titleLarge` (w700) — заголовки, `titleMedium` (w600) — назви товарів, `bodyMedium` — текст, `bodySmall` — підписи, `displaySmall` (w800) — число лічильника.

## Компоненти

| Компонент | Тип | Параметри | Стани / анімації |
|---|---|---|---|
| `CustomButton` | Stateless | `text`, `onPressed`, `style` (primary · secondary · danger · outline), `icon`, `isLoading`, `expanded` | вимкнена (`onPressed == null`), завантаження (індикатор замість іконки), bounce при натисканні |
| `ProfileWidget` | Stateless | `user`, `onEditPressed`, `isCompact` | compact / expanded; до 300 dp завжди compact; від 600 dp горизонтальний макет |
| `AnimatedCounter` | Stateful | `initialValue`, `maxValue`, `animationDuration`, `primaryColor`, `label`, `onChanged` | scale при зміні, перехід кольору на максимумі, кільце й смуга прогресу, bounce кнопок |
| `ProductCard` | Stateful | `product`, `isFavorite`, `inCart`, `onFavoriteToggle`, `onAddToCart`; `ProductCard.loading()` | swipe → обране, «вибух» серця, Hero + zoom ілюстрації, shimmer-скелетон, «немає в наявності» |
| `Shimmer` / `ShimmerBox` | Stateful / Stateless | `child` | градієнт рухається безперервно, `ShaderMask` |
| `ProductArt` | Stateless + CustomPainter | `product`, `iconSize` | візерунок «коліс» і «дороги» від id товару, `RepaintBoundary` |
| `Bouncy` | Stateful | `child`, `enabled`, `pressedScale` | стиснення 120 мс, відскок `elasticIn` 600 мс |

## Доступність

- Мінімальна зона дотику кнопок — 48 dp.
- `CustomButton` має власний семантичний вузол (`container: true`) з озвучкою «…, триває завантаження». У ранній версії кнопка «зливалася» з карткою, і screen reader її не бачив: це знайшла автоматизація браузера, деталі в розділі «Проблеми» README.
- У всіх IconButton є `tooltip`, в аватара є семантика «Аватар …», а значення лічильника — `liveRegion`, тож screen reader промовляє зміни.
- Темна тема працює на тих самих токенах; на кожному тлі контраст дає `ColorScheme`.
