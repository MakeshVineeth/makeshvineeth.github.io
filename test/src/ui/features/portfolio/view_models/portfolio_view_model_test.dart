import 'package:flutter_test/flutter_test.dart';
import 'package:makesh_gitpage/src/data/repositories/curated_portfolio_repository.dart';
import 'package:makesh_gitpage/src/domain/models/experience_view_mode.dart';
import 'package:makesh_gitpage/src/domain/models/launch_outcome.dart';
import 'package:makesh_gitpage/src/domain/models/portfolio_section_tab.dart';
import 'package:makesh_gitpage/src/domain/models/project_category.dart';
import 'package:makesh_gitpage/src/domain/models/project_entry.dart';
import 'package:makesh_gitpage/src/domain/models/project_sort_mode.dart';
import 'package:makesh_gitpage/src/domain/models/share_outcome.dart';
import 'package:makesh_gitpage/src/domain/models/user_preferences.dart';
import 'package:makesh_gitpage/src/domain/services/content_share_gateway.dart';
import 'package:makesh_gitpage/src/domain/services/external_link_gateway.dart';
import 'package:makesh_gitpage/src/domain/services/page_refresh_gateway.dart';
import 'package:makesh_gitpage/src/domain/services/user_preferences_store.dart';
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

class _FakePageRefreshGateway implements PageRefreshGateway {
  int callCount = 0;

  @override
  Future<void> refreshPage() async {
    callCount++;
  }
}

class _FakeContentShareGateway implements ContentShareGateway {
  final List<SharePayload> sharedPayloads = <SharePayload>[];
  ShareOutcome nextOutcome = const ShareCompleted();

  @override
  Future<ShareOutcome> shareContent(SharePayload payload) async {
    sharedPayloads.add(payload);
    return nextOutcome;
  }
}

class _InMemoryPreferencesStore implements UserPreferencesStore {
  UserPreferencesSnapshot stored = const UserPreferencesSnapshot();

  @override
  UserPreferencesSnapshot load() => stored;

  @override
  void save(UserPreferencesSnapshot preferences) {
    stored = preferences;
  }
}

void main() {
  group('PortfolioViewModel', () {
    late _FakeExternalLinkGateway gateway;
    late _FakePageRefreshGateway refreshGateway;
    late _FakeContentShareGateway shareGateway;
    late PortfolioViewModel viewModel;

    setUp(() {
      gateway = _FakeExternalLinkGateway();
      refreshGateway = _FakePageRefreshGateway();
      shareGateway = _FakeContentShareGateway();
      viewModel = PortfolioViewModel(
        repository: const CuratedPortfolioRepository(),
        linkGateway: gateway,
        refreshGateway: refreshGateway,
        shareGateway: shareGateway,
      );
    });

    tearDown(() => viewModel.dispose());

    test('filters projects accurately across all 4 categories', () {
      expect(viewModel.selectedCategory, ProjectCategory.all);
      expect(viewModel.visibleProjects.length, 7);
      expect(viewModel.countProjectsInCategory(ProjectCategory.all), 7);
      expect(viewModel.countProjectsInCategory(ProjectCategory.engineering), 3);
      expect(viewModel.countProjectsInCategory(ProjectCategory.utilities), 4);
      expect(viewModel.countProjectsInCategory(ProjectCategory.openSource), 6);

      viewModel.selectCategory(ProjectCategory.engineering);
      expect(viewModel.visibleProjects.length, 3);
      expect(
        viewModel.visibleProjects.every(
          (ProjectEntry p) => p.matchesCategory(ProjectCategory.engineering),
        ),
        isTrue,
      );

      viewModel.selectCategory(ProjectCategory.utilities);
      expect(viewModel.visibleProjects.length, 4);
    });

    test('switches across Projects, Experience, and Skills tabs', () {
      expect(viewModel.activeTab, PortfolioSectionTab.projects);
      viewModel.selectTab(PortfolioSectionTab.experience);
      expect(viewModel.activeTab, PortfolioSectionTab.experience);
      viewModel.selectTab(PortfolioSectionTab.skills);
      expect(viewModel.activeTab, PortfolioSectionTab.skills);
      viewModel.selectTab(PortfolioSectionTab.projects);
      expect(viewModel.activeTab, PortfolioSectionTab.projects);
    });

    test('defaults to system theme mode and switches across system, light, and dark', () {
      expect(viewModel.themeMode, ThemeMode.system);
      viewModel.setThemeMode(ThemeMode.dark);
      expect(viewModel.themeMode, ThemeMode.dark);
      viewModel.setThemeMode(ThemeMode.light);
      expect(viewModel.themeMode, ThemeMode.light);
      viewModel.setThemeMode(ThemeMode.system);
      expect(viewModel.themeMode, ThemeMode.system);

      viewModel.cycleThemeMode();
      expect(viewModel.themeMode, ThemeMode.light);
      viewModel.cycleThemeMode();
      expect(viewModel.themeMode, ThemeMode.dark);
      viewModel.cycleThemeMode();
      expect(viewModel.themeMode, ThemeMode.system);
    });

    test(
      'returns sealed LaunchOutcome for allowed, rejected, and failed URIs',
      () async {
        final LaunchOutcome ok = await viewModel.openExternalLink(
          'https://play.google.com/store/apps/details?id=com.makeshtech.survey_contour_generator',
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

    test('filters projects, career, and skills using fuzzy search', () {
      expect(viewModel.hasSearchQuery, isFalse);
      viewModel.setSearchQuery('contor');
      expect(viewModel.hasSearchQuery, isTrue);
      expect(viewModel.visibleProjects.length, 1);
      expect(viewModel.visibleProjects.first.id, 'contourgen');

      viewModel.setSearchQuery('a2ui');
      expect(
        viewModel.searchMatchCountForTab(PortfolioSectionTab.skills),
        greaterThan(0),
      );
      expect(viewModel.visibleSkillCategories.first.id, 'ai-native-dev');

      viewModel.setSearchQuery('senior associate');
      expect(
        viewModel.visibleMilestones.any((m) => m.id == 'saxo-senior-associate'),
        isTrue,
      );

      viewModel.clearSearchQuery();
      expect(viewModel.hasSearchQuery, isFalse);
      expect(viewModel.visibleProjects.length, 7);
    });

    test(
      'sorts projects by latest update and impact, and resets home state',
      () {
        expect(viewModel.sortMode, ProjectSortMode.lastUpdated);
        expect(viewModel.visibleProjects.first.id, 'sccl-logging');
        expect(viewModel.visibleProjects.last.id, 'fluent-pad');

        viewModel.setSortMode(ProjectSortMode.impact);
        expect(viewModel.sortMode, ProjectSortMode.impact);
        expect(viewModel.visibleProjects.first.id, 'contourgen');

        viewModel.selectTab(PortfolioSectionTab.skills);
        viewModel.selectCategory(ProjectCategory.utilities);
        viewModel.setSearchQuery('flutter');
        viewModel.resetToHome();

        expect(viewModel.activeTab, PortfolioSectionTab.projects);
        expect(viewModel.selectedCategory, ProjectCategory.all);
        expect(viewModel.searchQuery, isEmpty);
      },
    );

    test(
      'refreshPortfolio notifies listeners and invokes PageRefreshGateway',
      () async {
        int count = 0;
        viewModel.addListener(() => count++);
        await viewModel.refreshPortfolio();
        expect(count, 1);
        expect(refreshGateway.callCount, 1);
      },
    );

    test(
      'sharePortfolio and shareResume validate URLs and delegate payloads',
      () async {
        final ShareOutcome portfolioOutcome = await viewModel.sharePortfolio();
        expect(portfolioOutcome, isA<ShareCompleted>());
        expect(
          shareGateway.sharedPayloads.last.url,
          'https://makeshvineeth.github.io/',
        );

        shareGateway.nextOutcome = const ShareCopiedFallback(
          'https://drive.google.com/file/d/1Si49D9aR2pH8hxyOLL2Ic5-xGac5wHsq/view?usp=drivesdk',
        );
        final ShareOutcome resumeOutcome = await viewModel.shareResume();
        expect(resumeOutcome, isA<ShareCopiedFallback>());
        expect(
          shareGateway.sharedPayloads.last.url,
          'https://drive.google.com/file/d/1Si49D9aR2pH8hxyOLL2Ic5-xGac5wHsq/view?usp=drivesdk',
        );
      },
    );

    test('switches Experience sub-views and filters organizational achievements dynamically', () {
      expect(viewModel.experienceViewMode, ExperienceViewMode.timeline);
      expect(viewModel.achievementOrganizations, <String>['Saxo Bank']);
      expect(viewModel.countAchievementsForOrganization('Saxo Bank'), 9);
      expect(viewModel.countAchievementsForOrganization('Unknown Co'), 0);

      viewModel.selectExperienceViewMode(ExperienceViewMode.impact);
      expect(viewModel.experienceViewMode, ExperienceViewMode.impact);
      expect(viewModel.visibleAchievements.length, 9);

      viewModel.selectAchievementOrganization('Saxo Bank');
      expect(viewModel.selectedAchievementOrg, 'Saxo Bank');
      expect(viewModel.visibleAchievements.length, 9);

      viewModel.selectExperienceViewMode(ExperienceViewMode.timeline);
      viewModel.openOrganizationImpact('Saxo Bank');
      expect(viewModel.experienceViewMode, ExperienceViewMode.impact);
      expect(viewModel.selectedAchievementOrg, 'Saxo Bank');

      viewModel.resetToHome();
      expect(viewModel.experienceViewMode, ExperienceViewMode.timeline);
      expect(viewModel.selectedAchievementOrg, isNull);
    });

    test(
      'persists theme, active tab, and recent search queries across sessions',
      () {
        final _InMemoryPreferencesStore store = _InMemoryPreferencesStore();
        final PortfolioViewModel first = PortfolioViewModel(
          repository: const CuratedPortfolioRepository(),
          linkGateway: gateway,
          preferencesStore: store,
        );
        first.setThemeMode(ThemeMode.dark);
        first.selectTab(PortfolioSectionTab.quickFacts);
        first.recordRecentSearch('Hyderabad');
        first.recordRecentSearch('Databricks');
        first.dispose();

        final PortfolioViewModel restored = PortfolioViewModel(
          repository: const CuratedPortfolioRepository(),
          linkGateway: gateway,
          preferencesStore: store,
        );
        addTearDown(restored.dispose);

        expect(restored.themeMode, ThemeMode.dark);
        expect(restored.activeTab, PortfolioSectionTab.quickFacts);
        expect(restored.recentSearches, <String>['Databricks', 'Hyderabad']);

        restored.setSearchQuery('Hyderabad');
        expect(
          restored.searchMatchCountForTab(PortfolioSectionTab.quickFacts),
          greaterThan(0),
        );
        restored.removeRecentSearch('Hyderabad');
        expect(restored.recentSearches, <String>['Databricks']);
      },
    );
  });
}
