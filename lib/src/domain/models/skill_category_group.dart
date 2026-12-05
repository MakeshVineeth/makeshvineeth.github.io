/// Immutable group of related technical skills displayed in its own card.
class SkillCategoryGroup {
  /// Stable slug identifier for layout keys.
  final String id;

  /// Display heading for this skill category.
  final String title;

  /// Brief qualifier describing the domain scope of [skills].
  final String subtitle;

  /// Ordered technical skills and tools belonging to this category.
  final List<String> skills;

  /// Creates an immutable [SkillCategoryGroup].
  const new({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.skills,
  });
}
