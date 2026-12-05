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
  /// Creates an [OrgAchievementsSection].
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final PortfolioTextStyles monoStyles = PortfolioTextStyles.of(context);
    final List<OrgAchievement> achievements = context.select(
      (PortfolioViewModel vm) => vm.visibleAchievements,
    );
    if (achievements.isEmpty) {
      return const SizedBox.shrink();
    }

    return MaxWidthSection(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 56),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'ORG-SPECIFIC ACHIEVEMENTS · SAXO BANK',
              style: monoStyles.monoKicker,
            ),
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text(
                'Production Impact & Engineering Outcomes',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 20),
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

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: achievements
                      .map(
                        (OrgAchievement item) => SizedBox(
                          width: cardWidth,
                          child: _AchievementCard(
                            achievement: item,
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
        ),
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  final OrgAchievement achievement;
  final PortfolioColors colors;
  final PortfolioTextStyles monoStyles;

  const new({
    required this.achievement,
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
              const SizedBox(height: 12),
              Text(
                achievement.title,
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
