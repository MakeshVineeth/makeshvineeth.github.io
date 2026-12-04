import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'portfolio_palette.dart';

/// Typography scale pairing `Plus Jakarta Sans`, `Inter`, and `JetBrains Mono`.
abstract final class PortfolioTypography {
  /// Builds the full Material [TextTheme] configured for [colors].
  static TextTheme buildTextTheme(PortfolioColors colors) {
    final TextTheme interBase = GoogleFonts.interTextTheme();
    const List<FontFeature> tabular = <FontFeature>[
      FontFeature.tabularFigures(),
    ];

    return interBase.copyWith(
      displayMedium: GoogleFonts.plusJakartaSans(
        fontSize: 44,
        fontWeight: FontWeight.w800,
        height: 1.12,
        letterSpacing: -0.8,
        color: colors.inkPrimary,
      ),
      headlineMedium: GoogleFonts.plusJakartaSans(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.4,
        color: colors.inkPrimary,
      ),
      titleLarge: GoogleFonts.plusJakartaSans(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.3,
        letterSpacing: -0.2,
        color: colors.inkPrimary,
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: colors.inkPrimary,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.6,
        color: colors.inkSecondary,
        fontFeatures: tabular,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.6,
        color: colors.inkSecondary,
        fontFeatures: tabular,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: colors.inkPrimary,
      ),
    );
  }

  /// Returns a monospace [TextStyle] for eyebrows, tags, and metric counters.
  static TextStyle mono({
    required Color color,
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w500,
    double letterSpacing = 0.4,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      color: color,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
  }
}
