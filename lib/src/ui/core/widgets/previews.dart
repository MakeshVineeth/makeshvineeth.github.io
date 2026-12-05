import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/project_category.dart';
import '../../../domain/models/project_entry.dart';
import '../../../domain/models/project_screenshot.dart';
import '../../features/portfolio/views/widgets/portfolio_project_card.dart';
import '../theme/portfolio_theme.dart';

/// Multi-brightness preview wrapper rendering components in light and dark themes.
final class PortfolioBrightnessPreview extends MultiPreview {
  /// Descriptive title shown in the Flutter Widget Previewer.
  final String name;

  /// Creates a [PortfolioBrightnessPreview].
  const new({required this.name});

  @override
  List<Preview> get previews => <Preview>[
    Preview(
      name: '$name (Light)',
      group: 'MakeshTech Portfolio',
      brightness: Brightness.light,
      theme: _lightPreviewTheme,
    ),
    Preview(
      name: '$name (Dark)',
      group: 'MakeshTech Portfolio',
      brightness: Brightness.dark,
      theme: _darkPreviewTheme,
    ),
  ];

  static PreviewThemeData _lightPreviewTheme() =>
      const _PortfolioPreviewTheme(Brightness.light);

  static PreviewThemeData _darkPreviewTheme() =>
      const _PortfolioPreviewTheme(Brightness.dark);
}

final class _PortfolioPreviewTheme extends PreviewThemeData {
  final Brightness brightness;

  const new(this.brightness);

  @override
  Widget apply(BuildContext context, Widget child) {
    final ThemeData themeData = brightness == Brightness.dark
        ? PortfolioTheme.buildDarkTheme()
        : PortfolioTheme.buildLightTheme();
    return Theme(data: themeData, child: child);
  }
}

/// Interactive widget preview of a featured [PortfolioProjectCard].
@PortfolioBrightnessPreview(name: 'Project Card')
Widget previewFeaturedProjectCard() {
  return const SizedBox(
    width: 360,
    child: Padding(
      padding: EdgeInsets.all(16),
      child: PortfolioProjectCard(
        project: ProjectEntry(
          id: 'preview-rpw',
          title: 'Calculate RPW: Line Balancing',
          summary: 'Offline assembly line balancing calculator using the Helgeson-Birnie Ranked Positional Weight (RPW) method.',
          url: 'https://play.google.com/store/apps/details?id=com.makeshtech.rpw',
          primaryCategory: ProjectCategory.engineering,
          categories: <ProjectCategory>{
            ProjectCategory.engineering,
            ProjectCategory.openSource,
          },
          tags: <String>['Flutter', 'RPW Method'],
          platformLabel: 'Play Store',
          secondaryUrl:
              'https://makeshvineeth.github.io/ranked_positional_weight_method',
          secondaryLabel: 'Web App',
          isFeatured: true,
          lastUpdatedLabel: 'Nov 24, 2026',
          lastUpdatedSortKey: 20261124,
          impactRank: 5,
          lightScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/rpw-light-01.webp',
              caption:
                  'Two-pane tablet view for inputs and balanced workstations',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/rpw-light-02.webp',
              caption: 'Offline help guide and RPW engineering definitions',
            ),
          ],
          darkScreenshots: <ProjectScreenshot>[
            ProjectScreenshot(
              assetPath: 'assets/screenshots/rpw-dark-01.webp',
              caption:
                  'High-contrast dark tablet mode with one-tap report export',
            ),
            ProjectScreenshot(
              assetPath: 'assets/screenshots/rpw-dark-02.webp',
              caption: 'RPW documentation dialog rendered in dark theme',
            ),
          ],
        ),
        onTap: _noOpTap,
        onSecondaryTap: _noOpTap,
        onPreviewTap: _noOpPreviewTap,
      ),
    ),
  );
}

void _noOpTap() {}

void _noOpPreviewTap(int _) {}
