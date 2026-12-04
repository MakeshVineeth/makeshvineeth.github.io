import 'project_category.dart';

/// Immutable domain entity describing a curated engineering project.
class ProjectEntry {
  /// Stable slug identifier for this project.
  final String id;

  /// Display title shown on the showcase card.
  final String title;

  /// Concise description of the project purpose and capabilities.
  final String summary;

  /// Verified primary outbound destination URL.
  final String url;

  /// Primary category determining card badge iconography.
  final ProjectCategory primaryCategory;

  /// Full set of showcase categories this project belongs to.
  final Set<ProjectCategory> categories;

  /// Short technology or domain labels displayed on the card.
  final List<String> tags;

  /// Target distribution platform label (for example, `Play Store` or `GitHub`).
  final String platformLabel;

  /// Optional secondary destination URL such as a source repository or web demo.
  final String? secondaryUrl;

  /// Optional short label paired with [secondaryUrl].
  final String? secondaryLabel;

  /// Whether this project is highlighted as featured.
  final bool isFeatured;

  /// Creates an immutable [ProjectEntry].
  const new({
    required this.id,
    required this.title,
    required this.summary,
    required this.url,
    required this.primaryCategory,
    required this.categories,
    required this.tags,
    required this.platformLabel,
    this.secondaryUrl,
    this.secondaryLabel,
    this.isFeatured = false,
  });

  /// Whether this project belongs to [category].
  bool matchesCategory(ProjectCategory category) {
    return category == ProjectCategory.all || categories.contains(category);
  }

  /// Whether a valid secondary link target and label are present.
  bool get hasSecondaryLink => secondaryUrl != null && secondaryLabel != null;
}
