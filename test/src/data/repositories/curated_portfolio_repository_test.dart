import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:makesh_gitpage/src/core/security/url_security_policy.dart';
import 'package:makesh_gitpage/src/data/repositories/curated_portfolio_repository.dart';
import 'package:makesh_gitpage/src/domain/models/career_milestone.dart';
import 'package:makesh_gitpage/src/domain/models/certification_entry.dart';
import 'package:makesh_gitpage/src/domain/models/portfolio_snapshot.dart';
import 'package:makesh_gitpage/src/domain/models/project_category.dart';
import 'package:makesh_gitpage/src/domain/models/project_entry.dart';
import 'package:makesh_gitpage/src/domain/models/project_screenshot.dart';
import 'package:makesh_gitpage/src/domain/models/social_link.dart';

void main() {
  group('CuratedPortfolioRepository', () {
    test('returns 7 flagship projects, split career milestones, A2UI/AGUI/OutSystems skills, certs, and social links', () {
      const CuratedPortfolioRepository repository =
          CuratedPortfolioRepository();
      final PortfolioSnapshot snapshot = repository.loadPortfolio();

      expect(snapshot.appTitle, 'MakeshTech Hub');
      expect(snapshot.brandName, 'MakeshTech');
      expect(snapshot.engineerName, 'Vineeth Makesh');
      expect(snapshot.projects.length, 7);
      expect(snapshot.playStoreAppCount, 6);
      expect(snapshot.workRoleCount, 5);
      expect(snapshot.careerStartYear, 2017);
      expect(snapshot.careerMilestones.length, 7);
      expect(snapshot.orgAchievements.length, 9);
      expect(snapshot.skillCategories.length, 9);
      expect(snapshot.certifications.length, 6);
      expect(
        snapshot.certifications.any((c) => c.id == 'indian-servers-android'),
        isTrue,
      );
      expect(
        snapshot.certifications.any((c) => c.id == 'klu-merit-rank-1'),
        isTrue,
      );
      expect(
        snapshot.honors,
        contains(
          'Academic Award — Best Academic Performance (KL University Annual Fest)',
        ),
      );
      expect(snapshot.spokenLanguages.length, 3);
      expect(snapshot.socialLinks.length, 7);
      expect(File('assets/logos/makeshtech-logo.png').existsSync(), isTrue);
      expect(File('assets/logos/tcs-ion.png').existsSync(), isTrue);

      expect(snapshot.releaseMetadata.siteVersion, '9.9.3');
      expect(snapshot.currentRole?.organization, 'Saxo Bank');
      expect(snapshot.highestEducation?.organization, 'Amity University');
      expect(snapshot.recruiterPreferences.locations.first.label, 'Hyderabad');
      expect(snapshot.recruiterPreferences.locations.last.label, 'Chennai');
      expect(
        snapshot.recruiterPreferences.workArrangements.first.label,
        'Hybrid',
      );
      expect(snapshot.recruiterPreferences.joiningTimelineNote, isNotNull);
      expect(
        UrlSecurityPolicy.parseAllowedUri(
          snapshot.releaseMetadata.portfolioUrl,
        ),
        isNotNull,
      );
      expect(snapshot.releaseMetadata.siteUpdatedLabel, isNotEmpty);
      expect(snapshot.releaseMetadata.resumeUpdatedLabel, isNotEmpty);
      expect(snapshot.releaseMetadata.resumePreviewPages, isNotEmpty);
      for (final String pagePath
          in snapshot.releaseMetadata.resumePreviewPages) {
        expect(File(pagePath).existsSync(), isTrue);
      }
      expect(
        UrlSecurityPolicy.parseAllowedUri(
          snapshot.releaseMetadata.resumeViewUrl,
        ),
        isNotNull,
      );
      expect(
        UrlSecurityPolicy.parseAllowedUri(
          snapshot.releaseMetadata.resumeDownloadUrl,
        ),
        isNotNull,
      );

      expect(
        snapshot.careerMilestones.any(
          (CareerMilestone m) =>
              m.id == 'saxo-senior-associate' &&
              m.roleTitle == 'Senior Associate Software Developer' &&
              m.periodLabel == 'Jul 2026 – Present',
        ),
        isTrue,
      );
      expect(
        snapshot.careerMilestones.any(
          (CareerMilestone m) =>
              m.id == 'saxo-associate' &&
              m.roleTitle == 'Associate Software Developer' &&
              m.periodLabel == 'Jul 2025 – Jun 2026',
        ),
        isTrue,
      );

      expect(
        snapshot.careerMilestones.any(
          (CareerMilestone m) =>
              m.id == 'tcs-ion-summer-intern' &&
              m.organization == 'TCS iON' &&
              m.periodLabel == 'Jun 2022 – Aug 2022',
        ),
        isTrue,
      );

      expect(
        snapshot.careerMilestones.any(
          (CareerMilestone m) =>
              m.id == 'amity-mca' && m.promotionBadge == 'Grade · 8.02',
        ),
        isTrue,
      );
      expect(
        snapshot.careerMilestones.any(
          (CareerMilestone m) =>
              m.id == 'klu-bca' && m.promotionBadge == 'Grade · 9.58',
        ),
        isTrue,
      );
      expect(
        snapshot.orgAchievements.any((a) => a.id == 'ach-renovate-bot'),
        isTrue,
      );

      final List<String> allSkills = snapshot.skillCategories
          .expand((g) => g.skills)
          .toList();
      expect(
        allSkills,
        containsAll(<String>[
          'A2UI',
          'AG-UI (AGUI)',
          'OutSystems (O11)',
          'Firebase (Firestore)',
          'OWASP ZAP',
          'Nessus',
          'Spec-Driven Development',
          'Agentic AI Workflows',
          'ASP.NET Core',
          'Microsoft Azure',
          'TDD / BDD',
          'Custom MCP Servers',
          'MCP (Elasticsearch)',
          'MCP (Databricks)',
          'MCP (SonarQube)',
          'OpenCode',
          'LiteLLM',
          'RAG',
          'WPF',
          'Kali Linux',
          'VAPT',
        ]),
      );

      expect(
        snapshot.projects
            .where(
              (ProjectEntry p) =>
                  p.matchesCategory(ProjectCategory.engineering),
            )
            .length,
        3,
      );
      expect(
        snapshot.projects
            .where(
              (ProjectEntry p) => p.matchesCategory(ProjectCategory.utilities),
            )
            .length,
        4,
      );
      expect(
        snapshot.projects
            .where(
              (ProjectEntry p) => p.matchesCategory(ProjectCategory.openSource),
            )
            .length,
        6,
      );
      expect(
        snapshot.socialLinks.any((SocialLink s) => s.kind == SocialLinkKind.x),
        isTrue,
      );
      expect(snapshot.socialLinks.last.label, 'MakeshTech Inc.');
      expect(snapshot.socialLinks.last.isNavigable, isFalse);

      for (final ProjectEntry project in snapshot.projects) {
        expect(project.lastUpdatedLabel, isNotEmpty, reason: project.id);
        expect(
          project.lastUpdatedSortKey,
          greaterThan(20200101),
          reason: project.id,
        );
        expect(project.impactRank, greaterThan(0), reason: project.id);
        expect(project.allScreenshots, isNotEmpty, reason: project.id);
        expect(
          project.hasScreenshotsForBrightness(isDark: true),
          isTrue,
          reason: '${project.id} dark screenshots',
        );
        expect(
          project.hasScreenshotsForBrightness(isDark: false),
          isTrue,
          reason: '${project.id} light/fallback screenshots',
        );
        if (project.id == 'contourgen' || project.id == 'fluent-pad') {
          expect(
            project.screenshotsForBrightness(isDark: false),
            equals(project.darkScreenshots),
            reason: '${project.id} falls back to real screenshots',
          );
        } else {
          expect(
            project.screenshotsForBrightness(isDark: false),
            isNot(equals(project.screenshotsForBrightness(isDark: true))),
            reason: '${project.id} switches light vs dark screenshots',
          );
        }

        for (final ProjectScreenshot shot in project.allScreenshots) {
          expect(shot.caption, isNotEmpty, reason: shot.assetPath);
          expect(
            File(shot.assetPath).existsSync(),
            isTrue,
            reason: 'Missing screenshot asset ${shot.assetPath}',
          );
        }
      }

      for (final CareerMilestone milestone in snapshot.careerMilestones) {
        expect(
          File(milestone.logoAssetPath).existsSync(),
          isTrue,
          reason: 'Missing logo asset ${milestone.logoAssetPath}',
        );
        expect(
          UrlSecurityPolicy.parseAllowedUri(milestone.organizationUrl),
          isNotNull,
          reason: 'Invalid org URL ${milestone.organizationUrl}',
        );
      }

      for (final CertificationEntry cert in snapshot.certifications) {
        expect(
          cert.issuedDate,
          isNotNull,
          reason: 'Missing issued date on ${cert.id}',
        );
        expect(
          cert.imageAssetPath,
          isNotNull,
          reason: 'Missing cert image path on ${cert.id}',
        );
        expect(
          File(cert.imageAssetPath!).existsSync(),
          isTrue,
          reason: 'Missing cert image ${cert.imageAssetPath}',
        );
        if (cert.credentialUrl != null) {
          expect(
            UrlSecurityPolicy.parseAllowedUri(cert.credentialUrl!),
            isNotNull,
            reason: 'Invalid credential URL ${cert.credentialUrl}',
          );
        }
      }
    });
  });
}
