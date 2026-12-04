# 2. Pure-Flutter Animations and Zero Legacy Dependencies

Date: 2026-12-04

## Status

Accepted

## Context

Earlier dependencies included `flutter_fadein`, `flutter_staggered_animations`, `animated_text_kit`, `responsive_framework`, and `cupertino_icons`, adding unmaintained code and unused font bloat. Flutter 3.47+ also deprecated `package:flutter/material.dart` in favor of `package:material_ui/material_ui.dart`.

## Decision

- Remove all unmaintained animation/layout packages and `cupertino_icons`.
- Build zero-dependency pure-Flutter widgets (`EntranceFadeSlide`, `TypewriterTagline`) with full `AnimationController`, `CurvedAnimation`, and `Timer` disposal plus `MediaQuery.disableAnimationsOf(context)` support.
- Use `package:material_ui/material_ui.dart` and `dart_lints` / `flutter_lints` strict rules.

## Consequences

- Eliminates `CupertinoIcons.ttf` from `build/web/` and tree-shakes `MaterialIcons-Regular.otf`.
- Zero unmaintained UI packages remain in `pubspec.yaml`.
