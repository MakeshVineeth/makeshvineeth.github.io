import 'package:material_ui/material_ui.dart';

import '../../../../../domain/models/project_category.dart';
import '../../../../../domain/models/project_entry.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';

/// Interactive showcase card displaying a single [ProjectEntry].
class PortfolioProjectCard extends StatefulWidget {
  /// Project entity rendered inside this card.
  final ProjectEntry project;

  /// Callback invoked when the visitor activates the card.
  final VoidCallback onTap;

  /// Creates a [PortfolioProjectCard].
  const new({required this.project, required this.onTap, super.key});

  @override
  State<PortfolioProjectCard> createState() => _PortfolioProjectCardState();
}

class _PortfolioProjectCardState extends State<PortfolioProjectCard> {
  bool _isHovered = false;
  bool _isFocused = false;

  IconData _iconForCategory(ProjectCategory category) {
    return switch (category) {
      ProjectCategory.mobileApps => Icons.phone_android_rounded,
      ProjectCategory.webApps => Icons.language_rounded,
      ProjectCategory.openSource => Icons.code_rounded,
      ProjectCategory.all => Icons.apps_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final ProjectEntry project = widget.project;
    final bool isHighlighted = _isHovered || _isFocused;
    final Duration transitionDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: transitionDuration,
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isHighlighted ? colors.borderHover : colors.border,
            width: isHighlighted ? 1.5 : 1.0,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: colors.inkPrimary.withValues(
                alpha: isHighlighted ? 0.08 : 0.03,
              ),
              blurRadius: isHighlighted ? 20 : 8,
              offset: Offset(0, isHighlighted ? 8 : 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: widget.onTap,
            onFocusChange: (bool focused) =>
                setState(() => _isFocused = focused),
            child: Semantics(
              label:
                  '${project.title}, ${project.platformLabel}. '
                  '${project.summary} Tags: ${project.tags.join(', ')}. '
                  'Opens external link.',
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _CardHeader(
                      icon: _iconForCategory(project.category),
                      platformLabel: project.platformLabel,
                      isHovered: isHighlighted,
                      colors: colors,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      project.title,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(color: colors.inkPrimary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      project.summary,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: project.tags
                          .map(
                            (String tag) => _TagChip(tag: tag, colors: colors),
                          )
                          .toList(growable: false),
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

  const new({
    required this.icon,
    required this.platformLabel,
    required this.isHovered,
    required this.colors,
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
          child: Text(
            platformLabel,
            style: PortfolioTypography.mono(
              color: colors.inkSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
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

class _TagChip extends StatelessWidget {
  final String tag;
  final PortfolioColors colors;

  const new({required this.tag, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.border),
      ),
      child: Text(
        tag,
        style: PortfolioTypography.mono(
          color: colors.inkSecondary,
          fontSize: 11,
        ),
      ),
    );
  }
}
