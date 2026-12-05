import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/repositories/curated_portfolio_repository.dart';
import 'data/services/browser_page_refresh_gateway.dart';
import 'data/services/share_plus_gateway.dart';
import 'data/services/url_launcher_gateway.dart';
import 'domain/repositories/portfolio_catalog_repository.dart';
import 'domain/services/content_share_gateway.dart';
import 'domain/services/external_link_gateway.dart';
import 'domain/services/page_refresh_gateway.dart';
import 'ui/core/theme/portfolio_theme.dart';
import 'ui/features/portfolio/view_models/portfolio_view_model.dart';
import 'ui/features/portfolio/views/portfolio_home_view.dart';

/// Root portfolio application configuring MVVM dependencies and Material 3 themes.
class PortfolioApp extends StatelessWidget {
  /// Catalog repository providing curated projects and social links.
  final PortfolioCatalogRepository repository;

  /// External link gateway handling validated outbound URI launches.
  final ExternalLinkGateway linkGateway;

  /// Optional gateway invoked when the user triggers pull-to-refresh.
  final PageRefreshGateway refreshGateway;

  /// Cross-platform gateway used to share portfolio links and resumes.
  final ContentShareGateway shareGateway;

  /// Initial theme preference applied on application startup.
  final ThemeMode initialThemeMode;

  /// Creates a [PortfolioApp].
  const new({
    this.repository = const CuratedPortfolioRepository(),
    this.linkGateway = const UrlLauncherGateway(),
    this.refreshGateway = const BrowserPageRefreshGateway(),
    this.shareGateway = const SharePlusGateway(),
    this.initialThemeMode = ThemeMode.system,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PortfolioViewModel>(
      create: (_) => PortfolioViewModel(
        repository: repository,
        linkGateway: linkGateway,
        refreshGateway: refreshGateway,
        shareGateway: shareGateway,
        initialThemeMode: initialThemeMode,
      ),
      child: Builder(
        builder: (BuildContext context) {
          final String appTitle = context.select(
            (PortfolioViewModel vm) => vm.snapshot.appTitle,
          );
          final ThemeMode themeMode = context.select(
            (PortfolioViewModel vm) => vm.themeMode,
          );

          return MaterialApp(
            title: appTitle,
            themeMode: themeMode,
            theme: PortfolioTheme.buildLightTheme(),
            darkTheme: PortfolioTheme.buildDarkTheme(),
            debugShowCheckedModeBanner: false,
            home: const PortfolioHomeView(),
          );
        },
      ),
    );
  }
}
