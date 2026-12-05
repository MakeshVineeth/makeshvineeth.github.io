import 'career_milestone.dart';
import 'certification_entry.dart';
import 'org_achievement.dart';
import 'project_entry.dart';
import 'skill_category_group.dart';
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

  /// Engineer full name displayed on the Experience timeline header.
  final String engineerName;

  /// Concise professional summary displayed on the Experience tab.
  final String careerSummary;

  /// Rotating typewriter messages displayed in the hero section.
  final List<String> taglineMessages;

  /// Curated list of personal engineering projects.
  final List<ProjectEntry> projects;

  /// Ordered work and education milestones along the career timeline.
  final List<CareerMilestone> careerMilestones;

  /// Quantified organization-specific engineering achievements.
  final List<OrgAchievement> orgAchievements;

  /// Categorized engineering skill sets displayed in the Skills tab.
  final List<SkillCategoryGroup> skillCategories;

  /// Earned technical certifications paired with their issuers.
  final List<CertificationEntry> certifications;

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
    this.engineerName = '',
    this.careerSummary = '',
    this.careerMilestones = const <CareerMilestone>[],
    this.orgAchievements = const <OrgAchievement>[],
    this.skillCategories = const <SkillCategoryGroup>[],
    this.certifications = const <CertificationEntry>[],
  });
}
