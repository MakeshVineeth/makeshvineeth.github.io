import 'package:material_ui/material_ui.dart';

import 'portfolio_palette.dart';
import 'portfolio_typography.dart';

/// Material 3 light and dark theme factory for MakeshTech Hub.
abstract final class PortfolioTheme {
  /// Builds the editorial light [ThemeData].
  static ThemeData buildLightTheme() {
    return _buildTheme(
      brightness: Brightness.light,
      colors: PortfolioColors.light,
      onPrimary: Colors.white,
    );
  }

  /// Builds the editorial dark [ThemeData].
  static ThemeData buildDarkTheme() {
    return _buildTheme(
      brightness: Brightness.dark,
      colors: PortfolioColors.dark,
      onPrimary: const Color(0xFF10204A),
    );
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required PortfolioColors colors,
    required Color onPrimary,
  }) {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF405FAC),
      secondary: colors.accentSecondary,
      brightness: brightness,
      primary: colors.accent,
      onPrimary: onPrimary,
      surface: colors.surface,
      onSurface: colors.inkPrimary,
      outline: colors.border,
    );

    final TextTheme textTheme = PortfolioTypography.buildTextTheme(colors);
    final PortfolioTextStyles monoStyles = PortfolioTextStyles.fromColors(
      colors: colors,
      onPrimary: onPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.canvas,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[colors, monoStyles],
      appBarTheme: AppBarTheme(
        backgroundColor: colors.canvas,
        foregroundColor: colors.inkPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      dividerTheme: DividerThemeData(color: colors.border, thickness: 1),
      scrollbarTheme: ScrollbarThemeData(
        thumbVisibility: const WidgetStatePropertyAll<bool>(true),
        thickness: const WidgetStatePropertyAll<double>(7.0),
        radius: const Radius.circular(999),
        crossAxisMargin: 2,
        thumbColor: WidgetStatePropertyAll<Color>(
          brightness == Brightness.dark
              ? const Color(0xFF8E99BF)
              : const Color(0xFF7B85A8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.accent,
          foregroundColor: onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.inkPrimary,
          side: BorderSide(color: colors.border),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
