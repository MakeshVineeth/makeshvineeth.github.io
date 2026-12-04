# 1. Layered MVVM Architecture under `lib/src`

Date: 2026-12-04

## Status

Accepted

## Context

The initial portfolio placed flat files under `lib/`, mixing hardcoded project data, styling tokens, `ThemeData`, and `url_launcher` calls directly inside widgets. Unit testing without a widget tree was impossible.

## Decision

Organize `lib/src/` into layered MVVM modules:

- `core/security/` and `core/diagnostics/`: Pure-Dart URI policy and `kDebugMode`-guarded logging.
- `domain/`: Pure-Dart immutable entities (`ProjectEntry`, `SocialLink`, `PortfolioSnapshot`, `ProjectCategory`, `LaunchOutcome`) and contracts (`PortfolioCatalogRepository`, `ExternalLinkGateway`) with zero Flutter UI, Web, or plugin imports.
- `data/`: `CuratedPortfolioRepository` and `UrlLauncherGateway`.
- `ui/`: Shared theme/widgets (`ui/core/`) and feature-scoped ViewModels & Views (`ui/features/portfolio/`).

Enforce domain isolation automatically via `test/architecture/layer_isolation_test.dart`.

## Consequences

- Domain, security policy, and `PortfolioViewModel` are 100% unit-testable using fake gateways.
- Dependency injection in `PortfolioApp` enables deterministic widget and multi-viewport testing.
