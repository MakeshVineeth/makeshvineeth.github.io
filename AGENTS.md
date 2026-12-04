# AGENTS.md — Engineering & Architecture Guide

This document defines the architecture, quality gates, security rules, and verification commands for **MakeshTech Hub** (`makeshvineeth.github.io`), a production Flutter Web engineering portfolio.

## Architecture (Feature-First Clean Architecture)

All application source lives under `lib/src/`:

- `lib/main.dart`: Minimal entrypoint invoking `PortfolioApp`.
- `lib/src/app.dart`: Root `PortfolioApp` wiring `ChangeNotifierProvider<PortfolioController>` and `MaterialApp`.
- `lib/src/core/`:
  - `constants/`: Design tokens, timings, colors, and responsive breakpoints (`AppConstants`).
  - `security/`: Pure-Dart URI validation (`UrlValidator`).
  - `theme/`: Material light theme (`AppTheme`).
  - `utils/`: `kDebugMode`-guarded logging (`AppLogger`).
  - `widgets/`: Pure-Flutter animation primitives (`FadeInBox`, `StaggeredSlideFade`, `TyperText`).
- `lib/src/features/portfolio/`:
  - `domain/`: Immutable entities (`Project`, `FooterLink`, `PortfolioContent`) and abstract interfaces (`PortfolioRepository`, `ExternalLinkLauncher`). **Must never import `package:flutter/*`, `package:material_ui/*`, `dart:ui`, `dart:html`, `package:web/*`, or platform plugins.**
  - `data/`: `StaticPortfolioRepository` and `UrlLauncherService`.
  - `presentation/`: `PortfolioController` (`ChangeNotifier`), `HomeScreen`, and section/card widgets.

## Code Quality & Complexity Rules

- **SOLID & Separation of Concerns**: Zero business logic or hardcoded domain lists inside UI widgets. Use narrow `context.select` / `context.read` listeners.
- **Complexity Limits**: Cyclomatic complexity ≤ 10 and cognitive complexity ≤ 15 per method. Extract focused helper widgets/methods instead of deep nesting.
- **Resource Disposal**: Dispose every `AnimationController`, `ScrollController`, `TextEditingController`, `FocusNode`, `StreamSubscription`, and `Timer` in `State.dispose()`.
- **Static Analysis**: `analysis_options.yaml` enforces `strict-casts`, `strict-inference`, `strict-raw-types`, `unawaited_futures`, `use_build_context_synchronously`, and `avoid_print`. Both `flutter analyze` and `flutter test` must pass with 0 issues.
- **UI Package**: Use `package:material_ui/material_ui.dart` (Flutter 3.47+ migration) and `ScrollCacheExtent` instead of deprecated `cacheExtent`.

## Web Visual Fidelity & Scope Rules

- Preserve exact visual styling, spacing, animations, copy, and URLs unless explicitly requested otherwise.
- On `>= 600px`, keep the 1:2 side-by-side `OUR PROJECTS` + `ProjectsList` `Row`. Below `600px`, stack cleanly with full-width cards to prevent `RenderFlex` overflows.
- Respect `MediaQuery.disableAnimationsOf(context)` (`prefers-reduced-motion`) across all custom animations and the HTML preloader.

## Web Security Rules (OWASP)

- Validate all outbound URLs with `UrlValidator.tryParseAllowed` (`https` with non-empty host and no embedded credentials, or validated `mailto`).
- Launch external `https` links with `webOnlyWindowName: '_blank'`.
- Maintain the Content Security Policy (CSP) and `Referrer-Policy` (`strict-origin-when-cross-origin`) in `web/index.html`.
- Never use `print()` in `lib/`; use `AppLogger`. Never import `dart:html` or `dart:js` (keep Wasm compatibility).
- Never commit secrets, keystores, `*.symbols`, `app.*.map.json`, or `build/` artifacts.

## Verification Commands

```bash
flutter analyze
flutter test
flutter build web --release
flutter build web --release --wasm
```
