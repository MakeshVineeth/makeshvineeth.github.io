# AGENTS.md — Engineering & Architecture Guide

This document defines the architecture, quality gates, documentation rules, workspace skills, and verification commands for **MakeshTech Hub** (`makeshvineeth.github.io`), a production Flutter Web engineering portfolio.

## Architecture (Layered MVVM)

All application source lives under `lib/src/`:

- `lib/main.dart`: Minimal entrypoint invoking `PortfolioApp`.
- `lib/src/app.dart`: Root `PortfolioApp` wiring `ChangeNotifierProvider<PortfolioViewModel>` and Material 3 light/dark `MaterialApp`.
- `lib/src/core/`:
  - `security/url_security_policy.dart`: Pure-Dart URI allowlist (`parseAllowedUri`).
  - `diagnostics/app_diagnostics.dart`: `kDebugMode`-guarded logging (`logDebug`, `logWarning`).
- `lib/src/domain/`:
  - `models/`: Immutable domain entities (`ProjectCategory`, `ProjectEntry`, `ProjectSortMode`, `ReleaseMetadata`, `HighlightedSpan`, `CareerMilestone`, `OrgAchievement`, `SkillCategoryGroup`, `CertificationEntry`, `SocialLink`, `PortfolioSnapshot`, `sealed LaunchOutcome`) using Dart 3.13+ primary/concise constructors.
  - `repositories/`: `PortfolioCatalogRepository` interface.
  - `services/`: `ExternalLinkGateway` interface, `FuzzySearchEngine`, and `HighlightedTextParser`.
  - **Isolation Rule**: `domain/` and `core/security/` MUST NEVER import `package:flutter/*`, `package:material_ui/*`, `dart:ui`, `dart:html`, `package:web/*`, or platform plugins (enforced by `test/architecture/layer_isolation_test.dart`).
- `lib/src/data/`:
  - `repositories/curated_portfolio_repository.dart`: Curated static data source.
  - `services/url_launcher_gateway.dart`: `url_launcher` wrapper returning `LaunchOutcome`.
- `lib/src/ui/`:
  - `core/theme/`: `PortfolioColors` (`ThemeExtension`), `PortfolioTypography` (`google_fonts`: `Google Sans`), `PortfolioTheme`.
  - `core/widgets/`: `MaxWidthSection`, `EntranceFadeSlide`, `TypewriterTagline`, `SmoothAssetImage`, `HighlightedText`, `SmoothWheelScrollWrapper`, `ScrollJumpControls`, and `@Preview` definitions in `previews.dart`.
  - `features/portfolio/view_models/portfolio_view_model.dart`: `ChangeNotifier` managing category filtering, sorting, fuzzy search, theme mode, and outbound links.
  - `features/portfolio/views/`: `PortfolioHomeView` and modular section/card widgets.

## Code Quality, Naming & Documentation

- **Living-Document Naming**: Use unambiguous, domain-authentic names (`PortfolioViewModel`, `PortfolioCatalogRepository`, `ExternalLinkGateway`, `UrlSecurityPolicy.parseAllowedUri`, `openExternalLink`).
- **Compact Dartdoc (`public_member_api_docs: true`)**: Every public declaration in `lib/` must have a concise, single-sentence `///` summary ending with a period. Avoid Javadoc tags (`@param`, `@return`) and avoid verbose inline comments inside method bodies (place architectural explanations in `docs/`).
- **Complexity & Disposal**: Keep cyclomatic complexity ≤ 10 and cognitive complexity ≤ 15 per method. Dispose every `AnimationController`, `CurvedAnimation`, `ScrollController`, and `Timer` in `State.dispose()`.
- **Static Analysis**: `analysis_options.yaml` enforces `strict-casts`, `strict-inference`, `strict-raw-types`, `public_member_api_docs`, `comment_references: error`, `unawaited_futures: error`, `use_build_context_synchronously: error`, and `avoid_print: error`. Run `flutter analyze --fatal-infos`.
- **UI Package**: Import `package:material_ui/material_ui.dart` (Flutter 3.47+ migration).

## Responsive UI & Accessibility

- Use `LayoutBuilder` and `MediaQuery.sizeOf(context)` to adapt between 1, 2, and 3 project columns cleanly with zero `RenderFlex` overflows across `320x568` through `1920x1080` in both Light and Dark themes.
- Respect `MediaQuery.disableAnimationsOf(context)` (`prefers-reduced-motion`) across all custom animations and `web/index.html`.
- Provide descriptive `Semantics` labels, `Tooltip`s on icon buttons, and WCAG AA+ color contrast.

## Web Security Rules (OWASP)

- Validate all outbound URLs with `UrlSecurityPolicy.parseAllowedUri` (`https` with non-empty host and no `userInfo`, or strict `mailto`).
- Launch external `https` links with `webOnlyWindowName: '_blank'`.
- Maintain the Content Security Policy (CSP) and `Referrer-Policy` (`strict-origin-when-cross-origin`) in `web/index.html`.
- Never use `print()` in `lib/` and never import `dart:html` or `dart:js` (keep Wasm compatibility).
- Never commit secrets, keystores, `*.symbols`, `app.*.map.json`, `coverage/`, `.widget_preview/`, or `/build/`.

## Documentation & Workspace Skills

- MkDocs site configuration lives in `mkdocs.yml` with Markdown docs under `docs/`, Structurizr C4 DSLs in `docs/architecture/c4/`, and rendered PNG diagrams in `docs/architecture/images/`.
- Project skills live in `.agents/skills/`:
  - `.agents/skills/conventional-commits/SKILL.md`
  - `.agents/skills/pii-scan/SKILL.md`
  - `.agents/skills/update-release-status/SKILL.md`
  - `.agents/skills/add-project/SKILL.md`

## Verification Commands

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test --coverage
flutter build web --release --wasm
```
