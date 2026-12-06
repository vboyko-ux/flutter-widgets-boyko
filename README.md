# ВелоМайстерня — власні віджети Flutter

**Практична робота 5 «Розробка віджетів у Flutter»** · дисципліна «Програмування для мобільних платформ»
Виконав: **Бойко Вадим**, група АЛК-43 · Викладач: О. А. Клименко

Застосунок-каталог веломайстерні. На ньому показано власні Stateless- і Stateful-віджети, анімації, простий state management на `ChangeNotifier`, тести й адаптивний інтерфейс.

| | |
|---|---|
| Live demo (Flutter web, GitHub Pages) | https://vboyko-ux.github.io/flutter-widgets-boyko/ |
| Демо-відео (2:20, запис реального запуску) | додано до завдання в Classroom: `Бойко_АЛК-43_ПР5_демо-відео.mp4` |
| Архітектура, state flow, widget tree, API contract | [docs/architecture.md](docs/architecture.md) |
| Дизайн-система (палітра, токени, компоненти) | [docs/design-system.md](docs/design-system.md) і екран «Вітрина» |
| Покриття тестами | [docs/coverage.md](docs/coverage.md): **89,8 %** рядків, 33 тести |

![Головна, каталог, профіль, вітрина](docs/screenshots/04_products.png)

## Запуск

Потрібні Flutter 3.16+ (перевірено на **Flutter 3.47.9 stable, Dart 3.13**) і Git.

```bash
git clone https://github.com/vboyko-ux/flutter-widgets-boyko.git
cd flutter-widgets-boyko
flutter pub get
flutter run -d chrome          # web-демо
flutter test --coverage        # 33 тести + coverage/lcov.info
flutter analyze                # No issues found
flutter build web --release --base-href /flutter-widgets-boyko/   # збірка для GitHub Pages
```

Пакетів поза Flutter SDK немає: стан передає `InheritedNotifier`, shimmer написано вручну.
`?latency=5000` в адресі web-версії вмикає «повільну мережу», і скелетон видно довше.

**Платформи.** Проєкт створено з підтримкою **web та iOS** (`flutter create --platforms web,ios`). На ноутбуці, де виконувалась робота, немає Android SDK і Mac, тому для демонстрації ТЗ дозволяє web-demo. **APK і запис iOS Simulator не зроблено**: збирати їх нема на чому. Код платформонезалежний; щоб зібрати APK, достатньо виконати `flutter create --platforms android .` і `flutter build apk`.

## Структура

```
lib/
├── main.dart                    # корінь: AppScope + MaterialApp (тема з ValueNotifier)
├── screens/
│   ├── home_screen.dart         # навігація: NavigationBar (<900 dp) / NavigationRail, кошик
│   ├── products_screen.dart     # фільтри, адаптивна сітка, скелетон, помилка + «Повторити»
│   ├── profile_screen.dart      # ProfileWidget, редагування з валідацією, обране
│   └── showcase_screen.dart     # вітрина компонентів з інтерактивними перемикачами
├── widgets/
│   ├── custom_button.dart       # Stateless, 4 стилі, loading, bounce
│   ├── product_card.dart        # Stateful: swipe, серце, Hero-zoom, shimmer-скелетон
│   ├── profile_widget.dart      # Stateless: compact / expanded, адаптивний
│   ├── animated_counter.dart    # Stateful: scale, колір, кільце CustomPaint, прогрес
│   ├── bouncy.dart              # пружний ефект натискання
│   ├── shimmer.dart             # shimmer без пакетів (ShaderMask + GradientTransform)
│   └── product_art.dart         # ілюстрація товару — CustomPainter
├── models/
│   ├── user.dart                # незмінна модель + валідація + JSON
│   └── product.dart             # незмінна модель + JSON-контракт
└── utils/
    ├── app_state.dart           # AppState extends ChangeNotifier
    ├── app_scope.dart           # InheritedNotifier для доступу до стану
    ├── mock_api.dart            # ShopApi (контракт) + MockShopApi
    ├── constants.dart           # дизайн-токени
    └── themes.dart              # світла/темна тема, ThemeExtension AppPalette
test/
├── widgets/custom_button_test.dart   # 6 тестів (3 обов'язкові з ТЗ + стилі, disabled, семантика)
├── widgets/widgets_test.dart         # ProfileWidget, AnimatedCounter, ProductCard (13)
├── state/app_state_test.dart         # моделі й AppState (12)
└── widget_test.dart                  # наскрізні сценарії користувача (2)
tool/scenario.js                       # автоматичний сценарій: скриншоти + кадри відео
```

## Реалізовані віджети

| Віджет | Що вміє | Вимога ТЗ |
|---|---|---|
| **CustomButton** | `primary / secondary / danger / outline`, іконка, `isLoading` (індикатор, натискання блокується), вимкнений стан, bounce, кольори з теми, озвучка для screen reader | 2.2 |
| **ProfileWidget** | аватар з ініціалами, ім'я, email, роль; `isCompact`; `LayoutBuilder`: вузько — вертикально, ≥600 dp — горизонтально; градієнт шапки з `ThemeExtension` | 2.1 |
| **AnimatedCounter** | `TickerProviderStateMixin`, два `AnimationController`: scale (`TweenSequence` + `elasticOut`) і колір (`ColorTween` до кольору успіху на максимумі); кільце `CustomPaint` і `LinearProgressIndicator` плавно доїжджають через `TweenAnimationBuilder`; bounce кнопок; `didUpdateWidget` оновлює тривалість і максимум; `dispose` | 3.1 |
| **ProductCard** | swipe вліво/вправо → обране (`Dismissible` із `confirmDismiss → false`, картка лишається); «вибух» серця при зміні `isFavorite` (`didUpdateWidget`); tap-анімація кнопок; tap по ілюстрації → Hero-перехід і `InteractiveViewer` (zoom ×4); `ProductCard.loading()` → shimmer | 3.2 |
| **Shimmer / ShimmerBox** | власний shimmer: один контролер `repeat()`, `ShaderMask` + `GradientTransform` | 3.2 |
| **ProductArt** | `CustomPainter`: градієнт, «колеса» і «дорога» з візерунком від id товару; `RepaintBoundary`, `shouldRepaint` | бонус Custom paint |
| **Bouncy** | пружне стискання будь-якої кнопки через `Listener` (жести не перехоплює) | 3.1 bounce |
| **AppState** | `ChangeNotifier`: товари, обране, кошик, користувач, завантаження/помилка, тема; immutable-оновлення; валідація кошика (склад, ліміт) і профілю | 4.1 |
| **ShowcaseScreen** | усі варіанти компонентів, перемикачі (стиль, loading, icon, enabled, compact, ширина, maxValue, тривалість, колір, shimmer), приклади коду, палітра й типографіка | 2.3 |

## Скриншоти (реальний запуск, Microsoft Edge, 412×860 і 1280×800)

| | | | |
|---|---|---|---|
| ![](docs/screenshots/01_home.png) Головна | ![](docs/screenshots/02_counter_goal.png) Лічильник на максимумі: колір успіху | ![](docs/screenshots/03_shimmer_loading.png) Скелетон + shimmer | ![](docs/screenshots/05_added_to_cart.png) Додано в кошик, Badge |
| ![](docs/screenshots/06_swipe_favorite.png) Swipe → обране | ![](docs/screenshots/07_stock_validation.png) Валідація: склад | ![](docs/screenshots/08_image_zoom.png) Zoom ілюстрації | ![](docs/screenshots/09_cart_sheet.png) Кошик |
| ![](docs/screenshots/10_filter_favorites.png) Фільтр «Обране» | ![](docs/screenshots/11_profile.png) Профіль (expanded) | ![](docs/screenshots/12_profile_validation.png) Валідація email | ![](docs/screenshots/14_profile_saved.png) Профіль збережено |
| ![](docs/screenshots/15_showcase_buttons.png) Вітрина: кнопки | ![](docs/screenshots/16_showcase_button_loading.png) danger + loading | ![](docs/screenshots/18_showcase_profile_compact.png) ProfileWidget compact | ![](docs/screenshots/19b_showcase_counter_controls.png) Параметри лічильника |
| ![](docs/screenshots/21_showcase_shimmer_palette.png) Shimmer і палітра | ![](docs/screenshots/22_dark_theme.png) Темна тема | ![](docs/screenshots/23_desktop_rail_grid.png) 1280 px: NavigationRail, 4 колонки | ![](docs/screenshots/13_profile_saving.png) CustomButton isLoading |

Лог запуску: [docs/flutter_run.log](docs/flutter_run.log). Результати перевірок: [docs/flutter_analyze.txt](docs/flutter_analyze.txt), [docs/flutter_test.txt](docs/flutter_test.txt).

## Тестування

`flutter test` — **33 тести пройдено**, `flutter analyze` — **No issues found**, покриття **89,8 %** (таблиця по файлах у [docs/coverage.md](docs/coverage.md)).

- **Widget rendering** для всіх власних віджетів: тексти, стилі кнопок, compact/expanded, скелетон.
- **Взаємодія**: натискання, swipe, zoom, анімація серця (перевіряється `scale > 1`), лічильник не виходить за межі.
- **Логіка стану**: immutable-оновлення (старий список не змінюється, нові колекції незмінні), ліміти кошика, валідація, помилка API.
- **Ключові сценарії користувача** (`test/widget_test.dart`): скелетон → каталог → кошик → обране (серце і swipe) → профіль → помилка валідації → збереження. Окремо: збій сервера → екран «Повторити».
  Тести на рівні widget-тестів, на всьому застосунку з реальним `AppState`. Пакет `integration_test` потребує пристрою або chromedriver, яких на ноутбуці немає.

## Продуктивність і бонуси

- **Advanced animations**: `TweenSequence` з `elasticOut`, Hero-перехід у zoom, shimmer, `AnimatedSwitcher` між станами каталогу, `AnimatedContainer` у вітрині.
- **Custom paint**: `ProductArtPainter` (ілюстрації товарів), `RingPainter` (кільце прогресу з градієнтом і «голівкою»).
- **Accessibility**: зони дотику 48 dp, `tooltip` на іконках, `liveRegion` у лічильника, семантика аватара й кнопок (див. проблему 2 нижче), темна тема.
- **Performance**: `MaterialApp` слухає лише тему; `GridView.builder`; `RepaintBoundary` на ілюстраціях; `shouldRepaint` порівнює дані; `const` скрізь, де можна; `IndexedStack` не перебудовує вкладки. У демо-відео (10 кадрів/с запису) анімації плавні; профіль Flutter DevTools під час захисту можна показати через `flutter run -d chrome --profile`.

## Проблеми та їх вирішення

| # | Проблема | Як виявлено | Рішення |
|---|---|---|---|
| 1 | Рядок «ціна + рейтинг» переповнювався у вузькій картці (`RenderFlex overflowed by 48 px`) | наскрізний тест на екрані 430 px | ціна в `Expanded` з `ellipsis` |
| 2 | Кнопка «У кошик» не мала власного вузла доступності: screen reader читав усю картку одним шматком | автоматизація браузера не знаходила кнопку за роллю | `Semantics(container: true)` у `CustomButton` |
| 3 | Якщо падав каталог, на головній безкінечно крутився індикатор, бо профіль вантажився в тому ж `Future.wait` | тест «помилка сервера» завис у `pumpAndSettle` | профіль і каталог вантажаться окремо: збій каталогу не ламає профіль |
| 4 | `pumpAndSettle` не завершується, поки на екрані безкінечна анімація (індикатор у `isLoading`, shimmer) | тест loading-стану | у таких тестах `pump(Duration)` замість `pumpAndSettle` |
| 5 | Клас `Durations` уже є у `package:flutter/material.dart` | конфлікт імен | токени тривалостей названо `AppDurations` |
| 6 | Шаблон `super(key: key)` з ТЗ застарів (lint `use_super_parameters`) | `flutter analyze` | `super.key` у всіх конструкторах |
| 7 | Немає Android SDK / Mac | середовище | web-demo (дозволено ТЗ), чесно зазначено вище |

## Історія комітів

Кожен коміт відповідає одному кроку роботи: проєкт → моделі → стан → Stateless-віджети → Stateful-віджети → екрани → виправлення → тести → документація → скриншоти. Повний список: `git log --oneline`.
