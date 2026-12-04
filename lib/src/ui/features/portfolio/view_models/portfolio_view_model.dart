import 'package:material_ui/material_ui.dart';

import '../../../../core/diagnostics/app_diagnostics.dart';
import '../../../../core/security/url_security_policy.dart';
import '../../../../domain/models/launch_outcome.dart';
import '../../../../domain/models/portfolio_snapshot.dart';
import '../../../../domain/models/project_category.dart';
import '../../../../domain/models/project_entry.dart';
import '../../../../domain/repositories/portfolio_catalog_repository.dart';
import '../../../../domain/services/external_link_gateway.dart';

/// ViewModel managing portfolio filtering, theme mode, and outbound navigation.
class PortfolioViewModel extends ChangeNotifier {
  final PortfolioCatalogRepository _repository;
  final ExternalLinkGateway _linkGateway;

  PortfolioSnapshot _snapshot;
  ProjectCategory _selectedCategory = ProjectCategory.all;
  ThemeMode _themeMode = ThemeMode.light;

  /// Creates a [PortfolioViewModel] backed by [_repository] and [_linkGateway].
  PortfolioViewModel({
    required this._repository,
    required this._linkGateway,
    ThemeMode initialThemeMode = ThemeMode.light,
  }) : _themeMode = initialThemeMode,
       _snapshot = _repository.loadPortfolio();

  /// Current immutable portfolio snapshot.
  PortfolioSnapshot get snapshot => _snapshot;

  /// Currently active project filter category.
  ProjectCategory get selectedCategory => _selectedCategory;

  /// Active theme mode (`light` or `dark`).
  ThemeMode get themeMode => _themeMode;

  /// Projects matching [selectedCategory].
  List<ProjectEntry> get visibleProjects {
    if (_selectedCategory == ProjectCategory.all) {
      return _snapshot.projects;
    }
    return _snapshot.projects
        .where((ProjectEntry entry) => entry.category == _selectedCategory)
        .toList(growable: false);
  }

  /// Returns the number of projects belonging to [category].
  int countProjectsInCategory(ProjectCategory category) {
    if (category == ProjectCategory.all) {
      return _snapshot.projects.length;
    }
    return _snapshot.projects
        .where((ProjectEntry entry) => entry.category == category)
        .length;
  }

  /// Updates the active project filter to [category] and notifies listeners.
  void selectCategory(ProjectCategory category) {
    if (_selectedCategory == category) {
      return;
    }
    _selectedCategory = category;
    notifyListeners();
  }

  /// Toggles between light and dark themes based on [effectiveBrightness].
  void toggleThemeMode(Brightness effectiveBrightness) {
    _themeMode = effectiveBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    notifyListeners();
  }

  /// Reloads the portfolio snapshot from the repository.
  void reloadPortfolio() {
    _snapshot = _repository.loadPortfolio();
    notifyListeners();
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
}
