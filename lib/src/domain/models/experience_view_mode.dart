/// Sub-views selectable inside the Experience portfolio section.
enum ExperienceViewMode {
  /// Global chronological progression across Work Experience and Education.
  timeline('Timeline'),

  /// Scoped production impact outcomes grouped by organization.
  impact('Company impact');

  /// Human-readable label shown inside the Experience mode switcher.
  final String label;

  /// Creates an [ExperienceViewMode].
  const new(this.label);
}
