import 'project_entry.dart';
import 'social_link.dart';

/// Immutable aggregate snapshot of the entire portfolio catalog.
class PortfolioSnapshot {
  /// Browser document title for the portfolio application.
  final String appTitle;

  /// Short brand monogram name displayed in navigation and footer.
  final String brandName;

  /// Monospace eyebrow label displayed above the hero headline.
  final String eyebrowLabel;

  /// Primary hero display title.
  final String headline;

  /// Concise hero summary describing the portfolio focus.
  final String subtitle;

  /// Rotating typewriter messages displayed in the hero section.
  final List<String> taglineMessages;

  /// Curated list of engineering projects.
  final List<ProjectEntry> projects;

  /// Footer navigation and copyright entries.
  final List<SocialLink> socialLinks;

  /// Creates an immutable [PortfolioSnapshot].
  const new({
    required this.appTitle,
    required this.brandName,
    required this.eyebrowLabel,
    required this.headline,
    required this.subtitle,
    required this.taglineMessages,
    required this.projects,
    required this.socialLinks,
  });
}
