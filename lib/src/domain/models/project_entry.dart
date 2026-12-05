import 'project_category.dart';
import 'project_screenshot.dart';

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

  /// Human-readable release or commit date shown on the card footer.
  final String lastUpdatedLabel;

  /// Numeric `YYYYMMDD` sort key paired with [lastUpdatedLabel].
  final int lastUpdatedSortKey;

  /// Ascending priority rank used when sorting by impact (`1` is highest).
  final int impactRank;

  /// Real light-theme screenshots ordered for the gallery and card cover.
  final List<ProjectScreenshot> lightScreenshots;

  /// Real dark-theme screenshots ordered for the gallery and card cover.
  final List<ProjectScreenshot> darkScreenshots;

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
    required this.lastUpdatedLabel,
    required this.lastUpdatedSortKey,
    required this.impactRank,
    this.secondaryUrl,
    this.secondaryLabel,
    this.isFeatured = false,
    this.lightScreenshots = const <ProjectScreenshot>[],
    this.darkScreenshots = const <ProjectScreenshot>[],
  });

  /// Whether this project belongs to [category].
  bool matchesCategory(ProjectCategory category) {
    return category == ProjectCategory.all || categories.contains(category);
  }

  /// Whether a valid secondary link target and label are present.
  bool get hasSecondaryLink => secondaryUrl != null && secondaryLabel != null;

  /// Real screenshots matching the active [isDark] brightness, with fallback for single-theme apps.
  List<ProjectScreenshot> screenshotsForBrightness({required bool isDark}) {
    final List<ProjectScreenshot> preferred = isDark
        ? darkScreenshots
        : lightScreenshots;
    if (preferred.isNotEmpty) {
      return preferred;
    }
    return isDark ? lightScreenshots : darkScreenshots;
  }

  /// Whether real screenshots exist for the active [isDark] brightness.
  bool hasScreenshotsForBrightness({required bool isDark}) =>
      screenshotsForBrightness(isDark: isDark).isNotEmpty;

  /// Combined list of all bundled light and dark screenshots.
  List<ProjectScreenshot> get allScreenshots => <ProjectScreenshot>[
    ...lightScreenshots,
    ...darkScreenshots,
  ];
}
