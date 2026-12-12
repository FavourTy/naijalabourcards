# Architecture — Hakito

Feature-first clean architecture, modelled on pensionmobile. All app code lives
under `lib/src/`.

| Concern | Choice |
|---|---|
| State & dependency injection | Riverpod (`flutter_riverpod`, Notifier API) |
| Navigation | `go_router`, `StatefulShellRoute` for the three tabs, redirect guard for onboarding |
| Data | Cards bundled in `assets/cards/<lang>.json` (no network needed) |
| Storage | `shared_preferences` via `StorageService` |
| Environment | `config/dev.json`, `config/prod.json` via `--dart-define-from-file` |
| Sizing | `flutter_screenutil`, design frame 390×844 |
| Fonts | Literata (headlines) + Noto Sans (text), bundled in `assets/fonts` (Noto Serif fills Hausa letters Literata lacks) |

```
lib/
├── main.dart            # Plain `flutter run`: refuses to start, asks for an environment
├── main_dev.dart        # Dev entry point → EnvDev
├── main_prod.dart       # Prod entry point → EnvProd
├── bootstrap.dart       # Config check, orientation, storage init, ProviderScope
├── app.dart             # MaterialApp.router, light/dark theme from settings
└── src/
    ├── exports.dart
    ├── component/       # Shared Hk-prefixed widgets: button, seal, tab bar, stamp, notice…
    ├── config/          # env/, routing/, storage/, packages/app_theme.dart
    ├── core/            # result.dart: Result<T> = Success | Failure
    ├── feature/
    │   ├── splash/      # Animated Oniko seal, routes returning readers to the library
    │   ├── onboarding/  # Language → Before you start → Works offline
    │   ├── library/     # data/ (asset datasource, model, repository) · domain/ · presentation/
    │   ├── explain/     # Paste + checks, explaining progress, result checked against the text
    │   ├── model/       # Download / pause / remove the explainer model
    │   ├── settings/    # AppSettings saved on the phone: language, theme, Wi-Fi only
    │   └── main_nav/    # Floating tab bar shell
    └── util/            # colors/ (AppColors, HkColors theme extension, AppTypography),
                         # constants/ (AppStrings, AppDimensions, enums), extensions/
```

Per feature:

```
data/        datasource/ (interface + provider + impl) · model/ (JSON → entity) · repository/ (returns Result<T>)
domain/      entity/ · repository/ (interface) · usecase/
presentation/controller/ (Riverpod) · view/ (screens) · widget/
<feature>.dart   barrel exporting every file (regenerate with dart tool/update_exports.dart)
```

Data flow: **view → controller → use case → repository → datasource → assets/cards**.

## Theme
`HkColors` is a `ThemeExtension` holding the Adire palette for light and dark.
Read it with `context.hk`. Never hard-code a colour in a screen.

## Edge cases handled
- Missing or broken card file → error state, never a crash. A broken single card is skipped.
- Language not translated yet → English card with a notice, not a blank screen.
- Employer sued the worker / no single worker → `worker_side` keeps the label right.
- Unknown court division code → shown as written.
- Pasted text empty, too short, from another court, or a ruling → clear message.
- Reduce motion on → splash shows at once.
- Large text sizes → every screen scrolls; actions stay reachable.
- Deep link before onboarding → redirected to onboarding.
- Explainer: not published yet, not installed, downloading, paused, cancelled, failed (offline,
  stopped, no space, waiting for Wi-Fi), installed. Cancel during explaining discards the run.
- A card made on the phone is checked against the pasted text: an amount or quote that isn't in
  the text is flagged, and the card says "not checked".

## Animations
Splash: seal dyed dot by dot, centre pulses, words rise. Explaining: the seal's dots light up per
step. Library rows fade in, loading shows a skeleton, sources expand smoothly, pages slide in the
iOS way. All of it is skipped when the phone's "reduce motion" setting is on.
