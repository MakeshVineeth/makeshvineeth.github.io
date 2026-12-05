import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../domain/models/career_milestone.dart';
import '../../../../../domain/models/portfolio_snapshot.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import '../../../../core/widgets/max_width_section.dart';
import '../../view_models/portfolio_view_model.dart';

/// Section presenting Vineeth Makesh's career progression line and milestones.
class CareerTimelineSection extends StatelessWidget {
  /// Creates a [CareerTimelineSection].
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final PortfolioTextStyles monoStyles = PortfolioTextStyles.of(context);
    final PortfolioSnapshot snapshot = context.select(
      (PortfolioViewModel vm) => vm.snapshot,
    );
    final List<CareerMilestone> milestones = snapshot.careerMilestones;
    final double width = MediaQuery.sizeOf(context).width;

    return MaxWidthSection(
      child: Padding(
        padding: EdgeInsets.only(top: width < 600 ? 24 : 40, bottom: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _ExperienceHeader(
              snapshot: snapshot,
              colors: colors,
              monoStyles: monoStyles,
            ),
            const SizedBox(height: 24),
            _HistoricCareerLine(colors: colors, monoStyles: monoStyles),
            const SizedBox(height: 28),
            Text('CAREER & EDUCATION', style: monoStyles.monoKicker),
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text(
                'Roles, Promotions & Academic Foundation',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 20),
            for (int i = 0; i < milestones.length; i++)
              _MilestoneTimelineRow(
                milestone: milestones[i],
                isLast: i == milestones.length - 1,
                colors: colors,
                monoStyles: monoStyles,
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
  final PortfolioTextStyles monoStyles;

  const new({
    required this.snapshot,
    required this.colors,
    required this.monoStyles,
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
            colors.accentSoft.withValues(alpha: 0.4),
          ],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(width < 600 ? 22 : 32),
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
                'CAREER TIMELINE · 2017 TO PRESENT',
                style: monoStyles.monoEyebrow,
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

class _CareerEpoch {
  final String year;
  final String label;
  final bool isPromotion;

  const new({
    required this.year,
    required this.label,
    this.isPromotion = false,
  });
}

class _HistoricCareerLine extends StatefulWidget {
  final PortfolioColors colors;
  final PortfolioTextStyles monoStyles;

  const new({required this.colors, required this.monoStyles});

  @override
  State<_HistoricCareerLine> createState() => _HistoricCareerLineState();
}

class _HistoricCareerLineState extends State<_HistoricCareerLine>
    with SingleTickerProviderStateMixin {
  static const List<_CareerEpoch> _fullEpochs = <_CareerEpoch>[
    _CareerEpoch(year: '2017', label: 'BCA Cloud'),
    _CareerEpoch(year: '2020', label: 'Graduated'),
    _CareerEpoch(year: '2021', label: 'MCA IT'),
    _CareerEpoch(year: '2023', label: 'Saxo Intern'),
    _CareerEpoch(year: '2023–25', label: 'Junior Dev', isPromotion: true),
    _CareerEpoch(year: '2026', label: 'Sr. Associate', isPromotion: true),
  ];

  static const List<_CareerEpoch> _compactEpochs = <_CareerEpoch>[
    _CareerEpoch(year: '2017–20', label: 'BCA Cloud'),
    _CareerEpoch(year: '2021–23', label: 'MCA IT'),
    _CareerEpoch(year: '2023–25', label: 'Junior Dev', isPromotion: true),
    _CareerEpoch(year: '2026', label: 'Sr. Assoc', isPromotion: true),
  ];

  late final AnimationController _controller;
  late final CurvedAnimation _progress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _progress = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else if (_controller.status == AnimationStatus.dismissed) {
      unawaited(_controller.forward());
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: widget.colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: widget.colors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool compact = constraints.maxWidth < 560;
              final List<_CareerEpoch> epochs = compact
                  ? _compactEpochs
                  : _fullEpochs;

              return Semantics(
                label:
                    'Historic career timeline from 2017 BCA and 2021 MCA '
                    'to Saxo Bank Intern, Junior Developer, and Senior '
                    'Associate Software Developer in 2026.',
                excludeSemantics: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'PROGRESSION TRACK (2017 – 2026)',
                      style: widget.monoStyles.monoKicker,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 28,
                      width: double.infinity,
                      child: AnimatedBuilder(
                        animation: _progress,
                        builder: (BuildContext context, Widget? child) {
                          return CustomPaint(
                            painter: _HistoricLinePainter(
                              nodeCount: epochs.length,
                              progress: _progress.value,
                              trackColor: widget.colors.border,
                              accentColor: widget.colors.accent,
                              surfaceColor: widget.colors.surface,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: epochs
                          .map(
                            (_CareerEpoch epoch) => Expanded(
                              child: Column(
                                children: <Widget>[
                                  Text(
                                    epoch.year,
                                    textAlign: TextAlign.center,
                                    style: widget.monoStyles.monoTag.copyWith(
                                      color: epoch.isPromotion
                                          ? widget.colors.accent
                                          : widget.colors.inkPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    epoch.label,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          fontSize: 12,
                                          color: widget.colors.inkSecondary,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(growable: false),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HistoricLinePainter extends CustomPainter {
  final int nodeCount;
  final double progress;
  final Color trackColor;
  final Color accentColor;
  final Color surfaceColor;

  const new({
    required this.nodeCount,
    required this.progress,
    required this.trackColor,
    required this.accentColor,
    required this.surfaceColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (nodeCount < 2 || size.width <= 0) {
      return;
    }
    final double cy = size.height / 2;
    final double step = size.width / nodeCount;
    final double startX = step / 2;
    final double endX = size.width - (step / 2);
    final double span = (endX - startX).clamp(1.0, size.width);
    final double currentEndX = startX + (span * progress);

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(startX, cy), Offset(endX, cy), trackPaint);

    final Paint activePaint = Paint()
      ..color = accentColor
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(startX, cy), Offset(currentEndX, cy), activePaint);

    for (int i = 0; i < nodeCount; i++) {
      final double nx = startX + (step * i);
      final double threshold = i / (nodeCount - 1);
      final bool reached = progress >= threshold - 0.01;
      final bool isPresent = i == nodeCount - 1;
      final double radius = isPresent ? 7.5 : 5.5;

      if (isPresent && reached) {
        final Paint haloPaint = Paint()
          ..color = accentColor.withValues(alpha: 0.22);
        canvas.drawCircle(Offset(nx, cy), 12.5, haloPaint);
      }

      final Paint fillPaint = Paint()
        ..color = reached ? accentColor : surfaceColor;
      canvas.drawCircle(Offset(nx, cy), radius, fillPaint);

      final Paint borderPaint = Paint()
        ..color = reached ? accentColor : trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(Offset(nx, cy), radius, borderPaint);
    }
  }

  @override
  bool shouldRepaint(_HistoricLinePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.nodeCount != nodeCount ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.trackColor != trackColor;
  }
}

class _MilestoneTimelineRow extends StatelessWidget {
  final CareerMilestone milestone;
  final bool isLast;
  final PortfolioColors colors;
  final PortfolioTextStyles monoStyles;

  const new({
    required this.milestone,
    required this.isLast,
    required this.colors,
    required this.monoStyles,
  });

  @override
  Widget build(BuildContext context) {
    final bool showRail = MediaQuery.sizeOf(context).width >= 540;
    final Widget card = _MilestoneCard(
      milestone: milestone,
      colors: colors,
      monoStyles: monoStyles,
    );

    if (!showRail) {
      return Padding(
        padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
        child: card,
      );
    }

    final bool isWork = milestone.kind == CareerMilestoneKind.work;
    return Stack(
      children: <Widget>[
        if (!isLast)
          Positioned(
            left: 13,
            top: 28,
            bottom: 0,
            child: ColoredBox(
              color: colors.accent.withValues(alpha: 0.3),
              child: const SizedBox(width: 2),
            ),
          ),
        Positioned(
          left: 4,
          top: 22,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: isWork ? colors.accent : colors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: isWork ? colors.accent : colors.borderHover,
                width: 2.5,
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(left: 40, bottom: isLast ? 0 : 20),
          child: card,
        ),
      ],
    );
  }
}

class _MilestoneCard extends StatelessWidget {
  final CareerMilestone milestone;
  final PortfolioColors colors;
  final PortfolioTextStyles monoStyles;

  const new({
    required this.milestone,
    required this.colors,
    required this.monoStyles,
  });

  @override
  Widget build(BuildContext context) {
    final PortfolioViewModel viewModel = context.read<PortfolioViewModel>();

    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _OrgLogoBadge(
                    assetPath: milestone.logoAssetPath,
                    organization: milestone.organization,
                    colors: colors,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          milestone.roleTitle,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: colors.inkPrimary),
                        ),
                        if (milestone.officialTitle != null) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(
                            milestone.officialTitle!,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: colors.accent,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Text(
                          milestone.organizationSubtitle,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  _PeriodChip(
                    label: milestone.periodLabel,
                    colors: colors,
                    style: monoStyles.monoPlatform,
                  ),
                  if (milestone.promotionBadge != null)
                    _PromotionPill(
                      label: milestone.promotionBadge!,
                      colors: colors,
                      style: monoStyles.monoTag,
                    ),
                  Semantics(
                    hint: 'Opens official ${milestone.organization} website',
                    child: OutlinedButton.icon(
                      key: ValueKey<String>('org-link-${milestone.id}'),
                      onPressed: () => unawaited(
                        viewModel.openExternalLink(milestone.organizationUrl),
                      ),
                      icon: const Icon(Icons.open_in_new_rounded, size: 15),
                      label: Text(milestone.organization),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.inkPrimary,
                        backgroundColor: colors.surfaceMuted,
                        side: BorderSide(color: colors.border),
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                milestone.summary,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.inkPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              for (final String bullet in milestone.highlights)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: colors.accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          bullet,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrgLogoBadge extends StatelessWidget {
  final String assetPath;
  final String organization;
  final PortfolioColors colors;

  const new({
    required this.assetPath,
    required this.organization,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
        semanticLabel: '$organization logo',
      ),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  final String label;
  final PortfolioColors colors;
  final TextStyle style;

  const new({required this.label, required this.colors, required this.style});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.border),
      ),
      child: Text(label, style: style.copyWith(color: colors.inkPrimary)),
    );
  }
}

class _PromotionPill extends StatelessWidget {
  final String label;
  final PortfolioColors colors;
  final TextStyle style;

  const new({required this.label, required this.colors, required this.style});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.badgeBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.accent.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: style.copyWith(
          color: colors.badgeText,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
