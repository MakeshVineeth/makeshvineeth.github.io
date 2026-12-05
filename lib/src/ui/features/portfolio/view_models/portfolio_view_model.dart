import 'package:material_ui/material_ui.dart';

import '../../../../core/diagnostics/app_diagnostics.dart';
import '../../../../core/security/url_security_policy.dart';
import '../../../../domain/models/career_milestone.dart';
import '../../../../domain/models/certification_entry.dart';
import '../../../../domain/models/launch_outcome.dart';
import '../../../../domain/models/org_achievement.dart';
import '../../../../domain/models/portfolio_section_tab.dart';
import '../../../../domain/models/portfolio_snapshot.dart';
import '../../../../domain/models/project_category.dart';
import '../../../../domain/models/project_entry.dart';
import '../../../../domain/models/project_sort_mode.dart';
import '../../../../domain/models/release_metadata.dart';
import '../../../../domain/models/share_outcome.dart';
import '../../../../domain/models/skill_category_group.dart';
import '../../../../domain/repositories/portfolio_catalog_repository.dart';
import '../../../../domain/services/content_share_gateway.dart';
import '../../../../domain/services/external_link_gateway.dart';
import '../../../../domain/services/fuzzy_search_engine.dart';
import '../../../../domain/services/highlighted_text_parser.dart';
import '../../../../domain/services/page_refresh_gateway.dart';

/// ViewModel managing filtering, sorting, fuzzy search, theme, and links.
class PortfolioViewModel extends ChangeNotifier {
  final PortfolioCatalogRepository _repository;
  final ExternalLinkGateway _linkGateway;
  final PageRefreshGateway? _refreshGateway;
  final ContentShareGateway? _shareGateway;

  PortfolioSnapshot _snapshot;
  PortfolioSectionTab _activeTab = PortfolioSectionTab.projects;
  ProjectCategory _selectedCategory = ProjectCategory.all;
  ProjectSortMode _sortMode = ProjectSortMode.lastUpdated;
  String _searchQuery = '';
  ThemeMode _themeMode;

  /// Creates a [PortfolioViewModel] backed by [_repository] and [_linkGateway].
  PortfolioViewModel({
    required this._repository,
    required this._linkGateway,
    this._refreshGateway,
    this._shareGateway,
    ThemeMode initialThemeMode = ThemeMode.system,
  }) : _themeMode = initialThemeMode,
       _snapshot = _repository.loadPortfolio();

  /// Current immutable portfolio snapshot.
  PortfolioSnapshot get snapshot => _snapshot;

  /// Active primary portfolio section tab.
  PortfolioSectionTab get activeTab => _activeTab;

  /// Currently active project filter category.
  ProjectCategory get selectedCategory => _selectedCategory;

  /// Active sort strategy applied to visible project cards.
  ProjectSortMode get sortMode => _sortMode;

  /// Active fuzzy search text entered by the visitor.
  String get searchQuery => _searchQuery;

  /// Whether a non-blank fuzzy search filter is currently applied.
  bool get hasSearchQuery => _searchQuery.trim().isNotEmpty;

  /// Active theme mode (`system`, `light`, or `dark`).
  ThemeMode get themeMode => _themeMode;

  /// Projects matching [selectedCategory] ordered by [searchQuery] or [sortMode].
  List<ProjectEntry> get visibleProjects {
    final List<ProjectEntry> scoped = _selectedCategory == ProjectCategory.all
        ? _snapshot.projects
        : _snapshot.projects
              .where(
                (ProjectEntry entry) =>
                    entry.matchesCategory(_selectedCategory),
              )
              .toList(growable: false);
    if (hasSearchQuery) {
      return FuzzySearchEngine.filterAndRank<ProjectEntry>(
        query: _searchQuery,
        items: scoped,
        fieldExtractor: _projectFields,
      );
    }
    return _sortProjects(scoped);
  }

  List<ProjectEntry> _sortProjects(List<ProjectEntry> items) {
    final List<ProjectEntry> sorted = List<ProjectEntry>.of(items);
    sorted.sort((ProjectEntry a, ProjectEntry b) {
      if (_sortMode == ProjectSortMode.lastUpdated) {
        final int dateCmp = b.lastUpdatedSortKey.compareTo(
          a.lastUpdatedSortKey,
        );
        return dateCmp != 0 ? dateCmp : a.impactRank.compareTo(b.impactRank);
      }
      final int impactCmp = a.impactRank.compareTo(b.impactRank);
      return impactCmp != 0
          ? impactCmp
          : b.lastUpdatedSortKey.compareTo(a.lastUpdatedSortKey);
    });
    return sorted;
  }

  /// Career and academic milestones matching [searchQuery].
  List<CareerMilestone> get visibleMilestones {
    return FuzzySearchEngine.filterAndRank<CareerMilestone>(
      query: _searchQuery,
      items: _snapshot.careerMilestones,
      fieldExtractor: _milestoneFields,
    );
  }

  /// Organizational achievements matching [searchQuery].
  List<OrgAchievement> get visibleAchievements {
    return FuzzySearchEngine.filterAndRank<OrgAchievement>(
      query: _searchQuery,
      items: _snapshot.orgAchievements,
      fieldExtractor: _achievementFields,
    );
  }

  /// Skill categories matching [searchQuery].
  List<SkillCategoryGroup> get visibleSkillCategories {
    return FuzzySearchEngine.filterAndRank<SkillCategoryGroup>(
      query: _searchQuery,
      items: _snapshot.skillCategories,
      fieldExtractor: _skillCategoryFields,
    );
  }

  /// Verified certifications matching [searchQuery].
  List<CertificationEntry> get visibleCertifications {
    return FuzzySearchEngine.filterAndRank<CertificationEntry>(
      query: _searchQuery,
      items: _snapshot.certifications,
      fieldExtractor: _certificationFields,
    );
  }

  /// Returns total fuzzy search matches belonging to [tab].
  int searchMatchCountForTab(PortfolioSectionTab tab) {
    return switch (tab) {
      PortfolioSectionTab.projects => visibleProjects.length,
      PortfolioSectionTab.experience =>
        visibleMilestones.length + visibleAchievements.length,
      PortfolioSectionTab.skills =>
        visibleSkillCategories.length + visibleCertifications.length,
    };
  }

  /// Returns the number of projects belonging to [category].
  int countProjectsInCategory(ProjectCategory category) {
    if (category == ProjectCategory.all) {
      return _snapshot.projects.length;
    }
    return _snapshot.projects
        .where((ProjectEntry entry) => entry.matchesCategory(category))
        .length;
  }

  /// Switches the active primary section tab to [tab] and notifies listeners.
  void selectTab(PortfolioSectionTab tab) {
    if (_activeTab == tab) {
      return;
    }
    _activeTab = tab;
    notifyListeners();
  }

  /// Resets active tab, filter, and search query back to portfolio home.
  void resetToHome() {
    if (_activeTab == PortfolioSectionTab.projects &&
        _selectedCategory == ProjectCategory.all &&
        _searchQuery.isEmpty) {
      return;
    }
    _activeTab = PortfolioSectionTab.projects;
    _selectedCategory = ProjectCategory.all;
    _searchQuery = '';
    notifyListeners();
  }

  /// Updates the active project filter to [category] and notifies listeners.
  void selectCategory(ProjectCategory category) {
    if (_selectedCategory == category) {
      return;
    }
    _selectedCategory = category;
    notifyListeners();
  }

  /// Updates the active project [sortMode] and notifies listeners.
  void setSortMode(ProjectSortMode mode) {
    if (_sortMode == mode) {
      return;
    }
    _sortMode = mode;
    notifyListeners();
  }

  /// Updates the active fuzzy [searchQuery] and notifies listeners.
  void setSearchQuery(String query) {
    if (_searchQuery == query) {
      return;
    }
    _searchQuery = query;
    notifyListeners();
  }

  /// Clears the active search query if non-empty.
  void clearSearchQuery() {
    setSearchQuery('');
  }

  /// Updates the active [ThemeMode] to [mode] and notifies listeners.
  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) {
      return;
    }
    _themeMode = mode;
    notifyListeners();
  }

  /// Cycles through system, light, and dark theme modes in order.
  void cycleThemeMode() {
    _themeMode = switch (_themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    notifyListeners();
  }

  /// Reloads the portfolio snapshot and triggers any configured page refresh.
  Future<void> refreshPortfolio() async {
    _snapshot = _repository.loadPortfolio();
    notifyListeners();
    if (_refreshGateway != null) {
      await _refreshGateway.refreshPage();
    }
  }

  /// Validates [rawUrl] against [UrlSecurityPolicy] and opens it externally.
  Future<LaunchOutcome> openExternalLink(String rawUrl) async {
    final Uri? parsedUri = UrlSecurityPolicy.parseAllowedUri(rawUrl);
    if (parsedUri == null) {
      AppDiagnostics.logWarning('Rejected disallowed or malformed URL.');
      return LaunchRejected(rawUrl);
    }

    final LaunchOutcome outcome = await _linkGateway.openExternalUri(parsedUri);
    switch (outcome) {
      case LaunchSucceeded(:final Uri uri):
        AppDiagnostics.logDebug('Opened external link: ${uri.host}');
      case LaunchRejected(:final String rawUrl):
        AppDiagnostics.logWarning('Gateway rejected URL: $rawUrl');
      case LaunchFailed(:final String reason):
        AppDiagnostics.logWarning('Gateway launch failed: $reason');
    }
    return outcome;
  }

  /// Shares the public portfolio website link via [ContentShareGateway].
  Future<ShareOutcome> sharePortfolio() {
    final ReleaseMetadata meta = _snapshot.releaseMetadata;
    return _shareValidatedPayload(
      SharePayload(
        title: '${_snapshot.appTitle} — ${_snapshot.engineerName}',
        subject: '${_snapshot.engineerName} — Software Engineering Portfolio',
        text:
            'Explore ${_snapshot.engineerName}\'s engineering portfolio, FinTech impact, and production Flutter apps:',
        url: meta.portfolioUrl,
      ),
    );
  }

  /// Shares the latest public PDF resume link via [ContentShareGateway].
  Future<ShareOutcome> shareResume() {
    final ReleaseMetadata meta = _snapshot.releaseMetadata;
    return _shareValidatedPayload(
      SharePayload(
        title: '${_snapshot.engineerName} — Resume (PDF)',
        subject:
            '${_snapshot.engineerName} — Resume (${meta.resumeUpdatedLabel})',
        text:
            'View or download ${_snapshot.engineerName}\'s latest resume PDF:',
        url: meta.resumeViewUrl,
      ),
    );
  }

  Future<ShareOutcome> _shareValidatedPayload(SharePayload payload) async {
    final Uri? parsedUri = UrlSecurityPolicy.parseAllowedUri(payload.url);
    if (parsedUri == null) {
      AppDiagnostics.logWarning('Rejected disallowed share URL.');
      return const ShareFailed('Disallowed or malformed share URL.');
    }
    if (_shareGateway == null) {
      return const ShareFailed('Share gateway unavailable.');
    }
    final ShareOutcome outcome = await _shareGateway.shareContent(payload);
    switch (outcome) {
      case ShareCompleted():
        AppDiagnostics.logDebug('Shared link: ${parsedUri.host}');
      case ShareCopiedFallback():
        AppDiagnostics.logDebug('Copied fallback link: ${parsedUri.host}');
      case ShareDismissed():
        AppDiagnostics.logDebug('Share sheet dismissed.');
      case ShareFailed(:final String reason):
        AppDiagnostics.logWarning('Share failed: $reason');
    }
    return outcome;
  }

  static List<String> _projectFields(ProjectEntry project) => <String>[
    project.title,
    ...project.tags,
    project.platformLabel,
    project.lastUpdatedLabel,
    project.summary,
  ];

  static List<String> _milestoneFields(CareerMilestone milestone) => <String>[
    milestone.roleTitle,
    milestone.organization,
    if (milestone.officialTitle != null) milestone.officialTitle!,
    milestone.periodLabel,
    milestone.summary,
    for (final String bullet in milestone.highlights)
      HighlightedTextParser.stripMarkers(bullet),
  ];

  static List<String> _achievementFields(OrgAchievement achievement) =>
      <String>[
        achievement.title,
        achievement.metric,
        achievement.categoryTag,
        achievement.organization,
        HighlightedTextParser.stripMarkers(achievement.impact),
      ];

  static List<String> _skillCategoryFields(SkillCategoryGroup group) =>
      <String>[group.title, ...group.skills, group.subtitle];

  static List<String> _certificationFields(CertificationEntry cert) => <String>[
    cert.title,
    cert.issuer,
    if (cert.issuedDate != null) cert.issuedDate!,
  ];
}
