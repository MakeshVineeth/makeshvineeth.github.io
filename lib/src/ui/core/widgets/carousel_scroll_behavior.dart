import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Scroll behavior enabling touch, mouse, and trackpad drag scrolling for carousels.
class CarouselScrollBehavior extends MaterialScrollBehavior {
  /// Creates a [CarouselScrollBehavior].
  const new();

  @override
  Set<PointerDeviceKind> get dragDevices => const <PointerDeviceKind>{
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
    PointerDeviceKind.unknown,
  };
}
