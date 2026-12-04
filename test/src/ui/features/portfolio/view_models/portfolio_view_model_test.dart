import 'package:flutter_test/flutter_test.dart';
import 'package:makesh_gitpage/src/data/repositories/curated_portfolio_repository.dart';
import 'package:makesh_gitpage/src/domain/models/launch_outcome.dart';
import 'package:makesh_gitpage/src/domain/models/project_category.dart';
import 'package:makesh_gitpage/src/domain/services/external_link_gateway.dart';
import 'package:makesh_gitpage/src/ui/features/portfolio/view_models/portfolio_view_model.dart';
import 'package:material_ui/material_ui.dart';

class _FakeExternalLinkGateway implements ExternalLinkGateway {
  final List<Uri> openedUris = <Uri>[];
  bool shouldFail = false;

  @override
  Future<LaunchOutcome> openExternalUri(Uri uri) async {
    openedUris.add(uri);
    if (shouldFail) {
      return LaunchFailed(uri, 'Simulated failure');
    }
    return LaunchSucceeded(uri);
  }
}

void main() {
  group('PortfolioViewModel', () {
    late _FakeExternalLinkGateway gateway;
    late PortfolioViewModel viewModel;

    setUp(() {
      gateway = _FakeExternalLinkGateway();
      viewModel = PortfolioViewModel(
        repository: const CuratedPortfolioRepository(),
        linkGateway: gateway,
      );
    });

    tearDown(() => viewModel.dispose());

    test('filters projects accurately by category and exposes counts', () {
      expect(viewModel.selectedCategory, ProjectCategory.all);
      expect(viewModel.visibleProjects.length, 7);
      expect(viewModel.countProjectsInCategory(ProjectCategory.all), 7);
      expect(viewModel.countProjectsInCategory(ProjectCategory.webApps), 2);
      expect(viewModel.countProjectsInCategory(ProjectCategory.mobileApps), 2);
      expect(viewModel.countProjectsInCategory(ProjectCategory.openSource), 3);

      viewModel.selectCategory(ProjectCategory.webApps);
      expect(viewModel.visibleProjects.length, 2);
      expect(
        viewModel.visibleProjects.every(
          (p) => p.category == ProjectCategory.webApps,
        ),
        isTrue,
      );
    });

    test('toggles theme mode between light and dark', () {
      expect(viewModel.themeMode, ThemeMode.light);
      viewModel.toggleThemeMode(Brightness.light);
      expect(viewModel.themeMode, ThemeMode.dark);
      viewModel.toggleThemeMode(Brightness.dark);
      expect(viewModel.themeMode, ThemeMode.light);
    });

    test(
      'returns sealed LaunchOutcome for allowed, rejected, and failed URIs',
      () async {
        final LaunchOutcome ok = await viewModel.openExternalLink(
          'https://makeshvineeth.github.io/portfolio/',
        );
        expect(ok, isA<LaunchSucceeded>());
        expect(gateway.openedUris.length, 1);

        final LaunchOutcome rejected = await viewModel.openExternalLink(
          'javascript:alert(1)',
        );
        expect(rejected, isA<LaunchRejected>());
        expect(gateway.openedUris.length, 1);

        gateway.shouldFail = true;
        final LaunchOutcome failed = await viewModel.openExternalLink(
          'mailto:makeshvineeth9@gmail.com',
        );
        expect(failed, isA<LaunchFailed>());
      },
    );

    test('reloadPortfolio notifies listeners', () {
      int count = 0;
      viewModel.addListener(() => count++);
      viewModel.reloadPortfolio();
      expect(count, 1);
    });
  });
}
