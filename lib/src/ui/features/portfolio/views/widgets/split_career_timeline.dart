import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../../domain/models/career_milestone.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import 'career_milestone_card.dart';

/// Responsive career & education timeline with scroll-driven progression line.
class SplitCareerTimeline extends StatefulWidget {
  /// Ordered career and academic milestones to plot chronologically.
  final List<CareerMilestone> milestones;

  /// Optional outer scroll controller driving the progression orb.
  final ScrollController? scrollController;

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
    this.scrollController,
    this.expandHighlightsByDefault = false,
    super.key,
  });

  @override
  State<SplitCareerTimeline> createState() => _SplitCareerTimelineState();
}

class _SplitCareerTimelineState extends State<SplitCareerTimeline> {
  final GlobalKey _trackKey = GlobalKey();
  final ValueNotifier<double> _scrollProgress = ValueNotifier<double>(0.0);

  @override
  void initState() {
    super.initState();
    widget.scrollController?.addListener(_handleScroll);
    _scheduleProgressSync();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _scrollProgress.value = 1.0;
    } else {
      _scheduleProgressSync();
    }
  }

  @override
  void didUpdateWidget(SplitCareerTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController?.removeListener(_handleScroll);
      widget.scrollController?.addListener(_handleScroll);
    }
    _scheduleProgressSync();
  }

  @override
  void dispose() {
    widget.scrollController?.removeListener(_handleScroll);
    _scrollProgress.dispose();
    super.dispose();
  }

  void _scheduleProgressSync() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateProgress());
  }

  void _handleScroll() => _updateProgress();

  void _updateProgress() {
    if (!mounted) {
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _scrollProgress.value = 1.0;
      return;
    }
    final RenderObject? renderObject = _trackKey.currentContext
        ?.findRenderObject();
    if (renderObject is! RenderBox ||
        !renderObject.hasSize ||
        renderObject.size.height <= 0) {
      return;
    }

    final double topDy = renderObject.localToGlobal(Offset.zero).dy;
    final double viewportHeight = MediaQuery.sizeOf(context).height;
    final double focalY = viewportHeight * 0.52;
    final double rawProgress =
        (focalY - topDy) / math.max(1.0, renderObject.size.height - 64.0);
    final double next = rawProgress.clamp(0.0, 1.0);
    if ((next - _scrollProgress.value).abs() > 0.002) {
      _scrollProgress.value = next;
    }
  }

  List<_TimelineBand> _buildBands() {
    final List<CareerMilestone> workItems = widget.milestones
        .where((CareerMilestone m) => m.kind == CareerMilestoneKind.work)
        .toList();
    final List<CareerMilestone> eduItems = widget.milestones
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
    final bool isCompact = width < 820;
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);

    if (isCompact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _CompactTrackLegend(colors: widget.colors, styles: widget.styles),
          const SizedBox(height: 16),
          _buildTrackedStack(
            axisX: 26.0,
            disableAnimations: disableAnimations,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int i = 0; i < widget.milestones.length; i++)
                  _CompactTimelineRow(
                    milestone: widget.milestones[i],
                    threshold: _thresholdFor(i, widget.milestones.length),
                    isLast: i == widget.milestones.length - 1,
                    scrollProgress: _scrollProgress,
                    expandHighlightsByDefault: widget.expandHighlightsByDefault,
                    colors: widget.colors,
                    styles: widget.styles,
                  ),
              ],
            ),
          ),
        ],
      );
    }

    final List<_TimelineBand> bands = _buildBands();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _DualTrackColumnHeaders(colors: widget.colors, styles: widget.styles),
        const SizedBox(height: 18),
        _buildTrackedStack(
          axisX: null,
          disableAnimations: disableAnimations,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (int i = 0; i < bands.length; i++)
                _DualTrackBandRow(
                  band: bands[i],
                  threshold: _thresholdFor(i, bands.length),
                  isLast: i == bands.length - 1,
                  scrollProgress: _scrollProgress,
                  expandHighlightsByDefault: widget.expandHighlightsByDefault,
                  colors: widget.colors,
                  styles: widget.styles,
                ),
            ],
          ),
        ),
      ],
    );
  }

  double _thresholdFor(int index, int count) {
    if (count <= 1) {
      return 0.0;
    }
    return index / (count - 1);
  }

  Widget _buildTrackedStack({
    required double? axisX,
    required bool disableAnimations,
    required Widget child,
  }) {
    return Stack(
      key: _trackKey,
      children: <Widget>[
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: ValueListenableBuilder<double>(
                valueListenable: _scrollProgress,
                builder: (BuildContext context, double progress, Widget? _) {
                  return CustomPaint(
                    painter: _TimelineRailPainter(
                      progress: progress,
                      axisX: axisX,
                      accent: widget.colors.accent,
                      accentSecondary: widget.colors.accentSecondary,
                      railColor: widget.colors.border,
                      surfaceColor: widget.colors.surface,
                      showOrb: !disableAnimations,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _TimelineRailPainter extends CustomPainter {
  final double progress;
  final double? axisX;
  final Color accent;
  final Color accentSecondary;
  final Color railColor;
  final Color surfaceColor;
  final bool showOrb;

  const new({
    required this.progress,
    required this.axisX,
    required this.accent,
    required this.accentSecondary,
    required this.railColor,
    required this.surfaceColor,
    required this.showOrb,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.height <= 40) {
      return;
    }

    final double x = axisX ?? size.width / 2;
    const double startY = 26.0;
    final double endY = math.max(startY + 1.0, size.height - 24.0);
    final double activeY =
        startY + ((endY - startY) * progress.clamp(0.0, 1.0));

    final Paint basePaint = Paint()
      ..color = railColor
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(x, startY), Offset(x, endY), basePaint);

    if (activeY > startY) {
      final Rect beamRect = Rect.fromLTWH(x - 2, startY, 4, activeY - startY);
      final Paint beamPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[accent, accentSecondary],
        ).createShader(beamRect)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(x, startY), Offset(x, activeY), beamPaint);
    }

    if (showOrb) {
      final Offset orbCenter = Offset(x, activeY);
      final Color activeColor = Color.lerp(accent, accentSecondary, progress)!;

      canvas.drawCircle(
        orbCenter,
        13.0,
        Paint()..color = activeColor.withValues(alpha: 0.22),
      );
      canvas.drawCircle(orbCenter, 7.5, Paint()..color = surfaceColor);
      canvas.drawCircle(
        orbCenter,
        7.5,
        Paint()
          ..color = activeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
      canvas.drawCircle(orbCenter, 3.8, Paint()..color = activeColor);
    }
  }

  @override
  bool shouldRepaint(_TimelineRailPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.axisX != axisX ||
        oldDelegate.accent != accent ||
        oldDelegate.accentSecondary != accentSecondary ||
        oldDelegate.railColor != railColor ||
        oldDelegate.surfaceColor != surfaceColor ||
        oldDelegate.showOrb != showOrb;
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

class _CompactTrackLegend extends StatelessWidget {
  final PortfolioColors colors;
  final PortfolioTextStyles styles;

  const new({required this.colors, required this.styles});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: <Widget>[
        _LegendChip(
          label: 'EXPERIENCE',
          accent: colors.accent,
          colors: colors,
          styles: styles,
        ),
        _LegendChip(
          label: 'EDUCATION',
          accent: colors.accentSecondary,
          colors: colors,
          styles: styles,
        ),
      ],
    );
  }
}

class _LegendChip extends StatelessWidget {
  final String label;
  final Color accent;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;

  const new({
    required this.label,
    required this.accent,
    required this.colors,
    required this.styles,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          ),
          const SizedBox(width: 7),
          Text(label, style: styles.monoKicker.copyWith(color: accent)),
        ],
      ),
    );
  }
}

class _DualTrackBandRow extends StatelessWidget {
  final _TimelineBand band;
  final double threshold;
  final bool isLast;
  final ValueNotifier<double> scrollProgress;
  final bool expandHighlightsByDefault;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;

  const new({
    required this.band,
    required this.threshold,
    required this.isLast,
    required this.scrollProgress,
    required this.expandHighlightsByDefault,
    required this.colors,
    required this.styles,
  });

  @override
  Widget build(BuildContext context) {
    final CareerMilestone? work = band.work;
    final CareerMilestone? edu = band.education;
    final Color trackAccent = work != null
        ? colors.accent
        : colors.accentSecondary;

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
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
          SizedBox(
            width: 76,
            child: Padding(
              padding: const EdgeInsets.only(top: 18),
              child: Center(
                child: _YearBadgeNode(
                  label: band.yearLabel,
                  threshold: threshold,
                  accent: trackAccent,
                  scrollProgress: scrollProgress,
                  colors: colors,
                  styles: styles,
                  compact: false,
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 16),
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

class _CompactTimelineRow extends StatelessWidget {
  final CareerMilestone milestone;
  final double threshold;
  final bool isLast;
  final ValueNotifier<double> scrollProgress;
  final bool expandHighlightsByDefault;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;

  const new({
    required this.milestone,
    required this.threshold,
    required this.isLast,
    required this.scrollProgress,
    required this.expandHighlightsByDefault,
    required this.colors,
    required this.styles,
  });

  @override
  Widget build(BuildContext context) {
    final Color accent = milestone.kind == CareerMilestoneKind.work
        ? colors.accent
        : colors.accentSecondary;

    return Padding(
      key: ValueKey<String>('mobile-timeline-node-${milestone.id}'),
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 52,
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Center(
                child: _YearBadgeNode(
                  label: milestone.yearMarker,
                  threshold: threshold,
                  accent: accent,
                  scrollProgress: scrollProgress,
                  colors: colors,
                  styles: styles,
                  compact: true,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: CareerMilestoneCard(
              milestone: milestone,
              expandHighlightsByDefault: expandHighlightsByDefault,
              colors: colors,
              styles: styles,
            ),
          ),
        ],
      ),
    );
  }
}

class _YearBadgeNode extends StatelessWidget {
  final String label;
  final double threshold;
  final Color accent;
  final ValueNotifier<double> scrollProgress;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;
  final bool compact;

  const new({
    required this.label,
    required this.threshold,
    required this.accent,
    required this.scrollProgress,
    required this.colors,
    required this.styles,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);

    return ValueListenableBuilder<double>(
      valueListenable: scrollProgress,
      builder: (BuildContext context, double progress, Widget? _) {
        final bool isReached =
            disableAnimations || progress >= threshold - 0.04;
        return AnimatedContainer(
          duration: disableAnimations
              ? Duration.zero
              : const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 7 : 10,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: isReached ? colors.badgeBg : colors.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isReached ? accent : colors.border,
              width: isReached ? 1.8 : 1.2,
            ),
            boxShadow: isReached && !disableAnimations
                ? <BoxShadow>[
                    BoxShadow(
                      color: accent.withValues(alpha: 0.22),
                      blurRadius: 10,
                    ),
                  ]
                : const <BoxShadow>[],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: styles.monoTag.copyWith(
              color: isReached ? colors.badgeText : colors.inkPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        );
      },
    );
  }
}
