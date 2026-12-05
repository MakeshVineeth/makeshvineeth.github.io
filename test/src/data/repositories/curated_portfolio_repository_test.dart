import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:makesh_gitpage/src/core/security/url_security_policy.dart';
import 'package:makesh_gitpage/src/data/repositories/curated_portfolio_repository.dart';
import 'package:makesh_gitpage/src/domain/models/career_milestone.dart';
import 'package:makesh_gitpage/src/domain/models/portfolio_snapshot.dart';
import 'package:makesh_gitpage/src/domain/models/project_category.dart';
import 'package:makesh_gitpage/src/domain/models/project_entry.dart';
import 'package:makesh_gitpage/src/domain/models/project_screenshot.dart';

void main() {
  group('CuratedPortfolioRepository', () {
    test('returns all 7 flagship projects, screenshots, career timeline, and skills', () {
      const CuratedPortfolioRepository repository =
          CuratedPortfolioRepository();
      final PortfolioSnapshot snapshot = repository.loadPortfolio();

      expect(snapshot.appTitle, 'MakeshTech Hub');
      expect(snapshot.brandName, 'MakeshTech');
      expect(snapshot.engineerName, 'Vineeth Makesh');
      expect(snapshot.projects.length, 7);
      expect(snapshot.careerMilestones.length, 5);
      expect(snapshot.orgAchievements.length, 8);
      expect(snapshot.skillCategories.length, 9);
      expect(snapshot.certifications.length, 2);
      expect(snapshot.socialLinks.length, 5);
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
      expect(snapshot.socialLinks.last.label, '© 2026 MakeshTech Inc.');
      expect(snapshot.socialLinks.last.isNavigable, isFalse);

      for (final ProjectEntry project in snapshot.projects) {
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
    });
  });
}
