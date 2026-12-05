/// Classification distinguishing industry roles from university degrees.
enum CareerMilestoneKind {
  /// Full-time or internship engineering role at an organization.
  work,

  /// Academic computer applications university degree program.
  education,
}

/// Immutable timeline milestone detailing a career role or academic degree.
class CareerMilestone {
  /// Stable slug identifier for keys and link routing.
  final String id;

  /// Primary year marker plotted along the historic career line.
  final String yearMarker;

  /// Concise era caption paired with [yearMarker] on compact timelines.
  final String eraShortLabel;

  /// Human-readable start and end date span.
  final String periodLabel;

  /// Organization or university name.
  final String organization;

  /// Concise location or organizational descriptor shown beneath the title.
  final String organizationSubtitle;

  /// Verified official HTTPS website for the organization.
  final String organizationUrl;

  /// Bundled asset path to the organization's official logo mark.
  final String logoAssetPath;

  /// Primary role or degree title displayed prominently on the timeline card.
  final String roleTitle;

  /// Optional official corporate designation or promotion track label.
  final String? officialTitle;

  /// Optional highlight pill badge indicating a promotion or conversion.
  final String? promotionBadge;

  /// Short narrative overview of scope and ownership.
  final String summary;

  /// Ordered impact highlights delivered during this milestone.
  final List<String> highlights;

  /// Classification separating corporate work roles from university degrees.
  final CareerMilestoneKind kind;

  /// Numeric start year used for chronological alignment across tracks.
  final int startYear;

  /// Numeric start month (1–12) used for chronological ordering.
  final int startMonth;

  /// Optional numeric end year (`null` when role is current).
  final int? endYear;

  /// Optional numeric end month (`null` when role is current).
  final int? endMonth;

  /// Creates an immutable [CareerMilestone].
  const new({
    required this.id,
    required this.yearMarker,
    required this.eraShortLabel,
    required this.periodLabel,
    required this.organization,
    required this.organizationSubtitle,
    required this.organizationUrl,
    required this.logoAssetPath,
    required this.roleTitle,
    required this.summary,
    required this.highlights,
    required this.kind,
    required this.startYear,
    required this.startMonth,
    this.endYear,
    this.endMonth,
    this.officialTitle,
    this.promotionBadge,
  });
}
