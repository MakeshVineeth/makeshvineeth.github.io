import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../../domain/models/career_milestone.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import '../../../../core/widgets/highlighted_text.dart';
import '../../view_models/portfolio_view_model.dart';

/// Minimalistic card displaying a single career role or academic degree.
class CareerMilestoneCard extends StatefulWidget {
  /// Career or academic milestone displayed in this card.
  final CareerMilestone milestone;

  /// Whether all bullet highlights are expanded initially.
  final bool expandHighlightsByDefault;

  /// Active theme palette.
  final PortfolioColors colors;

  /// Active secondary typography styles.
  final PortfolioTextStyles styles;

  /// Creates a [CareerMilestoneCard].
  const new({
    required this.milestone,
    required this.colors,
    required this.styles,
    this.expandHighlightsByDefault = false,
    super.key,
  });

  @override
  State<CareerMilestoneCard> createState() => _CareerMilestoneCardState();
}

class _CareerMilestoneCardState extends State<CareerMilestoneCard> {
  static const int _collapsedBulletCount = 2;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.expandHighlightsByDefault;
  }

  @override
  void didUpdateWidget(CareerMilestoneCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.expandHighlightsByDefault && !_isExpanded) {
      _isExpanded = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final CareerMilestone milestone = widget.milestone;
    final PortfolioColors colors = widget.colors;
    final PortfolioTextStyles styles = widget.styles;
    final PortfolioViewModel viewModel = context.read<PortfolioViewModel>();
    final bool isWork = milestone.kind == CareerMilestoneKind.work;
    final bool isCompact = MediaQuery.sizeOf(context).width < 420;
    final double cardPadding = isCompact ? 14.0 : 20.0;
    final Color trackAccent = isWork ? colors.accent : colors.accentSecondary;

    final int totalBullets = milestone.highlights.length;
    final bool canCollapse = totalBullets > _collapsedBulletCount;
    final List<String> shownBullets = (_isExpanded || !canCollapse)
        ? milestone.highlights
        : milestone.highlights.take(_collapsedBulletCount).toList();
    final int remainingCount = totalBullets - _collapsedBulletCount;

    return RepaintBoundary(
      child: DecoratedBox(
        key: ValueKey<String>('milestone-card-${milestone.id}'),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.border),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(width: 4, color: trackAccent),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(cardPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _MilestoneHeaderRow(
                          milestone: milestone,
                          trackAccent: trackAccent,
                          colors: colors,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            _MetaPill(
                              label: milestone.periodLabel,
                              background: colors.surfaceMuted,
                              borderColor: colors.border,
                              style: styles.monoPlatform.copyWith(
                                color: colors.inkPrimary,
                              ),
                            ),
                            if (milestone.promotionBadge != null)
                              _MetaPill(
                                label: milestone.promotionBadge!,
                                background: colors.badgeBg,
                                borderColor: trackAccent.withValues(
                                  alpha: 0.35,
                                ),
                                style: styles.monoTag.copyWith(
                                  color: colors.badgeText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            Semantics(
                              hint:
                                  'Opens official ${milestone.organization} website',
                              child: OutlinedButton.icon(
                                key: ValueKey<String>(
                                  'org-link-${milestone.id}',
                                ),
                                onPressed: () => unawaited(
                                  viewModel.openExternalLink(
                                    milestone.organizationUrl,
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.open_in_new_rounded,
                                  size: 14,
                                ),
                                label: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: isCompact ? 150 : 280,
                                  ),
                                  child: Text(
                                    milestone.organization,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: colors.inkPrimary,
                                  backgroundColor: colors.surfaceMuted,
                                  side: BorderSide(color: colors.border),
                                  minimumSize: const Size(48, 48),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  textStyle: styles.monoTag.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          milestone.summary,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: colors.inkPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                        const SizedBox(height: 10),
                        for (final String bullet in shownBullets)
                          _BulletLine(
                            text: bullet,
                            accent: trackAccent,
                            colors: colors,
                          ),
                        if (canCollapse)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: TextButton.icon(
                              key: ValueKey<String>(
                                'toggle-highlights-${milestone.id}',
                              ),
                              onPressed: () =>
                                  setState(() => _isExpanded = !_isExpanded),
                              icon: Icon(
                                _isExpanded
                                    ? Icons.expand_less_rounded
                                    : Icons.expand_more_rounded,
                                size: 18,
                              ),
                              label: Text(
                                _isExpanded
                                    ? 'Show less'
                                    : 'Show $remainingCount more highlights',
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor: colors.accent,
                                minimumSize: const Size(48, 48),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MilestoneHeaderRow extends StatelessWidget {
  final CareerMilestone milestone;
  final Color trackAccent;
  final PortfolioColors colors;

  const new({
    required this.milestone,
    required this.trackAccent,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final bool isCompact = MediaQuery.sizeOf(context).width < 420;
    final double logoSize = isCompact ? 40.0 : 48.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: logoSize,
          height: logoSize,
          padding: EdgeInsets.all(isCompact ? 5 : 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.border),
          ),
          child: Image.asset(
            milestone.logoAssetPath,
            fit: BoxFit.contain,
            semanticLabel: '${milestone.organization} logo',
          ),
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
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: trackAccent,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
              const SizedBox(height: 3),
              Text(
                milestone.organizationSubtitle,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetaPill extends StatelessWidget {
  final String label;
  final Color background;
  final Color borderColor;
  final TextStyle style;

  const new({
    required this.label,
    required this.background,
    required this.borderColor,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor),
      ),
      child: Text(label, style: style),
    );
  }
}

class _BulletLine extends StatelessWidget {
  final String text;
  final Color accent;
  final PortfolioColors colors;

  const new({required this.text, required this.accent, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: HighlightedText(
              text: text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
