import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../domain/models/org_achievement.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import '../../../../core/widgets/highlighted_text.dart';
import '../../../../core/widgets/max_width_section.dart';
import '../../view_models/portfolio_view_model.dart';

/// Section showcasing quantified organization-specific engineering achievements.
class OrgAchievementsSection extends StatelessWidget {
  /// When true, omits outer section max-width framing for embedded tabs.
  final bool embedded;

  /// Creates an [OrgAchievementsSection].
  const new({this.embedded = false, super.key});

  String _chipKeyForOrg(String organization) {
    final String slug = organization
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return 'impact-org-$slug';
  }

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final PortfolioTextStyles monoStyles = PortfolioTextStyles.of(context);
    final PortfolioViewModel viewModel = context.read<PortfolioViewModel>();
    final List<OrgAchievement> achievements = context.select(
      (PortfolioViewModel vm) => vm.visibleAchievements,
    );
    final String? selectedOrg = context.select(
      (PortfolioViewModel vm) => vm.selectedAchievementOrg,
    );
    final bool hasSearchQuery = context.select(
      (PortfolioViewModel vm) => vm.hasSearchQuery,
    );
    final int totalCount = context.select(
      (PortfolioViewModel vm) => vm.snapshot.orgAchievements.length,
    );
    final List<String> organizations = viewModel.achievementOrganizations;

    if (achievements.isEmpty && !embedded) {
      return const SizedBox.shrink();
    }

    final String kicker = selectedOrg == null
        ? 'Org-specific achievements · All companies'
        : 'Org-specific achievements · $selectedOrg';

    final Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(kicker, style: monoStyles.monoKicker),
        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: Text(
            'Production impact & engineering outcomes',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        if (!hasSearchQuery && organizations.isNotEmpty) ...<Widget>[
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              _OrgFilterChip(
                key: const ValueKey<String>('impact-org-all'),
                label: 'All ($totalCount)',
                isSelected: selectedOrg == null,
                colors: colors,
                styles: monoStyles,
                onTap: () => viewModel.selectAchievementOrganization(null),
              ),
              for (final String org in organizations)
                _OrgFilterChip(
                  key: ValueKey<String>(_chipKeyForOrg(org)),
                  label:
                      '$org (${viewModel.countAchievementsForOrganization(org)})',
                  isSelected: selectedOrg == org,
                  colors: colors,
                  styles: monoStyles,
                  onTap: () => viewModel.selectAchievementOrganization(org),
                ),
            ],
          ),
        ],
        const SizedBox(height: 20),
        if (achievements.isEmpty)
          _EmptyAchievementsNotice(colors: colors)
        else
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double maxWidth = constraints.maxWidth;
              final int columns = switch (maxWidth) {
                >= 920 => 3,
                >= 580 => 2,
                _ => 1,
              };
              const double spacing = 16;
              final double cardWidth =
                  (maxWidth - (spacing * (columns - 1))) / columns;
              final bool showOrgBadge =
                  organizations.length > 1 && selectedOrg == null;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: achievements
                    .map(
                      (OrgAchievement item) => SizedBox(
                        width: cardWidth,
                        child: _AchievementCard(
                          achievement: item,
                          showOrgBadge: showOrgBadge,
                          colors: colors,
                          monoStyles: monoStyles,
                        ),
                      ),
                    )
                    .toList(growable: false),
              );
            },
          ),
      ],
    );

    if (embedded) {
      return content;
    }

    return MaxWidthSection(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 56),
        child: content,
      ),
    );
  }
}

class _OrgFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;
  final VoidCallback onTap;

  const new({
    required this.label,
    required this.isSelected,
    required this.colors,
    required this.styles,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: isSelected ? colors.badgeText : colors.inkPrimary,
        backgroundColor: isSelected ? colors.badgeBg : colors.surface,
        side: BorderSide(
          color: isSelected
              ? colors.accent.withValues(alpha: 0.45)
              : colors.border,
          width: isSelected ? 1.5 : 1,
        ),
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: const StadiumBorder(),
        textStyle: styles.monoTag.copyWith(
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
        ),
      ),
      child: Text(label),
    );
  }
}

class _EmptyAchievementsNotice extends StatelessWidget {
  final PortfolioColors colors;

  const new({required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
      ),
      child: Text(
        'No organizational outcomes matched your current filter.',
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  final OrgAchievement achievement;
  final bool showOrgBadge;
  final PortfolioColors colors;
  final PortfolioTextStyles monoStyles;

  const new({
    required this.achievement,
    required this.showOrgBadge,
    required this.colors,
    required this.monoStyles,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: DecoratedBox(
        key: ValueKey<String>('achievement-${achievement.id}'),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    achievement.metric,
                    style: monoStyles.monoMetric.copyWith(
                      color: colors.accent,
                      fontSize: 17,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.badgeBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      achievement.categoryTag,
                      style: monoStyles.monoTag.copyWith(
                        color: colors.badgeText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              if (showOrgBadge) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  achievement.organization.toUpperCase(),
                  style: monoStyles.monoTag.copyWith(
                    color: colors.inkSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              HighlightedText(
                text: achievement.title,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: colors.inkPrimary),
              ),
              const SizedBox(height: 6),
              HighlightedText(
                text: achievement.impact,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
