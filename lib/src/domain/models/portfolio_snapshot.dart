import 'career_milestone.dart';
import 'certification_entry.dart';
import 'org_achievement.dart';
import 'project_entry.dart';
import 'recruiter_preferences.dart';
import 'release_metadata.dart';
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

  /// Academic or professional honors and awards earned.
  final List<String> honors;

  /// Spoken languages paired with proficiency levels.
  final List<String> spokenLanguages;

  /// Recruiter-facing location, work-arrangement, and joining preferences.
  final RecruiterPreferences recruiterPreferences;

  /// Footer navigation and copyright entries.
  final List<SocialLink> socialLinks;

  /// Published website version, release date, and resume freshness metadata.
  final ReleaseMetadata releaseMetadata;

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
    required this.releaseMetadata,
    this.engineerName = '',
    this.careerSummary = '',
    this.careerMilestones = const <CareerMilestone>[],
    this.orgAchievements = const <OrgAchievement>[],
    this.skillCategories = const <SkillCategoryGroup>[],
    this.certifications = const <CertificationEntry>[],
    this.honors = const <String>[],
    this.spokenLanguages = const <String>[],
    this.recruiterPreferences = const RecruiterPreferences(),
  });

  /// Earliest recorded academic or industry milestone start year.
  int get careerStartYear {
    if (careerMilestones.isEmpty) {
      return 2026;
    }
    return careerMilestones
        .map((CareerMilestone m) => m.startYear)
        .reduce((int a, int b) => a < b ? a : b);
  }

  /// Latest milestone year or current year when an ongoing role exists.
  int get careerEndYear {
    if (careerMilestones.isEmpty) {
      return 2026;
    }
    return careerMilestones
        .map((CareerMilestone m) => m.endYear ?? m.startYear)
        .reduce((int a, int b) => a > b ? a : b);
  }

  /// Most recent ongoing work milestone, or `null` when none is current.
  CareerMilestone? get currentRole {
    for (final CareerMilestone milestone in careerMilestones) {
      if (milestone.kind == CareerMilestoneKind.work &&
          milestone.endYear == null) {
        return milestone;
      }
    }
    return null;
  }

  /// Highest completed degree, taken as the latest-ending education milestone.
  CareerMilestone? get highestEducation {
    CareerMilestone? best;
    for (final CareerMilestone milestone in careerMilestones) {
      if (milestone.kind != CareerMilestoneKind.education) {
        continue;
      }
      final int bestEnd = best == null ? -1 : (best.endYear ?? best.startYear);
      if ((milestone.endYear ?? milestone.startYear) > bestEnd) {
        best = milestone;
      }
    }
    return best;
  }

  /// Earliest start year across industry roles, or `null` when none exist.
  int? get workStartYear {
    int? earliest;
    for (final CareerMilestone milestone in careerMilestones) {
      if (milestone.kind == CareerMilestoneKind.work &&
          (earliest == null || milestone.startYear < earliest)) {
        earliest = milestone.startYear;
      }
    }
    return earliest;
  }

  /// Dynamic count of industry roles excluding university degree entries.
  int get workRoleCount => careerMilestones
      .where((CareerMilestone m) => m.kind == CareerMilestoneKind.work)
      .length;

  /// Dynamic count of live Google Play applications in the showcase.
  int get playStoreAppCount => projects
      .where((ProjectEntry p) => p.platformLabel == 'Play Store')
      .length;
}
