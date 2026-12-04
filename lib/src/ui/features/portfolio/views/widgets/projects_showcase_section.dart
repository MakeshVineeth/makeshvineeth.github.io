import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../domain/models/project_category.dart';
import '../../../../../domain/models/project_entry.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import '../../../../core/widgets/entrance_fade_slide.dart';
import '../../../../core/widgets/max_width_section.dart';
import '../../view_models/portfolio_view_model.dart';
import 'portfolio_project_card.dart';

/// Filterable, responsive showcase grid displaying curated engineering works.
class ProjectsShowcaseSection extends StatelessWidget {
  /// Creates a [ProjectsShowcaseSection].
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final ProjectCategory selectedCategory = context.select(
      (PortfolioViewModel vm) => vm.selectedCategory,
    );
    final List<ProjectEntry> visibleProjects = context.select(
      (PortfolioViewModel vm) => vm.visibleProjects,
    );

    return MaxWidthSection(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 56),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'OUR PROJECTS',
              style: PortfolioTypography.mono(
                color: colors.accent,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text(
                'Selected Applications & Open Source',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 18),
            _CategoryFilterBar(
              selectedCategory: selectedCategory,
              colors: colors,
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final int columns = switch (constraints.maxWidth) {
                  >= 1040 => 3,
                  >= 640 => 2,
                  _ => 1,
                };
                return _ResponsiveProjectsGrid(
                  projects: visibleProjects,
                  columns: columns,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryFilterBar extends StatelessWidget {
  final ProjectCategory selectedCategory;
  final PortfolioColors colors;

  const new({required this.selectedCategory, required this.colors});

  @override
  Widget build(BuildContext context) {
    final PortfolioViewModel viewModel = context.read<PortfolioViewModel>();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: ProjectCategory.values
          .map((ProjectCategory category) {
            final bool isSelected = category == selectedCategory;
            final int count = viewModel.countProjectsInCategory(category);
            return FilterChip(
              key: ValueKey<String>('filter-${category.name}'),
              selected: isSelected,
              showCheckmark: true,
              checkmarkColor: colors.badgeText,
              materialTapTargetSize: MaterialTapTargetSize.padded,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              backgroundColor: colors.surface,
              selectedColor: colors.badgeBg,
              side: BorderSide(
                color: isSelected ? colors.accent : colors.border,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
              label: Text(
                '${category.label} ($count)',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected ? colors.badgeText : colors.inkSecondary,
                ),
              ),
              onSelected: (_) => viewModel.selectCategory(category),
            );
          })
          .toList(growable: false),
    );
  }
}

class _ResponsiveProjectsGrid extends StatelessWidget {
  final List<ProjectEntry> projects;
  final int columns;

  const new({required this.projects, required this.columns});

  @override
  Widget build(BuildContext context) {
    if (columns <= 1) {
      return Column(
        children: List<Widget>.generate(projects.length, (int index) {
          final ProjectEntry project = projects[index];
          return Padding(
            padding: EdgeInsets.only(
              bottom: index == projects.length - 1 ? 0 : 16,
            ),
            child: _buildCardItem(context, project, index),
          );
        }),
      );
    }

    final int rowCount = (projects.length / columns).ceil();
    return Column(
      children: List<Widget>.generate(rowCount, (int rowIndex) {
        final int start = rowIndex * columns;
        return Padding(
          padding: EdgeInsets.only(bottom: rowIndex == rowCount - 1 ? 0 : 18),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List<Widget>.generate(columns, (int colIndex) {
                final int itemIndex = start + colIndex;
                final Widget child = itemIndex < projects.length
                    ? _buildCardItem(context, projects[itemIndex], itemIndex)
                    : const SizedBox.shrink();
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: colIndex == columns - 1 ? 0 : 18,
                    ),
                    child: child,
                  ),
                );
              }),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildCardItem(BuildContext context, ProjectEntry project, int index) {
    return EntranceFadeSlide(
      key: ValueKey<String>('entrance-${project.id}'),
      index: index,
      child: PortfolioProjectCard(
        key: ValueKey<String>('project-card-${project.id}'),
        project: project,
        onTap: () => unawaited(
          context.read<PortfolioViewModel>().openExternalLink(project.url),
        ),
      ),
    );
  }
}
