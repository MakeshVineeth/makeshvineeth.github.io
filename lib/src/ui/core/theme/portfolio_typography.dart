import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'portfolio_palette.dart';

/// Precomputed Google Sans secondary styles stored on [ThemeData] to avoid
/// per-frame `GoogleFonts` allocations during widget builds and scrolling.
class PortfolioTextStyles extends ThemeExtension<PortfolioTextStyles> {
  /// Compact style for hero eyebrow chips.
  final TextStyle monoEyebrow;

  /// Compact style for section kickers.
  final TextStyle monoKicker;

  /// Compact style for platform badges on project cards.
  final TextStyle monoPlatform;

  /// Compact style for tag and skill pills.
  final TextStyle monoTag;

  /// Compact style for hero metric numbers and highlights.
  final TextStyle monoMetric;

  /// Compact style for brand monograms and inverted pill badges.
  final TextStyle monoMonogram;

  /// Creates a [PortfolioTextStyles] theme extension.
  const new({
    required this.monoEyebrow,
    required this.monoKicker,
    required this.monoPlatform,
    required this.monoTag,
    required this.monoMetric,
    required this.monoMonogram,
  });

  /// Builds precomputed badge and kicker styles for [colors] and [onPrimary].
  factory PortfolioTextStyles.fromColors({
    required PortfolioColors colors,
    required Color onPrimary,
  }) {
    const List<FontFeature> tabular = <FontFeature>[
      FontFeature.tabularFigures(),
    ];
    return PortfolioTextStyles(
      monoEyebrow: GoogleFonts.googleSans(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.9,
        color: colors.badgeText,
        fontFeatures: tabular,
      ),
      monoKicker: GoogleFonts.googleSans(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
        color: colors.accent,
        fontFeatures: tabular,
      ),
      monoPlatform: GoogleFonts.googleSans(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        color: colors.inkSecondary,
        fontFeatures: tabular,
      ),
      monoTag: GoogleFonts.googleSans(
        fontSize: 11.5,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
        color: colors.inkSecondary,
        fontFeatures: tabular,
      ),
      monoMetric: GoogleFonts.googleSans(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
        color: colors.inkPrimary,
        fontFeatures: tabular,
      ),
      monoMonogram: GoogleFonts.googleSans(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
        color: onPrimary,
        fontFeatures: tabular,
      ),
    );
  }

  /// Convenience accessor returning [PortfolioTextStyles] from [context].
  static PortfolioTextStyles of(BuildContext context) {
    final PortfolioTextStyles? ext = Theme.of(context)
        .extension<PortfolioTextStyles>();
    if (ext != null) {
      return ext;
    }
    return PortfolioTextStyles.fromColors(
      colors: PortfolioColors.light,
      onPrimary: Colors.white,
    );
  }

  @override
  PortfolioTextStyles copyWith({
    TextStyle? monoEyebrow,
    TextStyle? monoKicker,
    TextStyle? monoPlatform,
    TextStyle? monoTag,
    TextStyle? monoMetric,
    TextStyle? monoMonogram,
  }) {
    return PortfolioTextStyles(
      monoEyebrow: monoEyebrow ?? this.monoEyebrow,
      monoKicker: monoKicker ?? this.monoKicker,
      monoPlatform: monoPlatform ?? this.monoPlatform,
      monoTag: monoTag ?? this.monoTag,
      monoMetric: monoMetric ?? this.monoMetric,
      monoMonogram: monoMonogram ?? this.monoMonogram,
    );
  }

  @override
  PortfolioTextStyles lerp(
    covariant ThemeExtension<PortfolioTextStyles>? other,
    double t,
  ) {
    if (other is! PortfolioTextStyles) {
      return this;
    }
    return PortfolioTextStyles(
      monoEyebrow:
          TextStyle.lerp(monoEyebrow, other.monoEyebrow, t) ?? monoEyebrow,
      monoKicker: TextStyle.lerp(monoKicker, other.monoKicker, t) ?? monoKicker,
      monoPlatform:
          TextStyle.lerp(monoPlatform, other.monoPlatform, t) ?? monoPlatform,
      monoTag: TextStyle.lerp(monoTag, other.monoTag, t) ?? monoTag,
      monoMetric: TextStyle.lerp(monoMetric, other.monoMetric, t) ?? monoMetric,
      monoMonogram:
          TextStyle.lerp(monoMonogram, other.monoMonogram, t) ?? monoMonogram,
    );
  }
}

/// Editorial typography scale built with `Google Sans` for calm readability.
abstract final class PortfolioTypography {
  /// Builds the full Material [TextTheme] configured for [colors].
  static TextTheme buildTextTheme(PortfolioColors colors) {
    final TextTheme googleSansBase = GoogleFonts.googleSansTextTheme();
    const List<FontFeature> tabular = <FontFeature>[
      FontFeature.tabularFigures(),
    ];

    return googleSansBase.copyWith(
      displayMedium: GoogleFonts.googleSans(
        fontSize: 44,
        fontWeight: FontWeight.w700,
        height: 1.12,
        letterSpacing: -0.6,
        color: colors.inkPrimary,
      ),
      headlineMedium: GoogleFonts.googleSans(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 1.24,
        letterSpacing: -0.3,
        color: colors.inkPrimary,
      ),
      titleLarge: GoogleFonts.googleSans(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.1,
        color: colors.inkPrimary,
      ),
      titleMedium: GoogleFonts.googleSans(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: colors.inkPrimary,
      ),
      bodyLarge: GoogleFonts.googleSans(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.62,
        color: colors.inkSecondary,
        fontFeatures: tabular,
      ),
      bodyMedium: GoogleFonts.googleSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.56,
        color: colors.inkSecondary,
        fontFeatures: tabular,
      ),
      labelLarge: GoogleFonts.googleSans(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.2,
        color: colors.inkPrimary,
      ),
    );
  }
}
