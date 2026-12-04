# 1. Feature-First Clean Architecture under lib/src

Date: 2026-12-04

## Status

Accepted

## Context

The original portfolio application placed 8 flat files directly under `lib/`, mixing hardcoded project data, styling tokens, `ThemeData` construction, and `url_launcher` calls inside widgets and a shared `FixedValues` helper class. This made unit testing impossible without a widget tree and created tight coupling between presentation and external URL launching.

## Decision

Refactor the codebase into Feature-First Clean Architecture under `lib/src/`:
- `core/` holds shared constants, security validators, theme, logger, and reusable pure-Flutter animation widgets.
- `features/portfolio/domain/` defines immutable entities and abstract contracts (`PortfolioRepository`, `ExternalLinkLauncher`) with zero Flutter UI, Web, or plugin dependencies.
- `features/portfolio/data/` implements `StaticPortfolioRepository` and `UrlLauncherService`.
- `features/portfolio/presentation/` hosts `PortfolioController` (`ChangeNotifier` + `Provider`), `HomeScreen`, and focused stateless/stateful widgets.
- Enforce domain isolation automatically via `test/architecture/domain_layer_isolation_test.dart`.

## Consequences

- Domain, validation, and controller logic are 100% unit-testable with fake `ExternalLinkLauncher` doubles.
- Dependency injection via `PortfolioApp` allows deterministic widget and responsive overflow testing.
- Adding future sections or data sources (e.g., remote JSON) requires only a new `PortfolioRepository` implementation without touching UI or domain code.
