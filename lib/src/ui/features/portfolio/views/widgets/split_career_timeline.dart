import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../../../../../domain/models/career_milestone.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import 'career_milestone_card.dart';

/// Responsive career & education timeline with flicker-free scroll progression.
class SplitCareerTimeline extends StatefulWidget {
  /// Ordered career and academic milestones to plot chronologically.
  final List<CareerMilestone> milestones;

  /// Optional outer scroll controller driving the progression orb.
  final ScrollController? scrollController;

  /// Whether cards should auto-expand highlights during active search queries.
  final bool expandHighlightsByDefault;

  /// Optional callback returning recorded outcome count for an organization.
  final int Function(String organization)? orgOutcomeCountFor;

  /// Optional callback invoked when the visitor opens an org's outcomes view.
  final ValueChanged<String>? onOpenOrgImpact;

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
    this.orgOutcomeCountFor,
    this.onOpenOrgImpact,
    super.key,
  });

  @override
  State<SplitCareerTimeline> createState() => _SplitCareerTimelineState();
}

class _SplitCareerTimelineState extends State<SplitCareerTimeline> {
  final GlobalKey _trackKey = GlobalKey();
  final GlobalKey _firstWorkKey = GlobalKey();
  final GlobalKey _firstEducationKey = GlobalKey();
  final ValueNotifier<double> _scrollProgress = ValueNotifier<double>(0.0);
  final ValueNotifier<int> _activeIndex = ValueNotifier<int>(0);
  final List<GlobalKey> _nodeKeys = <GlobalKey>[];

  int _activeNodeCount = 0;
  bool _geometryMeasureScheduled = false;
  double? _trackDocTop;
  double _trackHeight = 0.0;
  List<double> _nodeCenterYs = const <double>[];

  @override
  void initState() {
    super.initState();
    widget.scrollController?.addListener(_handleScroll);
    _scheduleGeometryMeasure();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _scrollProgress.value = 1.0;
      _activeIndex.value = 0;
    } else {
      _scheduleGeometryMeasure();
    }
  }

  @override
  void didUpdateWidget(SplitCareerTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController?.removeListener(_handleScroll);
      widget.scrollController?.addListener(_handleScroll);
    }
    _scheduleGeometryMeasure();
  }

  @override
  void dispose() {
    widget.scrollController?.removeListener(_handleScroll);
    _scrollProgress.dispose();
    _activeIndex.dispose();
    super.dispose();
  }

  void _syncNodeKeys(int count) {
    _activeNodeCount = count;
    while (_nodeKeys.length < count) {
      _nodeKeys.add(GlobalKey());
    }
  }

  double _currentScrollOffset() {
    final ScrollController? controller = widget.scrollController;
    if (controller == null || controller.positions.length != 1) {
      return 0.0;
    }
    return controller.offset;
  }

  void _scheduleGeometryMeasure() {
    if (_geometryMeasureScheduled) {
      return;
    }
    _geometryMeasureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _geometryMeasureScheduled = false;
      _measureGeometry();
    });
  }

  void _measureGeometry() {
    if (!mounted) {
      return;
    }
    final RenderObject? renderObject = _trackKey.currentContext
        ?.findRenderObject();
    if (renderObject is! RenderBox ||
        !renderObject.hasSize ||
        renderObject.size.height <= 0) {
      return;
    }

    _trackHeight = renderObject.size.height;
    _trackDocTop =
        renderObject.localToGlobal(Offset.zero).dy + _currentScrollOffset();

    final List<double> measuredCenters = <double>[];
    for (int i = 0; i < _activeNodeCount; i++) {
      final RenderObject? nodeObj = _nodeKeys[i].currentContext
          ?.findRenderObject();
      if (nodeObj is RenderBox && nodeObj.hasSize) {
        final double centerY = nodeObj
            .localToGlobal(
              Offset(0, nodeObj.size.height / 2),
              ancestor: renderObject,
            )
            .dy;
        measuredCenters.add(centerY);
      }
    }
    _nodeCenterYs = measuredCenters;
    _syncProgressFromScroll();
  }

  void _handleScroll() => _syncProgressFromScroll();

  void _syncProgressFromScroll() {
    if (!mounted) {
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _scrollProgress.value = 1.0;
      _activeIndex.value = 0;
      return;
    }
    final double? trackDocTop = _trackDocTop;
    if (trackDocTop == null || _trackHeight <= 0) {
      _scheduleGeometryMeasure();
      return;
    }

    final double topDy = trackDocTop - _currentScrollOffset();
    final double focalY = MediaQuery.sizeOf(context).height * 0.52;
    final double nextProgress =
        ((focalY - topDy) / math.max(1.0, _trackHeight - 64.0)).clamp(0.0, 1.0);
    _scrollProgress.value = nextProgress;

    final int nextActive = _resolveActiveIndex(nextProgress);
    if (_activeIndex.value != nextActive) {
      _activeIndex.value = nextActive;
    }
  }

  int _resolveActiveIndex(double progress) {
    if (_nodeCenterYs.length <= 1) {
      return 0;
    }
    const double startY = 26.0;
    final double endY = math.max(startY + 1.0, _trackHeight - 24.0);
    final double activeY = startY + ((endY - startY) * progress);

    int active = 0;
    for (int i = 0; i < _nodeCenterYs.length; i++) {
      if (activeY >= _nodeCenterYs[i] - 72.0) {
        active = i;
      }
    }
    return active;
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

  Set<String> _firstWorkIdsPerOrganization() {
    final Set<String> seenOrgs = <String>{};
    final Set<String> firstIds = <String>{};
    for (final CareerMilestone milestone in widget.milestones) {
      if (milestone.kind == CareerMilestoneKind.work &&
          seenOrgs.add(milestone.organization)) {
        firstIds.add(milestone.id);
      }
    }
    return firstIds;
  }

  int _outcomeCountFor(CareerMilestone? milestone, Set<String> firstOrgIds) {
    if (milestone == null ||
        widget.orgOutcomeCountFor == null ||
        !firstOrgIds.contains(milestone.id)) {
      return 0;
    }
    return widget.orgOutcomeCountFor!(milestone.organization);
  }

  void _scrollToSectionKey(GlobalKey key) {
    final BuildContext? targetContext = key.currentContext;
    if (targetContext == null) {
      return;
    }
    final Duration duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 420);
    Scrollable.ensureVisible(
      targetContext,
      alignment: 0.06,
      duration: duration,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final bool isCompact = width < 820;
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);
    final Set<String> firstOrgIds = _firstWorkIdsPerOrganization();

    if (isCompact) {
      _syncNodeKeys(widget.milestones.length);
      final int firstWorkIdx = widget.milestones.indexWhere(
        (CareerMilestone m) => m.kind == CareerMilestoneKind.work,
      );
      final int firstEduIdx = widget.milestones.indexWhere(
        (CareerMilestone m) => m.kind == CareerMilestoneKind.education,
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _CompactTrackLegend(
            hasWork: firstWorkIdx != -1,
            hasEducation: firstEduIdx != -1,
            onJumpExperience: () => _scrollToSectionKey(_firstWorkKey),
            onJumpEducation: () => _scrollToSectionKey(_firstEducationKey),
            colors: widget.colors,
            styles: widget.styles,
          ),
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
                    sectionAnchorKey: i == firstWorkIdx
                        ? _firstWorkKey
                        : (i == firstEduIdx ? _firstEducationKey : null),
                    orgOutcomeCount: _outcomeCountFor(
                      widget.milestones[i],
                      firstOrgIds,
                    ),
                    onViewOrgOutcomes: widget.onOpenOrgImpact == null
                        ? null
                        : () => widget.onOpenOrgImpact!(
                            widget.milestones[i].organization,
                          ),
                    index: i,
                    nodeKey: _nodeKeys[i],
                    isLast: i == widget.milestones.length - 1,
                    activeIndex: _activeIndex,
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
    _syncNodeKeys(bands.length);
    final int firstWorkBandIdx = bands.indexWhere(
      (_TimelineBand b) => b.work != null,
    );
    final int firstEduBandIdx = bands.indexWhere(
      (_TimelineBand b) => b.education != null,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _DualTrackColumnHeaders(
          hasWork: firstWorkBandIdx != -1,
          hasEducation: firstEduBandIdx != -1,
          onJumpExperience: () => _scrollToSectionKey(_firstWorkKey),
          onJumpEducation: () => _scrollToSectionKey(_firstEducationKey),
          colors: widget.colors,
          styles: widget.styles,
        ),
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
                  workAnchorKey: i == firstWorkBandIdx ? _firstWorkKey : null,
                  educationAnchorKey: i == firstEduBandIdx
                      ? _firstEducationKey
                      : null,
                  workOutcomeCount: _outcomeCountFor(
                    bands[i].work,
                    firstOrgIds,
                  ),
                  onOpenWorkOutcomes:
                      bands[i].work == null || widget.onOpenOrgImpact == null
                      ? null
                      : () => widget.onOpenOrgImpact!(
                          bands[i].work!.organization,
                        ),
                  index: i,
                  nodeKey: _nodeKeys[i],
                  isLast: i == bands.length - 1,
                  activeIndex: _activeIndex,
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

  Widget _buildTrackedStack({
    required double? axisX,
    required bool disableAnimations,
    required Widget child,
  }) {
    final Widget railPaint = CustomPaint(
      painter: _TimelineRailPainter(
        progressListenable: _scrollProgress,
        accent: widget.colors.accent,
        accentSecondary: widget.colors.accentSecondary,
        railColor: widget.colors.border,
        surfaceColor: widget.colors.surface,
        showOrb: !disableAnimations,
      ),
    );

    final Widget positionedRail = axisX == null
        ? Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: SizedBox(
                  width: 36,
                  height: double.infinity,
                  child: railPaint,
                ),
              ),
            ),
          )
        : Positioned(
            top: 0,
            bottom: 0,
            left: axisX - 18.0,
            width: 36,
            child: IgnorePointer(child: railPaint),
          );

    return NotificationListener<SizeChangedLayoutNotification>(
      onNotification: (_) {
        _scheduleGeometryMeasure();
        return false;
      },
      child: SizeChangedLayoutNotifier(
        child: Stack(key: _trackKey, children: <Widget>[positionedRail, child]),
      ),
    );
  }
}

class _TimelineRailPainter extends CustomPainter {
  final ValueListenable<double> progressListenable;
  final Color accent;
  final Color accentSecondary;
  final Color railColor;
  final Color surfaceColor;
  final bool showOrb;

  const new({
    required this.progressListenable,
    required this.accent,
    required this.accentSecondary,
    required this.railColor,
    required this.surfaceColor,
    required this.showOrb,
  }) : super(repaint: progressListenable);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.height <= 40) {
      return;
    }

    final double progress = progressListenable.value.clamp(0.0, 1.0);
    final double x = size.width / 2;
    const double startY = 26.0;
    final double endY = math.max(startY + 1.0, size.height - 24.0);
    final double activeY = startY + ((endY - startY) * progress);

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
    return oldDelegate.progressListenable != progressListenable ||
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
  final bool hasWork;
  final bool hasEducation;
  final VoidCallback onJumpExperience;
  final VoidCallback onJumpEducation;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;

  const new({
    required this.hasWork,
    required this.hasEducation,
    required this.onJumpExperience,
    required this.onJumpEducation,
    required this.colors,
    required this.styles,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _TrackPillHeader(
            buttonKey: const ValueKey<String>('timeline-jump-experience'),
            label: 'Experience',
            icon: Icons.work_outline_rounded,
            accent: colors.accent,
            colors: colors,
            styles: styles,
            onPressed: hasWork ? onJumpExperience : null,
          ),
        ),
        const SizedBox(width: 76),
        Expanded(
          child: _TrackPillHeader(
            buttonKey: const ValueKey<String>('timeline-jump-education'),
            label: 'Education',
            icon: Icons.school_outlined,
            accent: colors.accentSecondary,
            colors: colors,
            styles: styles,
            onPressed: hasEducation ? onJumpEducation : null,
          ),
        ),
      ],
    );
  }
}

class _TrackPillHeader extends StatelessWidget {
  final Key buttonKey;
  final String label;
  final IconData icon;
  final Color accent;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;
  final VoidCallback? onPressed;

  const new({
    required this.buttonKey,
    required this.label,
    required this.icon,
    required this.accent,
    required this.colors,
    required this.styles,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onPressed != null,
      header: true,
      hint: onPressed != null ? 'Scrolls to $label section' : null,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colors.border),
        ),
        child: InkWell(
          key: buttonKey,
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: <Widget>[
                  Icon(icon, size: 17, color: accent),
                  const SizedBox(width: 8),
                  Text(label, style: styles.monoKicker.copyWith(color: accent)),
                  const Spacer(),
                  if (onPressed != null)
                    Icon(
                      Icons.south_rounded,
                      size: 15,
                      color: colors.inkSecondary,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CompactTrackLegend extends StatelessWidget {
  final bool hasWork;
  final bool hasEducation;
  final VoidCallback onJumpExperience;
  final VoidCallback onJumpEducation;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;

  const new({
    required this.hasWork,
    required this.hasEducation,
    required this.onJumpExperience,
    required this.onJumpEducation,
    required this.colors,
    required this.styles,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: <Widget>[
        _LegendChip(
          buttonKey: const ValueKey<String>('timeline-jump-experience'),
          label: 'EXPERIENCE',
          accent: colors.accent,
          colors: colors,
          styles: styles,
          onPressed: hasWork ? onJumpExperience : null,
        ),
        _LegendChip(
          buttonKey: const ValueKey<String>('timeline-jump-education'),
          label: 'EDUCATION',
          accent: colors.accentSecondary,
          colors: colors,
          styles: styles,
          onPressed: hasEducation ? onJumpEducation : null,
        ),
      ],
    );
  }
}

class _LegendChip extends StatelessWidget {
  final Key buttonKey;
  final String label;
  final Color accent;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;
  final VoidCallback? onPressed;

  const new({
    required this.buttonKey,
    required this.label,
    required this.accent,
    required this.colors,
    required this.styles,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onPressed != null,
      hint: onPressed != null ? 'Scrolls to $label section' : null,
      child: Material(
        color: colors.surface,
        shape: StadiumBorder(side: BorderSide(color: colors.border)),
        child: InkWell(
          key: buttonKey,
          onTap: onPressed,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(label, style: styles.monoKicker.copyWith(color: accent)),
                  if (onPressed != null) ...<Widget>[
                    const SizedBox(width: 5),
                    Icon(
                      Icons.south_rounded,
                      size: 13,
                      color: colors.inkSecondary,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DualTrackBandRow extends StatelessWidget {
  final _TimelineBand band;
  final GlobalKey? workAnchorKey;
  final GlobalKey? educationAnchorKey;
  final int workOutcomeCount;
  final VoidCallback? onOpenWorkOutcomes;
  final int index;
  final GlobalKey nodeKey;
  final bool isLast;
  final ValueNotifier<int> activeIndex;
  final bool expandHighlightsByDefault;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;

  const new({
    required this.band,
    required this.index,
    required this.nodeKey,
    required this.isLast,
    required this.activeIndex,
    required this.expandHighlightsByDefault,
    required this.colors,
    required this.styles,
    this.workAnchorKey,
    this.educationAnchorKey,
    this.workOutcomeCount = 0,
    this.onOpenWorkOutcomes,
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
                  : Container(
                      key: workAnchorKey,
                      child: CareerMilestoneCard(
                        milestone: work,
                        expandHighlightsByDefault: expandHighlightsByDefault,
                        orgOutcomeCount: workOutcomeCount,
                        onViewOrgOutcomes: onOpenWorkOutcomes,
                        colors: colors,
                        styles: styles,
                      ),
                    ),
            ),
          ),
          SizedBox(
            width: 76,
            child: Padding(
              padding: const EdgeInsets.only(top: 18),
              child: Center(
                child: _YearBadgeNode(
                  key: nodeKey,
                  label: band.yearLabel,
                  index: index,
                  accent: trackAccent,
                  activeIndex: activeIndex,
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
                  : Container(
                      key: educationAnchorKey,
                      child: CareerMilestoneCard(
                        milestone: edu,
                        expandHighlightsByDefault: expandHighlightsByDefault,
                        colors: colors,
                        styles: styles,
                      ),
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
  final GlobalKey? sectionAnchorKey;
  final int orgOutcomeCount;
  final VoidCallback? onViewOrgOutcomes;
  final int index;
  final GlobalKey nodeKey;
  final bool isLast;
  final ValueNotifier<int> activeIndex;
  final bool expandHighlightsByDefault;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;

  const new({
    required this.milestone,
    required this.index,
    required this.nodeKey,
    required this.isLast,
    required this.activeIndex,
    required this.expandHighlightsByDefault,
    required this.colors,
    required this.styles,
    this.sectionAnchorKey,
    this.orgOutcomeCount = 0,
    this.onViewOrgOutcomes,
  });

  @override
  Widget build(BuildContext context) {
    final Color accent = milestone.kind == CareerMilestoneKind.work
        ? colors.accent
        : colors.accentSecondary;

    return Container(
      key: sectionAnchorKey,
      child: Padding(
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
                    key: nodeKey,
                    label: milestone.yearMarker,
                    index: index,
                    accent: accent,
                    activeIndex: activeIndex,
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
                orgOutcomeCount: orgOutcomeCount,
                onViewOrgOutcomes: onViewOrgOutcomes,
                colors: colors,
                styles: styles,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _YearBadgeNode extends StatelessWidget {
  final String label;
  final int index;
  final Color accent;
  final ValueNotifier<int> activeIndex;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;
  final bool compact;

  const new({
    required this.label,
    required this.index,
    required this.accent,
    required this.activeIndex,
    required this.colors,
    required this.styles,
    required this.compact,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);
    final Duration duration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 260);

    return ValueListenableBuilder<int>(
      valueListenable: activeIndex,
      builder: (BuildContext context, int currentActive, Widget? _) {
        final bool isActive = currentActive == index;
        final TextStyle textStyle = styles.monoTag.copyWith(
          color: isActive ? colors.surface : colors.inkPrimary,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        );

        return AnimatedScale(
          scale: isActive && !disableAnimations ? 1.08 : 1.0,
          duration: duration,
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            key: ValueKey<String>('timeline-year-pill-$index'),
            duration: duration,
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 7 : 10,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: isActive ? accent : colors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: isActive ? accent : colors.border,
                width: isActive ? 1.8 : 1.2,
              ),
              boxShadow: isActive && !disableAnimations
                  ? <BoxShadow>[
                      BoxShadow(
                        color: accent.withValues(alpha: 0.30),
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : const <BoxShadow>[],
            ),
            child: AnimatedDefaultTextStyle(
              duration: duration,
              curve: Curves.easeOutCubic,
              style: textStyle,
              child: Text(label, textAlign: TextAlign.center),
            ),
          ),
        );
      },
    );
  }
}
