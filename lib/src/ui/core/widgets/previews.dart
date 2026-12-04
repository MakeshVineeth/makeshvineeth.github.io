import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/project_category.dart';
import '../../../domain/models/project_entry.dart';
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
          id: 'preview-portfolio',
          title: 'PORTFOLIO',
          summary: 'Portfolio made using Flutter. Supports both Dark and Light Modes.',
          url: 'https://makeshvineeth.github.io/portfolio/',
          category: ProjectCategory.webApps,
          tags: <String>['Flutter Web', 'Theming'],
          platformLabel: 'Web App',
          isFeatured: true,
        ),
        onTap: _noOpTap,
      ),
    ),
  );
}

void _noOpTap() {}
