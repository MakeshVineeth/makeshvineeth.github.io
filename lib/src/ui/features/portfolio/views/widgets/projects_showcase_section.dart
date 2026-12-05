import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../domain/models/project_category.dart';
import '../../../../../domain/models/project_entry.dart';
import '../../../../../domain/models/project_sort_mode.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import '../../../../core/widgets/max_width_section.dart';
import '../../view_models/portfolio_view_model.dart';
import 'portfolio_project_card.dart';
import 'project_screenshot_gallery_dialog.dart';

/// Header and category filter chips positioned above [ProjectsShowcaseSliver].
class ProjectsShowcaseHeader extends StatelessWidget {
  /// Creates a [ProjectsShowcaseHeader].
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final PortfolioTextStyles monoStyles = PortfolioTextStyles.of(context);
    final ProjectCategory selectedCategory = context.select(
      (PortfolioViewModel vm) => vm.selectedCategory,
    );
    final ProjectSortMode sortMode = context.select(
      (PortfolioViewModel vm) => vm.sortMode,
    );

    return MaxWidthSection(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Our projects', style: monoStyles.monoKicker),
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text(
                'Production Google Play & Open-Source releases',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                _CategoryFilterBar(
                  selectedCategory: selectedCategory,
                  colors: colors,
                ),
                _SortOrderBar(sortMode: sortMode, colors: colors),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Lazy sliver grid/list displaying visible [ProjectEntry] cards.
class ProjectsShowcaseSliver extends StatelessWidget {
  /// Creates a [ProjectsShowcaseSliver].
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final List<ProjectEntry> projects = context.select(
      (PortfolioViewModel vm) => vm.visibleProjects,
    );
    final double textScale = MediaQuery.textScalerOf(context)
        .scale(1.0)
        .clamp(1.0, 1.8);

    if (projects.isEmpty) {
      return const SliverToBoxAdapter(child: _EmptyProjectsSearchState());
    }

    return SliverLayoutBuilder(
      builder: (BuildContext context, SliverConstraints constraints) {
        final double width = constraints.crossAxisExtent;
        final double basePadding = switch (width) {
          < 600 => 20.0,
          < 1024 => 32.0,
          _ => 48.0,
        };
        const double maxContentWidth = MaxWidthSection.defaultMaxWidth;
        final double sidePadding = width > maxContentWidth
            ? ((width - maxContentWidth) / 2) + basePadding
            : basePadding;
        final double contentWidth = width - (sidePadding * 2);

        final int columns = switch (contentWidth) {
          >= 960 => 3,
          >= 580 => 2,
          _ => 1,
        };

        if (columns == 1) {
          return SliverPadding(
            padding: EdgeInsets.fromLTRB(sidePadding, 0, sidePadding, 56),
            sliver: SliverList.builder(
              itemCount: projects.length,
              addAutomaticKeepAlives: false,
              itemBuilder: (BuildContext context, int index) {
                final ProjectEntry project = projects[index];
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == projects.length - 1 ? 0 : 16,
                  ),
                  child: _buildCard(context, project, boundedHeight: false),
                );
              },
            ),
          );
        }

        final bool isDark = Theme.of(context).brightness == Brightness.dark;
        final bool anyVisibleHasScreenshots = projects.any(
          (ProjectEntry p) => p.hasScreenshotsForBrightness(isDark: isDark),
        );
        final double baseExtent = (358.0 * textScale).clamp(358.0, 590.0);
        final double cellExtent = anyVisibleHasScreenshots
            ? 172.0 + baseExtent
            : baseExtent;

        return SliverPadding(
          padding: EdgeInsets.fromLTRB(sidePadding, 0, sidePadding, 56),
          sliver: SliverGrid.builder(
            itemCount: projects.length,
            addAutomaticKeepAlives: false,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: 18,
              crossAxisSpacing: 18,
              mainAxisExtent: cellExtent,
            ),
            itemBuilder: (BuildContext context, int index) {
              return _buildCard(
                context,
                projects[index],
                boundedHeight: true,
                isDark: isDark,
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildCard(
    BuildContext context,
    ProjectEntry project, {
    required bool boundedHeight,
    bool? isDark,
  }) {
    final PortfolioViewModel viewModel = context.read<PortfolioViewModel>();
    final bool effectiveDark =
        isDark ?? (Theme.of(context).brightness == Brightness.dark);
    final bool hasScreenshots = project.hasScreenshotsForBrightness(
      isDark: effectiveDark,
    );

    return PortfolioProjectCard(
      key: ValueKey<String>('project-card-${project.id}'),
      project: project,
      boundedHeight: boundedHeight,
      onTap: () => unawaited(viewModel.openExternalLink(project.url)),
      onSecondaryTap: project.hasSecondaryLink
          ? () => unawaited(viewModel.openExternalLink(project.secondaryUrl!))
          : null,
      onPreviewTap: hasScreenshots
          ? (int initialIndex) => unawaited(
              ProjectScreenshotGalleryDialog.show(
                context,
                project: project,
                initialIndex: initialIndex,
                onOpenProject: () =>
                    unawaited(viewModel.openExternalLink(project.url)),
              ),
            )
          : null,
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

class _SortOrderBar extends StatelessWidget {
  final ProjectSortMode sortMode;
  final PortfolioColors colors;

  const new({required this.sortMode, required this.colors});

  @override
  Widget build(BuildContext context) {
    final PortfolioViewModel viewModel = context.read<PortfolioViewModel>();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Text(
          'Sort:',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: colors.inkSecondary, fontSize: 13),
        ),
        for (final ProjectSortMode mode in ProjectSortMode.values)
          ChoiceChip(
            key: ValueKey<String>('sort-${mode.name}'),
            selected: mode == sortMode,
            materialTapTargetSize: MaterialTapTargetSize.padded,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            backgroundColor: colors.surface,
            selectedColor: colors.badgeBg,
            side: BorderSide(
              color: mode == sortMode ? colors.accent : colors.border,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
            label: Text(
              mode.label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontSize: 13,
                fontWeight: mode == sortMode
                    ? FontWeight.w700
                    : FontWeight.w600,
                color: mode == sortMode
                    ? colors.badgeText
                    : colors.inkSecondary,
              ),
            ),
            onSelected: (_) => viewModel.setSortMode(mode),
          ),
      ],
    );
  }
}

class _EmptyProjectsSearchState extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final PortfolioViewModel viewModel = context.read<PortfolioViewModel>();

    return MaxWidthSection(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 56),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'No matching projects in this view.',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: colors.inkPrimary),
              ),
              const SizedBox(height: 6),
              Text(
                'Try clearing your search or switching category filters.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: viewModel.clearSearchQuery,
                icon: const Icon(Icons.close_rounded, size: 16),
                label: const Text('Clear search'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
