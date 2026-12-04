# CLAUDE.md

See [AGENTS.md](AGENTS.md) for the authoritative architecture, SOLID, complexity, visual fidelity, Web security, and verification guidelines for this repository.

Quick verification checklist before any commit:
1. `flutter analyze` — 0 issues.
2. `flutter test` — all architecture, unit, widget, and 6-viewport overflow tests pass.
3. `flutter build web --release` — succeeds cleanly; inspect `build/web/` for CSP, manifest, and asset hygiene.
