import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/portfolio/data/repositories/static_portfolio_repository.dart';
import 'features/portfolio/data/services/url_launcher_service.dart';
import 'features/portfolio/domain/repositories/portfolio_repository.dart';
import 'features/portfolio/domain/services/external_link_launcher.dart';
import 'features/portfolio/presentation/controllers/portfolio_controller.dart';
import 'features/portfolio/presentation/screens/home_screen.dart';

/// Root widget configuring dependency injection, theme, and portfolio home.
class PortfolioApp extends StatelessWidget {
  const PortfolioApp({
    this.repository = const StaticPortfolioRepository(),
    this.linkLauncher = const UrlLauncherService(),
    super.key,
  });

  final PortfolioRepository repository;
  final ExternalLinkLauncher linkLauncher;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<PortfolioController>(
      create: (_) => PortfolioController(
        repository: repository,
        linkLauncher: linkLauncher,
      ),
      child: MaterialApp(
        title: AppConstants.appTitle,
        themeMode: ThemeMode.light,
        theme: AppTheme.light(),
        debugShowCheckedModeBanner: false,
        home: const HomeScreen(),
      ),
    );
  }
}
