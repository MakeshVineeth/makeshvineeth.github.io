# Development, Testing & Agent Skills

## Commands

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test --coverage
flutter build web --release --wasm
```

## Widget Previews

Interactive component previews are defined in `lib/src/ui/core/widgets/previews.dart` using `package:flutter/widget_previews.dart`. Run `flutter widget-preview start` or open the Flutter Widget Preview panel in your IDE.

## Workspace Agent Skills

Project-specific skills live in `.agents/skills/`:

- [Conventional Commits](../.agents/skills/conventional-commits/SKILL.md)
- [PII & Secrets Scan](../.agents/skills/pii-scan/SKILL.md)

## Local MkDocs Preview

```bash
pip install mkdocs-material
mkdocs serve
```
