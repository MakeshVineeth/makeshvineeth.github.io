# 2. Pure-Flutter Animations and Zero Legacy Dependencies

Date: 2026-12-04

## Status

Accepted

## Context

`pubspec.yaml` depended on `flutter_fadein` (unmaintained since 2021), `flutter_staggered_animations` (unmaintained since 2022), `animated_text_kit` (used only for `TyperAnimatedText`), `responsive_framework` (imported but unused), and `cupertino_icons` (unused, adding icon font bloat to the web bundle). Additionally, Flutter 3.47+ deprecated `package:flutter/material.dart` in favor of `package:material_ui/material_ui.dart`, and `ProjectsList` leaked an undisposed `ScrollController` inside a `StatelessWidget`.

## Decision

- Remove `flutter_fadein`, `flutter_staggered_animations`, `animated_text_kit`, `responsive_framework`, and `cupertino_icons`.
- Implement zero-dependency, properly disposed pure-Flutter replacements in `lib/src/core/widgets/`:
  - `FadeInBox` (replaces `FadeIn`)
  - `StaggeredSlideFade` (replaces `AnimationConfiguration` / `SlideAnimation` / `FadeInAnimation`)
  - `TyperText` (replaces `TyperAnimatedText` using `characters` grapheme clusters)
- Convert `ProjectsListView` to a `StatefulWidget` that disposes its `ScrollController`.
- Migrate all Material imports to `package:material_ui/material_ui.dart` and `cacheExtent` to `scrollCacheExtent: ScrollCacheExtent.pixels(...)`.
- Respect `MediaQuery.disableAnimationsOf(context)` (`prefers-reduced-motion`) in every animation widget.

## Consequences

- Eliminates unmaintained third-party animation packages and unused `CupertinoIcons.ttf` font assets from `build/web/`.
- Achieves zero analyzer issues under strict Dart 3 lints while preserving 100% visual, timing, and interaction parity with `master`.
