import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';

/// Application theme definitions matching the original light visual identity.
abstract final class AppTheme {
  static ThemeData light() {
    final ThemeData base = ThemeData.light();
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppConstants.backgroundColor,
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        foregroundColor: AppConstants.foregroundColor,
      ),
      cardTheme: const CardThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: AppConstants.cardBorderRadius,
        ),
      ),
      textTheme: TextTheme(
        bodyMedium: base.textTheme.bodyMedium?.copyWith(
          fontFeatures: const <FontFeature>[FontFeature.proportionalFigures()],
        ),
      ),
    );
  }
}
