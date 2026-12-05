import 'package:material_ui/material_ui.dart';

/// Semantic color tokens for light and dark portfolio themes.
class PortfolioColors extends ThemeExtension<PortfolioColors> {
  /// Primary page canvas background.
  final Color canvas;

  /// Elevated card and panel surface.
  final Color surface;

  /// Subtle recessed surface for badges and filter chips.
  final Color surfaceMuted;

  /// Default hairline border color.
  final Color border;

  /// Accent border color on pointer hover or keyboard focus.
  final Color borderHover;

  /// High-contrast primary body and heading ink.
  final Color inkPrimary;

  /// Muted secondary ink for descriptions and metadata.
  final Color inkSecondary;

  /// Primary interactive brand accent color.
  final Color accent;

  /// Secondary brand accent harmonizing with the logo violet stop.
  final Color accentSecondary;

  /// Soft tinted surface paired with [accent].
  final Color accentSoft;

  /// Background fill for category and platform badges.
  final Color badgeBg;

  /// Foreground ink inside category and platform badges.
  final Color badgeText;

  /// Footer container background color.
  final Color footerBg;

  /// Primary footer link and brand ink.
  final Color footerText;

  /// Secondary muted footer ink for copyright and notes.
  final Color footerMuted;

  /// Creates a [PortfolioColors] theme extension.
  const new({
    required this.canvas,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.borderHover,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.accent,
    required this.accentSecondary,
    required this.accentSoft,
    required this.badgeBg,
    required this.badgeText,
    required this.footerBg,
    required this.footerText,
    required this.footerMuted,
  });

  /// Logo-derived light palette with slate ink, indigo cobalt, and violet accent.
  static const PortfolioColors light = PortfolioColors(
    canvas: Color(0xFFF7F8FC),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFEEF1F9),
    border: Color(0xFFDCE1F0),
    borderHover: Color(0xFF3A56A3),
    inkPrimary: Color(0xFF14192B),
    inkSecondary: Color(0xFF4A526B),
    accent: Color(0xFF3A56A3),
    accentSecondary: Color(0xFF6B4E9B),
    accentSoft: Color(0xFFEAEFFB),
    badgeBg: Color(0xFFE8EEFA),
    badgeText: Color(0xFF2D4791),
    footerBg: Color(0xFF111629),
    footerText: Color(0xFFF7F8FC),
    footerMuted: Color(0xFFA3ADC8),
  );

  /// Logo-derived dark palette with deep indigo surfaces and soft periwinkle accents.
  static const PortfolioColors dark = PortfolioColors(
    canvas: Color(0xFF0D101B),
    surface: Color(0xFF151A2B),
    surfaceMuted: Color(0xFF1E243B),
    border: Color(0xFF28304D),
    borderHover: Color(0xFF9AB5FF),
    inkPrimary: Color(0xFFF4F6FC),
    inkSecondary: Color(0xFFC1C8DF),
    accent: Color(0xFF9AB5FF),
    accentSecondary: Color(0xFFC9AEF5),
    accentSoft: Color(0xFF1D294D),
    badgeBg: Color(0xFF1E2847),
    badgeText: Color(0xFFBFD1FF),
    footerBg: Color(0xFF080A12),
    footerText: Color(0xFFF4F6FC),
    footerMuted: Color(0xFFA3ADC8),
  );

  /// Convenience accessor returning the active [PortfolioColors] from [context].
  static PortfolioColors of(BuildContext context) {
    return Theme.of(context).extension<PortfolioColors>() ?? light;
  }

  @override
  PortfolioColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceMuted,
    Color? border,
    Color? borderHover,
    Color? inkPrimary,
    Color? inkSecondary,
    Color? accent,
    Color? accentSecondary,
    Color? accentSoft,
    Color? badgeBg,
    Color? badgeText,
    Color? footerBg,
    Color? footerText,
    Color? footerMuted,
  }) {
    return PortfolioColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      borderHover: borderHover ?? this.borderHover,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      accent: accent ?? this.accent,
      accentSecondary: accentSecondary ?? this.accentSecondary,
      accentSoft: accentSoft ?? this.accentSoft,
      badgeBg: badgeBg ?? this.badgeBg,
      badgeText: badgeText ?? this.badgeText,
      footerBg: footerBg ?? this.footerBg,
      footerText: footerText ?? this.footerText,
      footerMuted: footerMuted ?? this.footerMuted,
    );
  }

  @override
  PortfolioColors lerp(
    covariant ThemeExtension<PortfolioColors>? other,
    double t,
  ) {
    if (other is! PortfolioColors) {
      return this;
    }
    return PortfolioColors(
      canvas: Color.lerp(canvas, other.canvas, t) ?? canvas,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      surfaceMuted:
          Color.lerp(surfaceMuted, other.surfaceMuted, t) ?? surfaceMuted,
      border: Color.lerp(border, other.border, t) ?? border,
      borderHover: Color.lerp(borderHover, other.borderHover, t) ?? borderHover,
      inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t) ?? inkPrimary,
      inkSecondary:
          Color.lerp(inkSecondary, other.inkSecondary, t) ?? inkSecondary,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      accentSecondary:
          Color.lerp(accentSecondary, other.accentSecondary, t) ??
          accentSecondary,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t) ?? accentSoft,
      badgeBg: Color.lerp(badgeBg, other.badgeBg, t) ?? badgeBg,
      badgeText: Color.lerp(badgeText, other.badgeText, t) ?? badgeText,
      footerBg: Color.lerp(footerBg, other.footerBg, t) ?? footerBg,
      footerText: Color.lerp(footerText, other.footerText, t) ?? footerText,
      footerMuted: Color.lerp(footerMuted, other.footerMuted, t) ?? footerMuted,
    );
  }
}
