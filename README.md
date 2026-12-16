# Islamic World

A premium, offline-first Islamic companion application built with **Flutter**
(Android + iOS).

| Part | Scope | Status |
|---|---|---|
| Part 0 | Foundation: architecture, design system, themes, navigation shell | Complete |
| Part 1 | Complete app shell: splash, Home dashboard, navigation, settings, theme switching | Complete |
| **Part 2A** | **Quran data foundation: riwayah models, page keys, local datasource, 3-page LRU repository** | **Complete** |
| **Part 2B** | **Mushaf SVG rendering foundation: native renderer, proportional pages, Hafs/Warsh isolation, dev render lab** | **Complete** |
| Later parts | Full Quran reader, prayer engine, Qibla, tasbih, audio, downloads, notifications | Not started |

> The feature screens are architectural entry points. No Quran, prayer, Qibla,
> tasbih, audio or notification logic is implemented, and none is faked.

## Requirements

- Flutter SDK (stable) with Dart `>=3.4.0`
- Android Studio / Android SDK for Android builds
- Xcode for iOS builds

## Getting started

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

### Refreshing platform folders

This project's platform folders were authored on a machine without a Flutter
SDK. Once the SDK is available, run this once from the project root to
complete/refresh them:

```bash
flutter create --org com.islamicworld --project-name islamic_world --platforms=android,ios .
```

This adds any missing platform files (Gradle wrapper jar, Xcode project) and
never touches `lib/`, `test/`, or the read-only `quran/` dataset.

## Project identity

| | |
|---|---|
| Application name | Islamic World |
| Dart package | `islamic_world` |
| Application id / bundle id | `com.islamicworld.app` |

## Architecture

```
lib/
├── app/                     # App shell
│   ├── app.dart             # MaterialApp: theme, l10n, routes
│   ├── app_router.dart      # Named routes + unknown-route fallback
│   ├── app_scope.dart       # InheritedNotifier exposing AppSettings
│   ├── app_shell.dart       # 5-tab shell (IndexedStack keeps tab state)
│   ├── app_shell_scope.dart # Lets descendants switch tabs
│   ├── app_tabs.dart        # Tab enum
│   ├── app_theme.dart       # Light / dark ThemeData
│   ├── splash_screen.dart   # Brand splash, transitions on readiness
│   └── unknown_route_screen.dart
├── core/
│   ├── constants/           # Design tokens (colors, palette, type, spacing...)
│   ├── extensions/          # BuildContext extensions (context.palette, ...)
│   ├── localization/        # AppLocalizations + delegate
│   ├── services/            # Service locator, AppBootstrap, AppSettings
│   ├── storage/             # AppStorage seam + in-memory / SharedPreferences
│   ├── utils/               # Responsive helpers, date formatters
│   └── widgets/             # Reusable components (see below)
├── features/
│   ├── home/                # Dashboard: domain, view model, widgets
│   ├── quran/               # Mushaf data layer + SVG renderer
│   │   ├── data/cache       # 3-page LRU cache (Hafs/Warsh keyed)
│   │   ├── data/datasources # QuranDataSource, LocalQuranDataSource, locator
│   │   ├── data/mappers     # surah / ayah-box / marker decoders
│   │   ├── data/models      # QuranPage, layout, marker, surah models
│   │   ├── data/repositories# QuranRepositoryImpl (validation + caches)
│   │   ├── domain           # QuranRiwayah, QuranPageKey, errors, repo contract
│   │   └── presentation
│   │       ├── rendering/   # QuranSvgRenderer, viewBox parser, render config
│   │       ├── widgets/     # QuranSvgPage (repository-backed, riwayah+page)
│   │       └── dev/         # QuranRenderLabScreen (debug-only surface)
│   ├── prayer/ qibla/ tasbih/               # Primary navigation areas
│   └── audio/ bookmarks/ downloads/ notifications/ settings/
└── main.dart
```

Feature-first: each feature owns its `presentation/` (and `domain/` when it has
models) and depends on `core`, never on other features.

## Reusable components

`AppTopBar`, `AppCard`, `AppIconButton`, `PrimaryButton`, `SecondaryButton`,
`SectionHeader`, `QuickActionCard`, `FeatureCard`, `SettingsSection`,
`SettingsTile`, `ThemeSelector`, `StatePanel`, `LoadingState`, `EmptyState`,
`ErrorState`, `OfflineState`, `BrandMark`, `FeatureBoundaryView`.

## App state

`AppSettings` (a `ChangeNotifier`) holds the two preferences that must survive a
restart — **theme mode** and **first-run completion** — and is persisted through
the `AppStorage` seam using `SharedPreferences`. `AppScope` exposes it to the
tree; `IslamicWorldApp` rebuilds `MaterialApp` when it changes. No external
state-management package is used.

The Home dashboard uses `HomeViewModel`, which maps its `HomeDashboardSource`
to one of six `HomeStatus` values: `loading`, `firstUse`, `ready`, `offline`,
`unavailable`, `error`.

## Design system

- **Brand**: dark green `#1A3A2E` (primary), gold `#D4A574` (secondary),
  accent gold `#E8B857`, white, light background `#F9FAFB`.
- **Tokens**: semantic colours are exposed as an `AppPalette` `ThemeExtension`
  (`context.palette`) — widgets never reference raw hex values. Gold stays an
  accent.
- **Themes**: `AppTheme.light`, `AppTheme.dark`, selectable System / Light /
  Dark from Settings and persisted locally.
- **Typography**: centralised `AppTypography` (display, headline, title, body,
  label, caption, navigation and dedicated Arabic styles).
- **Spacing / radius / elevation / sizes**: `AppSpacing`, `AppRadius`,
  `AppElevation`, `AppSizes` (48 dp minimum touch targets).

## Quran dataset (read-only)

The canonical Quran dataset lives at `./quran` and is **never modified, moved,
renamed, duplicated or uploaded**:

```
quran/
├── hafs-kfqc/
│   ├── svg/     604 SVG pages
│   └── json/    604 page files + markers.json + surah.json
└── warsh-kfqc/
    ├── svg/     604 SVG pages
    └── json/    604 page files + markers.json + surah.json
```

No asset is bundled from this directory yet. The Part 2B renderer reads it
through the local data source on development/testing machines; devices will
resolve it once packaging lands in a later part.

### Part 2B verification routes

The debug-only route `/dev/quran-render` opens `QuranRenderLabScreen` — a
minimal Hafs/Warsh × pages (1, 300, 604) verification surface. It is guarded by
`kDebugMode` and falls through to the unknown-route screen in release builds;
it is never linked from production navigation and the Quran tab screen itself
is untouched.

## Dependencies

| Package | Type | Why |
|---|---|---|
| `flutter` | SDK | Framework |
| `flutter_localizations` | SDK | Material/Widgets/Cupertino localisation delegates |
| `shared_preferences` | runtime | Local, on-device persistence for theme + first-run. Flutter/Dart provide no persistent store. First-party, offline, no network. |
| `flutter_svg` | runtime | Native Flutter SVG rendering for KFQC Mushaf pages (no WebView/HTML/JS/network). Flutter ships no SVG engine; this is the single rendering dep required by the Mushaf renderer. |
| `flutter_test` | SDK (dev) | Widget and unit tests |
| `flutter_lints` | dev | Canonical Flutter lint set |

No Firebase, no backend, no auth, no network packages, no state-management
packages, no UI libraries.
