import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../controllers/portfolio_controller.dart';
import 'projects_list_view.dart';

/// Blue projects showcase band preserving the 1:2 side-by-side Row on
/// tablet/desktop (>= 600px) and stacking cleanly on narrow mobile viewports.
class ProjectsSection extends StatelessWidget {
  const ProjectsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final String sectionTitle = context.select(
      (PortfolioController controller) =>
          controller.content.projectsSectionTitle,
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool isCompact =
            constraints.maxWidth < AppConstants.mobileBreakpoint;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppConstants.sectionPadding),
          color: AppConstants.brandBlue,
          child: isCompact
              ? _CompactProjectsLayout(sectionTitle: sectionTitle)
              : _WideProjectsLayout(sectionTitle: sectionTitle),
        );
      },
    );
  }
}

class _WideProjectsLayout extends StatelessWidget {
  const _WideProjectsLayout({required this.sectionTitle});

  final String sectionTitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.sectionPadding),
            child: Center(
              child: _SectionHeading(title: sectionTitle),
            ),
          ),
        ),
        const Expanded(flex: 2, child: ProjectsListView()),
      ],
    );
  }
}

class _CompactProjectsLayout extends StatelessWidget {
  const _CompactProjectsLayout({required this.sectionTitle});

  final String sectionTitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppConstants.sectionPadding,
          ),
          child: Center(child: _SectionHeading(title: sectionTitle)),
        ),
        const Expanded(child: ProjectsListView(fullWidthCards: true)),
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: AppConstants.foregroundColor,
        fontWeight: FontWeight.bold,
        fontSize: AppConstants.sectionHeadingFontSize,
        letterSpacing: AppConstants.letterSpacing,
      ),
    );
  }
}
