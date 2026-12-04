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
    required this.accentSoft,
    required this.badgeBg,
    required this.badgeText,
    required this.footerBg,
    required this.footerText,
    required this.footerMuted,
  });

  /// Curated light palette with high-contrast slate ink and electric cobalt.
  static const PortfolioColors light = PortfolioColors(
    canvas: Color(0xFFF8FAFC),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF1F5F9),
    border: Color(0xFFE2E8F0),
    borderHover: Color(0xFF2563EB),
    inkPrimary: Color(0xFF0F172A),
    inkSecondary: Color(0xFF475569),
    accent: Color(0xFF2563EB),
    accentSoft: Color(0xFFEFF6FF),
    badgeBg: Color(0xFFEFF6FF),
    badgeText: Color(0xFF1D4ED8),
    footerBg: Color(0xFF0F172A),
    footerText: Color(0xFFF8FAFC),
    footerMuted: Color(0xFF94A3B8),
  );

  /// Curated dark palette with deep navy surfaces and crisp sky-blue accents.
  static const PortfolioColors dark = PortfolioColors(
    canvas: Color(0xFF0B1120),
    surface: Color(0xFF111827),
    surfaceMuted: Color(0xFF1E293B),
    border: Color(0xFF1E293B),
    borderHover: Color(0xFF38BDF8),
    inkPrimary: Color(0xFFF8FAFC),
    inkSecondary: Color(0xFFCBD5E1),
    accent: Color(0xFF38BDF8),
    accentSoft: Color(0xFF0C4A6E),
    badgeBg: Color(0xFF1E293B),
    badgeText: Color(0xFF7DD3FC),
    footerBg: Color(0xFF060913),
    footerText: Color(0xFFF8FAFC),
    footerMuted: Color(0xFF94A3B8),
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
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t) ?? accentSoft,
      badgeBg: Color.lerp(badgeBg, other.badgeBg, t) ?? badgeBg,
      badgeText: Color.lerp(badgeText, other.badgeText, t) ?? badgeText,
      footerBg: Color.lerp(footerBg, other.footerBg, t) ?? footerBg,
      footerText: Color.lerp(footerText, other.footerText, t) ?? footerText,
      footerMuted: Color.lerp(footerMuted, other.footerMuted, t) ?? footerMuted,
    );
  }
}
