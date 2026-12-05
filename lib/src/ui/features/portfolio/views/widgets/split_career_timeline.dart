import 'package:material_ui/material_ui.dart';

import '../../../../../domain/models/career_milestone.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import 'career_milestone_card.dart';

/// Responsive dual-track timeline pairing Experience (left) and Education (right).
class SplitCareerTimeline extends StatelessWidget {
  /// Ordered career and academic milestones to plot chronologically.
  final List<CareerMilestone> milestones;

  /// Whether cards should auto-expand highlights during active search queries.
  final bool expandHighlightsByDefault;

  /// Active theme palette.
  final PortfolioColors colors;

  /// Active secondary typography styles.
  final PortfolioTextStyles styles;

  /// Creates a [SplitCareerTimeline].
  const new({
    required this.milestones,
    required this.colors,
    required this.styles,
    this.expandHighlightsByDefault = false,
    super.key,
  });

  List<_TimelineBand> _buildBands() {
    final List<CareerMilestone> workItems = milestones
        .where((CareerMilestone m) => m.kind == CareerMilestoneKind.work)
        .toList();
    final List<CareerMilestone> eduItems = milestones
        .where((CareerMilestone m) => m.kind == CareerMilestoneKind.education)
        .toList();

    final List<_TimelineBand> bands = <_TimelineBand>[];
    int eduIndex = 0;

    for (final CareerMilestone work in workItems) {
      CareerMilestone? pairedEdu;
      if (eduIndex < eduItems.length) {
        final CareerMilestone candidate = eduItems[eduIndex];
        final bool isBoundaryOverlap =
            work.id == 'saxo-intern' && candidate.endYear == work.startYear;
        if (isBoundaryOverlap) {
          pairedEdu = candidate;
          eduIndex++;
        }
      }
      bands.add(
        _TimelineBand(
          yearLabel: pairedEdu != null
              ? '${pairedEdu.yearMarker} / ${work.yearMarker}'
              : work.yearMarker,
          work: work,
          education: pairedEdu,
        ),
      );
    }

    while (eduIndex < eduItems.length) {
      final CareerMilestone edu = eduItems[eduIndex++];
      bands.add(_TimelineBand(yearLabel: edu.yearMarker, education: edu));
    }

    return bands;
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    if (width < 820) {
      return _CompactSingleTrackTimeline(
        milestones: milestones,
        expandHighlightsByDefault: expandHighlightsByDefault,
        colors: colors,
        styles: styles,
      );
    }

    final List<_TimelineBand> bands = _buildBands();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _DualTrackColumnHeaders(colors: colors, styles: styles),
        const SizedBox(height: 18),
        for (int i = 0; i < bands.length; i++)
          _DualTrackBandRow(
            band: bands[i],
            isFirst: i == 0,
            isLast: i == bands.length - 1,
            expandHighlightsByDefault: expandHighlightsByDefault,
            colors: colors,
            styles: styles,
          ),
      ],
    );
  }
}

class _TimelineBand {
  final String yearLabel;
  final CareerMilestone? work;
  final CareerMilestone? education;

  const new({required this.yearLabel, this.work, this.education});
}

class _DualTrackColumnHeaders extends StatelessWidget {
  final PortfolioColors colors;
  final PortfolioTextStyles styles;

  const new({required this.colors, required this.styles});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _TrackPillHeader(
            label: 'EXPERIENCE',
            icon: Icons.work_outline_rounded,
            accent: colors.accent,
            colors: colors,
            styles: styles,
          ),
        ),
        const SizedBox(width: 76),
        Expanded(
          child: _TrackPillHeader(
            label: 'EDUCATION',
            icon: Icons.school_outlined,
            accent: colors.accentSecondary,
            colors: colors,
            styles: styles,
          ),
        ),
      ],
    );
  }
}

class _TrackPillHeader extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color accent;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;

  const new({
    required this.label,
    required this.icon,
    required this.accent,
    required this.colors,
    required this.styles,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 17, color: accent),
            const SizedBox(width: 8),
            Text(label, style: styles.monoKicker.copyWith(color: accent)),
          ],
        ),
      ),
    );
  }
}

class _DualTrackBandRow extends StatelessWidget {
  final _TimelineBand band;
  final bool isFirst;
  final bool isLast;
  final bool expandHighlightsByDefault;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;

  const new({
    required this.band,
    required this.isFirst,
    required this.isLast,
    required this.expandHighlightsByDefault,
    required this.colors,
    required this.styles,
  });

  @override
  Widget build(BuildContext context) {
    final CareerMilestone? work = band.work;
    final CareerMilestone? edu = band.education;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: 16, bottom: isLast ? 0 : 20),
              child: work == null
                  ? const SizedBox.shrink()
                  : CareerMilestoneCard(
                      milestone: work,
                      expandHighlightsByDefault: expandHighlightsByDefault,
                      colors: colors,
                      styles: styles,
                    ),
            ),
          ),
          _CenterYearSpine(
            label: band.yearLabel,
            isFirst: isFirst,
            isLast: isLast,
            accent: work != null ? colors.accent : colors.accentSecondary,
            colors: colors,
            styles: styles,
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: 16, bottom: isLast ? 0 : 20),
              child: edu == null
                  ? const SizedBox.shrink()
                  : CareerMilestoneCard(
                      milestone: edu,
                      expandHighlightsByDefault: expandHighlightsByDefault,
                      colors: colors,
                      styles: styles,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CenterYearSpine extends StatelessWidget {
  final String label;
  final bool isFirst;
  final bool isLast;
  final Color accent;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;

  const new({
    required this.label,
    required this.isFirst,
    required this.isLast,
    required this.accent,
    required this.colors,
    required this.styles,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      child: Column(
        children: <Widget>[
          Container(
            width: 2,
            height: 22,
            color: isFirst ? Colors.transparent : colors.border,
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: accent, width: 1.5),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: styles.monoTag.copyWith(
                color: colors.inkPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
          Expanded(
            child: Container(
              width: 2,
              color: isLast ? Colors.transparent : colors.border,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactSingleTrackTimeline extends StatelessWidget {
  final List<CareerMilestone> milestones;
  final bool expandHighlightsByDefault;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;

  const new({
    required this.milestones,
    required this.expandHighlightsByDefault,
    required this.colors,
    required this.styles,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < milestones.length; i++)
          Padding(
            padding: EdgeInsets.only(
              bottom: i == milestones.length - 1 ? 0 : 16,
            ),
            child: CareerMilestoneCard(
              milestone: milestones[i],
              expandHighlightsByDefault: expandHighlightsByDefault,
              colors: colors,
              styles: styles,
            ),
          ),
      ],
    );
  }
}
