import 'package:material_ui/material_ui.dart';

import '../../../../../domain/models/project_category.dart';
import '../../../../../domain/models/project_entry.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';

/// Interactive showcase card displaying a single [ProjectEntry].
class PortfolioProjectCard extends StatefulWidget {
  /// Project entity rendered inside this card.
  final ProjectEntry project;

  /// Callback invoked when the visitor activates the primary card link.
  final VoidCallback onTap;

  /// Optional callback invoked when the visitor activates the secondary link.
  final VoidCallback? onSecondaryTap;

  /// Whether card height is bounded by a fixed-extent grid cell.
  final bool boundedHeight;

  /// Creates a [PortfolioProjectCard].
  const new({
    required this.project,
    required this.onTap,
    this.onSecondaryTap,
    this.boundedHeight = false,
    super.key,
  });

  @override
  State<PortfolioProjectCard> createState() => _PortfolioProjectCardState();
}

class _PortfolioProjectCardState extends State<PortfolioProjectCard> {
  bool _isHovered = false;
  bool _isFocused = false;

  IconData _iconForCategory(ProjectCategory category) {
    return switch (category) {
      ProjectCategory.engineering => Icons.engineering_rounded,
      ProjectCategory.utilities => Icons.widgets_rounded,
      ProjectCategory.openSource => Icons.code_rounded,
      ProjectCategory.all => Icons.apps_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final PortfolioTextStyles monoStyles = PortfolioTextStyles.of(context);
    final ProjectEntry project = widget.project;
    final bool isHighlighted = _isHovered || _isFocused;
    final Duration transitionDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 120);

    return RepaintBoundary(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: AnimatedContainer(
          duration: transitionDuration,
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: isHighlighted
                ? colors.accentSoft.withValues(alpha: 0.25)
                : colors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isHighlighted ? colors.borderHover : colors.border,
              width: isHighlighted ? 1.5 : 1.0,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: widget.onTap,
              onFocusChange: (bool focused) =>
                  setState(() => _isFocused = focused),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Semantics(
                      label:
                          '${project.title}, ${project.platformLabel}. '
                          '${project.summary} Tags: ${project.tags.join(', ')}. '
                          'Opens external link.',
                      excludeSemantics: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _CardHeader(
                            icon: _iconForCategory(project.primaryCategory),
                            platformLabel: project.platformLabel,
                            isHovered: isHighlighted,
                            colors: colors,
                            platformStyle: monoStyles.monoPlatform,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            project.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(color: colors.inkPrimary),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            project.summary,
                            maxLines: widget.boundedHeight ? 3 : null,
                            overflow: widget.boundedHeight
                                ? TextOverflow.ellipsis
                                : null,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    if (widget.boundedHeight)
                      const Spacer()
                    else
                      const SizedBox(height: 14),
                    _CardFooter(
                      project: project,
                      colors: colors,
                      tagStyle: monoStyles.monoTag,
                      onSecondaryTap: widget.onSecondaryTap,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardHeader extends StatelessWidget {
  final IconData icon;
  final String platformLabel;
  final bool isHovered;
  final PortfolioColors colors;
  final TextStyle platformStyle;

  const new({
    required this.icon,
    required this.platformLabel,
    required this.isHovered,
    required this.colors,
    required this.platformStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: colors.badgeBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: colors.badgeText),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: colors.surfaceMuted,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(platformLabel, style: platformStyle),
        ),
        const Spacer(),
        Icon(
          Icons.arrow_outward_rounded,
          size: 18,
          color: isHovered ? colors.accent : colors.inkSecondary,
        ),
      ],
    );
  }
}

class _CardFooter extends StatelessWidget {
  final ProjectEntry project;
  final PortfolioColors colors;
  final TextStyle tagStyle;
  final VoidCallback? onSecondaryTap;

  const new({
    required this.project,
    required this.colors,
    required this.tagStyle,
    this.onSecondaryTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: ExcludeSemantics(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: project.tags
                  .take(2)
                  .map(
                    (String tag) =>
                        _TagChip(tag: tag, colors: colors, tagStyle: tagStyle),
                  )
                  .toList(growable: false),
            ),
          ),
        ),
        if (project.hasSecondaryLink && onSecondaryTap != null) ...<Widget>[
          const SizedBox(width: 8),
          Semantics(
            hint: 'Opens ${project.secondaryLabel} link',
            child: OutlinedButton(
              key: ValueKey<String>('secondary-link-${project.id}'),
              onPressed: onSecondaryTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.accent,
                side: BorderSide(color: colors.accent.withValues(alpha: 0.35)),
                minimumSize: const Size(48, 40),
                tapTargetSize: MaterialTapTargetSize.padded,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                textStyle: tagStyle.copyWith(fontWeight: FontWeight.w600),
              ),
              child: Text(project.secondaryLabel!),
            ),
          ),
        ],
      ],
    );
  }
}

class _TagChip extends StatelessWidget {
  final String tag;
  final PortfolioColors colors;
  final TextStyle tagStyle;

  const new({required this.tag, required this.colors, required this.tagStyle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.border),
      ),
      child: Text(tag, style: tagStyle),
    );
  }
}
