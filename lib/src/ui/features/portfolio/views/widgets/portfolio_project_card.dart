import 'package:material_ui/material_ui.dart';

import '../../../../../domain/models/project_category.dart';
import '../../../../../domain/models/project_entry.dart';
import '../../../../../domain/models/project_screenshot.dart';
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

  /// Optional callback invoked when the visitor taps the screenshot preview.
  final VoidCallback? onPreviewTap;

  /// Whether card height is bounded by a fixed-extent grid cell.
  final bool boundedHeight;

  /// Creates a [PortfolioProjectCard].
  const new({
    required this.project,
    required this.onTap,
    this.onSecondaryTap,
    this.onPreviewTap,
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
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final List<ProjectScreenshot> activeScreenshots = project
        .screenshotsForBrightness(isDark: isDark);
    final bool hasPreview = activeScreenshots.isNotEmpty;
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (hasPreview) ...<Widget>[
                  _CardScreenshotPreview(
                    project: project,
                    screenshots: activeScreenshots,
                    boundedHeight: widget.boundedHeight,
                    colors: colors,
                    badgeStyle: monoStyles.monoTag,
                    onTap: widget.onPreviewTap,
                  ),
                  Divider(height: 1, thickness: 1, color: colors.border),
                ],
                if (widget.boundedHeight)
                  Expanded(
                    child: _buildCardBody(
                      context,
                      project,
                      colors,
                      monoStyles,
                      isHighlighted,
                      hasPreview: hasPreview,
                    ),
                  )
                else
                  _buildCardBody(
                    context,
                    project,
                    colors,
                    monoStyles,
                    isHighlighted,
                    hasPreview: hasPreview,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardBody(
    BuildContext context,
    ProjectEntry project,
    PortfolioColors colors,
    PortfolioTextStyles monoStyles,
    bool isHighlighted, {
    required bool hasPreview,
  }) {
    final BorderRadius inkRadius = hasPreview
        ? const BorderRadius.vertical(bottom: Radius.circular(18))
        : BorderRadius.circular(18);
    final int? summaryMaxLines = widget.boundedHeight
        ? (hasPreview ? 3 : 6)
        : null;

    return InkWell(
      borderRadius: inkRadius,
      onTap: widget.onTap,
      onFocusChange: (bool focused) => setState(() => _isFocused = focused),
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
                    maxLines: summaryMaxLines,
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
              maxTags: hasPreview ? 2 : 3,
              colors: colors,
              tagStyle: monoStyles.monoTag,
              onSecondaryTap: widget.onSecondaryTap,
            ),
          ],
        ),
      ),
    );
  }
}

class _CardScreenshotPreview extends StatelessWidget {
  final ProjectEntry project;
  final List<ProjectScreenshot> screenshots;
  final bool boundedHeight;
  final PortfolioColors colors;
  final TextStyle badgeStyle;
  final VoidCallback? onTap;

  const new({
    required this.project,
    required this.screenshots,
    required this.boundedHeight,
    required this.colors,
    required this.badgeStyle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final int count = screenshots.length;
    final String assetPath = screenshots.first.assetPath;
    final String countLabel = count == 1 ? '1 screen' : '$count screens';
    final Widget image = ColoredBox(
      color: colors.surfaceMuted,
      child: Image.asset(
        assetPath,
        fit: BoxFit.cover,
        cacheWidth: 640,
        gaplessPlayback: true,
        excludeFromSemantics: true,
      ),
    );

    final Widget framedMedia = boundedHeight
        ? SizedBox(height: 172, width: double.infinity, child: image)
        : AspectRatio(aspectRatio: 16 / 10, child: image);

    return Semantics(
      button: onTap != null,
      label: 'Preview ${project.title} screenshots ($count)',
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
        child: Stack(
          children: <Widget>[
            framedMedia,
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: ValueKey<String>('preview-screenshots-${project.id}'),
                  onTap: onTap,
                ),
              ),
            ),
            Positioned(
              right: 10,
              bottom: 10,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.photo_library_outlined,
                        size: 13,
                        color: colors.inkPrimary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        countLabel,
                        style: badgeStyle.copyWith(
                          color: colors.inkPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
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
  final int maxTags;
  final PortfolioColors colors;
  final TextStyle tagStyle;
  final VoidCallback? onSecondaryTap;

  const new({
    required this.project,
    required this.maxTags,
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
                  .take(maxTags)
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
