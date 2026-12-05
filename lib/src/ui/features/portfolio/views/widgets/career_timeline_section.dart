import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../domain/models/career_milestone.dart';
import '../../../../../domain/models/portfolio_snapshot.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import '../../../../core/widgets/max_width_section.dart';
import '../../view_models/portfolio_view_model.dart';
import 'split_career_timeline.dart';

/// Section presenting Vineeth Makesh's career and education timeline.
class CareerTimelineSection extends StatelessWidget {
  /// Creates a [CareerTimelineSection].
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final PortfolioTextStyles styles = PortfolioTextStyles.of(context);
    final PortfolioSnapshot snapshot = context.select(
      (PortfolioViewModel vm) => vm.snapshot,
    );
    final List<CareerMilestone> milestones = context.select(
      (PortfolioViewModel vm) => vm.visibleMilestones,
    );
    final bool hasSearchQuery = context.select(
      (PortfolioViewModel vm) => vm.hasSearchQuery,
    );
    final double width = MediaQuery.sizeOf(context).width;

    return MaxWidthSection(
      child: Padding(
        padding: EdgeInsets.only(top: width < 600 ? 24 : 36, bottom: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _ExperienceHeader(
              snapshot: snapshot,
              colors: colors,
              styles: styles,
            ),
            const SizedBox(height: 28),
            Text(
              'CAREER & EDUCATION · 2017 – PRESENT',
              style: styles.monoKicker,
            ),
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text(
                'Progression Across Industry & Academia',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 20),
            if (milestones.isEmpty)
              _EmptyTimelineNotice(colors: colors)
            else
              SplitCareerTimeline(
                milestones: milestones,
                expandHighlightsByDefault: hasSearchQuery,
                colors: colors,
                styles: styles,
              ),
          ],
        ),
      ),
    );
  }
}

class _ExperienceHeader extends StatelessWidget {
  final PortfolioSnapshot snapshot;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;

  const new({
    required this.snapshot,
    required this.colors,
    required this.styles,
  });

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.border),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            colors.surface,
            colors.accentSoft.withValues(alpha: 0.45),
          ],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(width < 600 ? 22 : 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: colors.badgeBg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: colors.accent.withValues(alpha: 0.25),
                ),
              ),
              child: Text(
                'SOFTWARE ENGINEERING TIMELINE · 2017 – 2026',
                style: styles.monoEyebrow,
              ),
            ),
            const SizedBox(height: 14),
            Semantics(
              header: true,
              child: Text(
                snapshot.engineerName,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  fontSize: width < 600 ? 30 : 40,
                  color: colors.inkPrimary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Text(
                snapshot.careerSummary,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyTimelineNotice extends StatelessWidget {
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
        'No career or education milestones matched your current search.',
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}
