import 'package:flutter_test/flutter_test.dart';
import 'package:makesh_gitpage/src/data/repositories/curated_portfolio_repository.dart';
import 'package:makesh_gitpage/src/domain/models/portfolio_snapshot.dart';
import 'package:makesh_gitpage/src/domain/models/project_category.dart';

void main() {
  group('CuratedPortfolioRepository', () {
    test('returns expected curated portfolio catalog', () {
      const CuratedPortfolioRepository repository =
          CuratedPortfolioRepository();
      final PortfolioSnapshot snapshot = repository.loadPortfolio();

      expect(snapshot.appTitle, 'MakeshTech Hub');
      expect(snapshot.brandName, 'MakeshTech');
      expect(snapshot.projects.length, 7);
      expect(snapshot.socialLinks.length, 5);
      expect(
        snapshot.projects
            .where((p) => p.category == ProjectCategory.webApps)
            .length,
        2,
      );
      expect(
        snapshot.projects
            .where((p) => p.category == ProjectCategory.mobileApps)
            .length,
        2,
      );
      expect(
        snapshot.projects
            .where((p) => p.category == ProjectCategory.openSource)
            .length,
        3,
      );
      expect(snapshot.socialLinks.last.label, '© 2025 MakeshTech Inc.');
      expect(snapshot.socialLinks.last.isNavigable, isFalse);
    });
  });
}
