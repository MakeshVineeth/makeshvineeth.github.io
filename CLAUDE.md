# CLAUDE.md

See [AGENTS.md](AGENTS.md) for the authoritative MVVM architecture, Dartdoc, SOLID, complexity, accessibility, Web security, MkDocs, and `.agents/skills/` guidelines.

Quick verification checklist before any commit:
1. Run `.agents/skills/pii-scan/SKILL.md` — 0 leaked secrets or private PII.
2. `dart format --output=none --set-exit-if-changed lib test` — clean formatting.
3. `flutter analyze --fatal-infos` — 0 issues.
4. `flutter test --coverage` — 100% pass across architecture, unit, widget, and responsive tests.
5. `flutter build web --release --wasm` — succeeds cleanly with CSP and asset hygiene intact.
6. Follow `.agents/skills/conventional-commits/SKILL.md` for commit formatting.
