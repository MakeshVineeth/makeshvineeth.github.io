/// Immutable highlight summarizing a measurable organization-specific impact.
class OrgAchievement {
  /// Stable identifier for card keys.
  final String id;

  /// Quantified or high-signal outcome metric shown in monospace type.
  final String metric;

  /// Concise achievement title summarizing the engineering win.
  final String title;

  /// Organization where this achievement was delivered.
  final String organization;

  /// Engineering discipline tag such as Performance, Security, or AI Studio.
  final String categoryTag;

  /// Concrete architectural explanation of what shipped and its measurable impact.
  final String impact;

  /// Creates an immutable [OrgAchievement].
  const new({
    required this.id,
    required this.metric,
    required this.title,
    required this.organization,
    required this.categoryTag,
    required this.impact,
  });
}
