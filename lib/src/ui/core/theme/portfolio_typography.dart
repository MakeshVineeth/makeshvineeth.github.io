import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'portfolio_palette.dart';

/// Precomputed monospace text styles stored on [ThemeData] to avoid
/// per-frame `GoogleFonts` allocations during widget builds and scrolling.
class PortfolioTextStyles extends ThemeExtension<PortfolioTextStyles> {
  /// Monospace style for hero eyebrow chips.
  final TextStyle monoEyebrow;

  /// Monospace style for section kickers.
  final TextStyle monoKicker;

  /// Monospace style for platform badges on project cards.
  final TextStyle monoPlatform;

  /// Monospace style for project tag pills.
  final TextStyle monoTag;

  /// Monospace style for hero metric numbers and highlights.
  final TextStyle monoMetric;

  /// Monospace style for the top-bar `MT` monogram.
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

  /// Builds precomputed monospace styles for [colors] and [onPrimary].
  factory PortfolioTextStyles.fromColors({
    required PortfolioColors colors,
    required Color onPrimary,
  }) {
    const List<FontFeature> tabular = <FontFeature>[
      FontFeature.tabularFigures(),
    ];
    return PortfolioTextStyles(
      monoEyebrow: GoogleFonts.jetBrainsMono(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
        color: colors.badgeText,
        fontFeatures: tabular,
      ),
      monoKicker: GoogleFonts.jetBrainsMono(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: colors.accent,
        fontFeatures: tabular,
      ),
      monoPlatform: GoogleFonts.jetBrainsMono(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: colors.inkSecondary,
        fontFeatures: tabular,
      ),
      monoTag: GoogleFonts.jetBrainsMono(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
        color: colors.inkSecondary,
        fontFeatures: tabular,
      ),
      monoMetric: GoogleFonts.jetBrainsMono(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
        color: colors.inkPrimary,
        fontFeatures: tabular,
      ),
      monoMonogram: GoogleFonts.jetBrainsMono(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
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
        height: 1.55,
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
}
