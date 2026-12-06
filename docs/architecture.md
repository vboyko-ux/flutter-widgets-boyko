# Архітектура застосунку «ВелоМайстерня»

Діаграми написані на Mermaid: GitHub малює їх прямо на цій сторінці, тому посилання на файл у репозиторії і є публічним посиланням на діаграми.

## 1. Шари застосунку

```mermaid
flowchart TB
  subgraph UI["UI (lib/screens, lib/widgets)"]
    HS[HomeScreen<br/>NavigationBar / NavigationRail]
    PS[ProductsScreen]
    PRS[ProfileScreen]
    SS[ShowcaseScreen]
    W[[CustomButton · ProfileWidget<br/>AnimatedCounter · ProductCard<br/>Shimmer · ProductArt · Bouncy]]
  end
  subgraph STATE["Стан (lib/utils)"]
    SC[AppScope<br/>InheritedNotifier]
    AS[AppState<br/>ChangeNotifier]
    TM[ValueNotifier&lt;ThemeMode&gt;]
  end
  subgraph DATA["Дані (lib/models, lib/utils/mock_api.dart)"]
    API[ShopApi — контракт]
    MOCK[MockShopApi<br/>JSON + затримка]
    M[(Product · User)]
  end
  HS & PS & PRS & SS --> W
  HS & PS & PRS & SS -- "AppScope.of(context)" --> SC --> AS
  AS --> TM
  AS -- "fetchProducts() / fetchCurrentUser()" --> API
  MOCK -. реалізує .-> API
  MOCK --> M
```

**Принципи**
- *Single source of truth*: усі дані екранів живуть лише в `AppState`. Віджети отримують їх через `AppScope` і нічого не зберігають у себе, крім локального UI-стану (анімації, перемикачі вітрини).
- *Immutable state updates*: `AppState` не змінює колекції на місці. Він створює нові (`List.unmodifiable`, `Map.unmodifiable`). Тест `toggleFavorite: immutable` перевіряє, що стара колекція лишилася тією самою.
- *Separation of concerns*: віджети не знають про API, `AppState` не знає про віджети, моделі не знають ні про що.
- *Error handling та validation*: методи `addToCart` і `updateProfile` повертають текст помилки, а не кидають виняток. Помилку завантаження каталогу записано в `error`, а екран показує її з кнопкою «Повторити».
- *Продуктивність*: `MaterialApp` слухає лише `ValueNotifier<ThemeMode>`, а не весь стан. Сітка будується через `GridView.builder`, ілюстрації обгорнуті в `RepaintBoundary`, у `CustomPainter` налаштовано `shouldRepaint`.

## 2. State flow — додавання в кошик

```mermaid
sequenceDiagram
  actor U as Користувач
  participant C as ProductCard
  participant S as ProductsScreen
  participant A as AppState
  participant UI as Залежні віджети
  U->>C: натискає «У кошик» (Bouncy стискає кнопку)
  C->>S: onAddToCart()
  S->>A: addToCart(product)
  alt немає на складі / досягнуто залишку / кошик повний
    A-->>S: "текст помилки"
    S->>U: червоний SnackBar
  else успіх
    A->>A: _cart = Map.unmodifiable({...старий, id: q+1})
    A-->>UI: notifyListeners()
    UI->>U: Badge на іконці кошика, «У кошику: N», лічильник на головній
    A-->>S: null
    S->>U: SnackBar «Додано: …»
  end
```

## 3. State flow — обране (кнопка або swipe)

```mermaid
stateDiagram-v2
  [*] --> НеВОбраному
  НеВОбраному --> ВОбраному: toggleFavorite (серце або swipe ≥ 30 %)
  ВОбраному --> НеВОбраному: toggleFavorite (серце, swipe або ✕ у профілі)
  note right of ВОбраному
    ProductCard.didUpdateWidget бачить
    зміну isFavorite → анімація «серце»
  end note
```

## 4. State flow — завантаження каталогу

```mermaid
flowchart LR
  A([main / RefreshIndicator / «Повторити»]) --> B[loadProducts]
  B --> C{isLoading = true<br/>notifyListeners}
  C --> D[ProductsScreen: 6 × ProductCard.loading<br/>Shimmer]
  B --> E[api.fetchCurrentUser]
  E --> F[api.fetchProducts]
  F -- успіх --> G[products = List.unmodifiable]
  F -- виняток --> H[error = 'Не вдалося…']
  G & H --> I[isLoading = false<br/>notifyListeners]
  I --> J{error?}
  J -- так --> K[Екран помилки + CustomButton «Повторити»]
  J -- ні --> L[Сітка ProductCard + AnimatedSwitcher]
```

## 5. Дерево віджетів (widget tree)

```mermaid
flowchart TB
  APP[MobileWidgetsApp] --> SCOPE[AppScope]
  SCOPE --> VLB["ValueListenableBuilder&lt;ThemeMode&gt;"] --> MA[MaterialApp] --> HOME[HomeScreen]
  HOME --> AB[AppBar: тема, Badge кошика → _CartSheet]
  HOME --> IS[IndexedStack — стан вкладок зберігається]
  HOME --> NAV[NavigationBar &lt;900 dp / NavigationRail ≥900 dp]
  IS --> D[_Dashboard] --> PWc["ProfileWidget(isCompact)"] & AC[AnimatedCounter] & CB1[CustomButton]
  IS --> PS[ProductsScreen] --> CH[ChoiceChip / FilterChip] & GRID[GridView.builder]
  GRID --> PC[ProductCard] --> DIS[Dismissible → swipe] --> CARD[Card]
  CARD --> HERO[Hero → ProductArt (CustomPaint)] & FAV[Bouncy → IconButton ♥ ScaleTransition] & CB2[CustomButton «У кошик»]
  HERO -. tap .-> ZOOM[_ZoomView: InteractiveViewer]
  GRID -. loading .-> SK[ProductCard.loading → Shimmer → ShimmerBox]
  IS --> PRS[ProfileScreen] --> PWe["ProfileWidget(expanded)"] --> CB3[CustomButton «Редагувати»] -.-> DLG[_EditProfileDialog: Form + валідація]
  IS --> SS[ShowcaseScreen] --> ALL[усі віджети + перемикачі + приклади коду + палітра]
  AC --> RING[CustomPaint RingPainter] & LIN[LinearProgressIndicator] & BTN[3 × Bouncy IconButton]
```

## 6. API contract (mock)

Реальний бекенд має реалізувати інтерфейс `ShopApi` (`lib/utils/mock_api.dart`). Зараз його реалізує `MockShopApi`: він повертає ті самі JSON із затримкою 1,6 с, а для демонстрації можна задати `?latency=5000`.

| Метод | Відповідь | Помилки |
|---|---|---|
| `GET /api/products` | `200` + масив `Product` | `503` → `error` у стані, екран «Повторити» |
| `GET /api/me` | `200` + `User` | — |
| `PUT /api/me` (імітація в діалозі профілю) | `200` + оновлений `User` | валідація на клієнті: ім'я ≥ 2 символи, email за шаблоном |

**Product**
```json
{
  "id": "p-01",
  "title": "Міський велосипед «Дніпро 28»",
  "description": "Алюмінієва рама, 7 передач, багажник.",
  "price": 14990,
  "category": "bikes | parts | gear",
  "kind": "bike | tire | helmet | light | lock | bottle | gloves | chain | tools | backpack",
  "stock": 3,
  "rating": 4.7,
  "color": "#1E88E5"
}
```
Правила: `price ≥ 0` (інакше `FormatException`); невідомі `category` чи `kind` дають `ArgumentError` від `byName`; `stock = 0` означає «немає в наявності», і кнопку вимкнено.

**User**
```json
{ "id": "u-001", "name": "Вадим Бойко", "email": "v.boyko@istu.edu.ua", "role": "Постійний клієнт" }
```
