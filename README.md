# 🍳 Recipe Book

A production-quality Flutter app that consumes the [DummyJSON Recipes API](https://dummyjson.com/docs/recipes) and presents a browsable list of recipes plus a rich detail view for each one.

Built with a clean, layered architecture, Dio networking, Riverpod state management, and three flavors of animation (implicit, explicit, and Lottie).

---

## ✨ Features

- **Recipe List screen** — responsive grid of recipe cards (1 / 2 / 3 columns by width). Each card shows the image, name, cuisine, difficulty, total time (prep + cook), rating, calories per serving and servings.
  - Loading state (Lottie spinner)
  - Error state with a **Retry** button
  - Empty state (Lottie)
  - **Pull-to-refresh**
  - **Infinite-scroll pagination** (`?limit=` / `?skip=`)
- **Recipe Detail screen** — large Hero image, full metadata, tags, the ingredients list and step-by-step numbered instructions.
- **Animations**
  - *Implicit*: `Hero` image transition between list ↔ detail, `AnimatedScale` press feedback on cards, `CachedNetworkImage` fade-in.
  - *Explicit*: a custom `AnimatedEntrance` widget driven by an `AnimationController` staggers the fade + slide-in of list cards and detail sections.
  - *Lottie*: hand-built Lottie JSON animations for the loading indicator and the empty/error states.
- **Centralized networking** — a single configured `Dio` instance (base URL, timeouts, logging interceptor) and one `ApiException` type for the whole app.

---

## 🏗 Architecture

The project follows a **clean, layered architecture** (data / domain / presentation):

```
presentation  ── Widgets, screens, Riverpod notifiers/providers (UI + UI state only)
      │  depends on
domain        ── RecipeRepository contract (pure abstraction, no Flutter/Dio)
      │  implemented by
data          ── Models (fromJson), Dio data source, repository implementation
```

Dependencies always point **inward**: the UI talks to a `RecipeRepository` interface (domain) and never knows that Dio or DummyJSON exist. Swapping the data source — e.g. a fake repository in a test — requires no UI changes.

| Layer | Responsibility | Key files |
|-------|----------------|-----------|
| **core** | Cross-cutting config | `core/network/dio_client.dart`, `core/network/api_exception.dart`, `core/constants/api_constants.dart`, `core/theme/app_theme.dart` |
| **data** | DTOs & I/O | `data/models/recipe.dart`, `data/datasources/recipe_remote_data_source.dart`, `data/repositories/recipe_repository_impl.dart` |
| **domain** | Contracts | `domain/repositories/recipe_repository.dart` |
| **presentation** | UI + state | `presentation/state/*`, `presentation/screens/*`, `presentation/widgets/*` |

**No business logic lives in widgets.** The list screen's loading, pagination and refresh logic all sit in `RecipeListNotifier`; widgets only read state and call methods.

### Why Riverpod?

I chose **Riverpod** (over Bloc or Provider) because:

- **Compile-safe dependency injection.** The whole graph — `Dio → DataSource → Repository → Notifier` — is wired with plain providers, no `BuildContext` needed and no service locator.
- **Built-in async states.** `FutureProvider.family` gives the detail screen `loading / error / data` for free, keyed and cached per recipe id.
- **Right amount of ceremony.** A `StateNotifier` with an immutable state object models the list screen's loading/success/error + pagination flags cleanly, without the boilerplate Bloc would add for an app this size.
- **Testability.** Providers can be overridden in a `ProviderScope`, so the repository can be faked without touching the UI.

State shapes:
- `recipeListProvider` → `StateNotifierProvider<RecipeListNotifier, RecipeListState>` (list, pagination, refresh).
- `recipeDetailProvider` → `FutureProvider.family<Recipe, int>` (per-id detail).

---

## 📦 Packages

| Package | Version | Purpose |
|---------|---------|---------|
| [`dio`](https://pub.dev/packages/dio) | ^5.7.0 | HTTP client (base URL, timeouts, logging interceptor, error mapping) |
| [`flutter_riverpod`](https://pub.dev/packages/flutter_riverpod) | ^2.6.1 | State management + dependency injection |
| [`lottie`](https://pub.dev/packages/lottie) | ^3.1.3 | Loading / empty / error animations |
| [`cached_network_image`](https://pub.dev/packages/cached_network_image) | ^3.4.1 | Image caching + smooth fade-in for Hero images |
| [`cupertino_icons`](https://pub.dev/packages/cupertino_icons) | ^1.0.8 | iOS-style icons |

All versions are pinned in [`pubspec.yaml`](pubspec.yaml) and locked in `pubspec.lock`.

---

## 📁 Project structure

```
lib/
├── main.dart                       # Entry point — wraps app in ProviderScope
├── app.dart                        # MaterialApp + theme + home
├── core/
│   ├── constants/
│   │   └── api_constants.dart       # Base URL, endpoints, timeouts, page size
│   ├── network/
│   │   ├── dio_client.dart          # Configured Dio + logging interceptor
│   │   └── api_exception.dart       # DioException → friendly ApiException
│   └── theme/
│       └── app_theme.dart           # Colors, typography, component themes
├── data/
│   ├── models/
│   │   ├── recipe.dart              # Recipe model + fromJson
│   │   └── recipe_page.dart         # Paginated response model
│   ├── datasources/
│   │   └── recipe_remote_data_source.dart   # Dio calls to DummyJSON
│   └── repositories/
│       └── recipe_repository_impl.dart      # RecipeRepository implementation
├── domain/
│   └── repositories/
│       └── recipe_repository.dart   # Repository contract (abstraction)
└── presentation/
    ├── state/
    │   ├── providers.dart           # DI graph + detail FutureProvider
    │   ├── recipe_list_state.dart   # Immutable list UI state
    │   └── recipe_list_notifier.dart# List logic: load / refresh / paginate
    ├── screens/
    │   ├── recipe_list_screen.dart
    │   └── recipe_detail_screen.dart
    └── widgets/
        ├── recipe_card.dart
        ├── recipe_image.dart        # Hero + cached image
        ├── recipe_metric.dart
        ├── rating_stars.dart
        ├── animated_entrance.dart   # Explicit AnimationController entrance
        ├── loading_view.dart        # Lottie
        ├── error_view.dart          # Lottie + retry
        └── empty_view.dart          # Lottie

assets/
└── lottie/
    ├── loading.json
    └── empty.json
```

---

## 🚀 Setup & run

**Prerequisites:** Flutter 3.38+ / Dart 3.10+.

```bash
# 1. Install dependencies
flutter pub get

# 2. Run on your platform of choice
flutter run -d chrome     # web
flutter run -d macos      # macOS desktop
flutter run               # any connected device / emulator
```

> The macOS build already includes the `com.apple.security.network.client` entitlement so Dio can reach the network from the sandbox.

**Build for release:**

```bash
flutter build web         # → build/web
flutter build macos       # → build/macos
flutter build apk         # → Android
```

**Analyze:**

```bash
flutter analyze           # → No issues found!
```

---

## 🔌 API

- List: `GET https://dummyjson.com/recipes?limit=20&skip=0`
- Detail: `GET https://dummyjson.com/recipes/{id}`

No API key required.

---

## 📸 Screenshots

> Run the app and drop images in a `screenshots/` folder, then reference them here:

| Recipe List | Recipe Detail |
|-------------|---------------|
| `![List](screenshots/list.png)` | `![Detail](screenshots/detail.png)` |

---

## 🧪 Notes

- Fully null-safe Dart, passes `flutter analyze` with zero issues.
- Loading / success / error / empty states are handled on both screens.
- The Lottie files are small hand-authored JSON animations, so the app has **no runtime network dependency for animations** — they work offline.
