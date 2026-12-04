import 'project_category.dart';

/// Immutable domain entity describing a curated engineering project.
class ProjectEntry {
  /// Stable slug identifier for this project.
  final String id;

  /// Display title shown on the showcase card.
  final String title;

  /// Concise description of the project purpose and capabilities.
  final String summary;

  /// Verified outbound destination URL.
  final String url;

  /// Primary category used for filtering.
  final ProjectCategory category;

  /// Short technology or domain labels displayed on the card.
  final List<String> tags;

  /// Target distribution platform label (for example, `Web App` or `Play Store`).
  final String platformLabel;

  /// Whether this project is highlighted as featured.
  final bool isFeatured;

  /// Creates an immutable [ProjectEntry].
  const new({
    required this.id,
    required this.title,
    required this.summary,
    required this.url,
    required this.category,
    required this.tags,
    required this.platformLabel,
    this.isFeatured = false,
  });
}
