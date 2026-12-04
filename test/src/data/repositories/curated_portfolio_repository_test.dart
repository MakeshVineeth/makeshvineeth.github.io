import 'package:flutter_test/flutter_test.dart';
import 'package:makesh_gitpage/src/data/repositories/curated_portfolio_repository.dart';
import 'package:makesh_gitpage/src/domain/models/portfolio_snapshot.dart';
import 'package:makesh_gitpage/src/domain/models/project_category.dart';
import 'package:makesh_gitpage/src/domain/models/project_entry.dart';

void main() {
  group('CuratedPortfolioRepository', () {
    test('returns all 7 flagship projects and expected categories', () {
      const CuratedPortfolioRepository repository =
          CuratedPortfolioRepository();
      final PortfolioSnapshot snapshot = repository.loadPortfolio();

      expect(snapshot.appTitle, 'MakeshTech Hub');
      expect(snapshot.brandName, 'MakeshTech');
      expect(snapshot.projects.length, 7);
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
      expect(snapshot.socialLinks.last.label, '© 2025 MakeshTech Inc.');
      expect(snapshot.socialLinks.last.isNavigable, isFalse);
    });
  });
}
