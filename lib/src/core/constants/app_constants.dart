import 'package:material_ui/material_ui.dart';

/// Design tokens, timings, and layout constants preserving exact visual
/// fidelity with the original MakeshTech Hub web portfolio.
abstract final class AppConstants {
  static const String appTitle = 'MakeshTech Hub';

  // Brand palette
  static const Color backgroundColor = Colors.white;
  static const Color foregroundColor = Colors.white;
  static const Color brandBlue = Colors.blue;
  static const Color footerBackground = Color(0xFF333333);

  // Typography & geometry
  static const double letterSpacing = 1.0;
  static const double headerFontSize = 30.0;
  static const double sectionHeadingFontSize = 20.0;
  static const double footerFontSize = 15.0;
  static const double cardCornerRadius = 20.0;
  static const double cardElevation = 2.0;
  static const double footerHeight = 60.0;
  static const double sectionPadding = 15.0;
  static const double footerPadding = 5.0;
  static const double cardHorizontalPadding = 30.0;
  static const double cardVerticalPadding = 15.0;
  static const double cardDescriptionGap = 5.0;
  static const double cardBottomSpacing = 5.0;

  // Responsive breakpoint (preserves original 1:2 side-by-side Row at >= 600px)
  static const double mobileBreakpoint = 600.0;

  // Animation timings (exact match with original app)
  static const Duration scaffoldFadeDuration = Duration(milliseconds: 1000);
  static const Duration projectCardFadeDuration = Duration(milliseconds: 1500);
  static const Duration staggeredListDuration = Duration(seconds: 1);
  static const Duration headerTypeSpeed = Duration(milliseconds: 150);
  static const Duration headerPauseDuration = Duration(seconds: 2);
  static const int headerRepeatCount = 3;
  static const Duration cardDescriptionTypeSpeed = Duration(milliseconds: 15);

  static const BorderRadius cardBorderRadius = BorderRadius.all(
    Radius.circular(cardCornerRadius),
  );
}
