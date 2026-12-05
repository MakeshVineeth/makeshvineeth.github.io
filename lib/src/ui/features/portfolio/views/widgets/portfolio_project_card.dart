import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../../domain/models/project_category.dart';
import '../../../../../domain/models/project_entry.dart';
import '../../../../../domain/models/project_screenshot.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import '../../../../core/widgets/carousel_scroll_behavior.dart';
import '../../../../core/widgets/highlighted_text.dart';
import '../../../../core/widgets/smooth_asset_image.dart';

/// Interactive showcase card displaying a single [ProjectEntry].
class PortfolioProjectCard extends StatefulWidget {
  /// Project entity rendered inside this card.
  final ProjectEntry project;

  /// Callback invoked when the visitor activates the primary card link.
  final VoidCallback onTap;

  /// Optional callback invoked when the visitor activates the secondary link.
  final VoidCallback? onSecondaryTap;

  /// Optional callback receiving the active slide index when the preview is tapped.
  final ValueChanged<int>? onPreviewTap;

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
                    onPreviewTap: widget.onPreviewTap,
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
                  HighlightedText(
                    text: project.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(color: colors.inkPrimary),
                  ),
                  const SizedBox(height: 6),
                  HighlightedText(
                    text: project.summary,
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

class _CardScreenshotPreview extends StatefulWidget {
  final ProjectEntry project;
  final List<ProjectScreenshot> screenshots;
  final bool boundedHeight;
  final PortfolioColors colors;
  final TextStyle badgeStyle;
  final ValueChanged<int>? onPreviewTap;

  const new({
    required this.project,
    required this.screenshots,
    required this.boundedHeight,
    required this.colors,
    required this.badgeStyle,
    required this.onPreviewTap,
  });

  @override
  State<_CardScreenshotPreview> createState() => _CardScreenshotPreviewState();
}

class _CardScreenshotPreviewState extends State<_CardScreenshotPreview> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void didUpdateWidget(_CardScreenshotPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.project.id != widget.project.id) {
      _currentIndex = 0;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
      return;
    }
    if (widget.screenshots.isEmpty) {
      _currentIndex = 0;
      return;
    }
    final int clamped = _currentIndex.clamp(0, widget.screenshots.length - 1);
    if (clamped != _currentIndex) {
      _currentIndex = clamped;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(clamped);
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _stepPage(int delta) {
    final int count = widget.screenshots.length;
    if (count <= 1) {
      return;
    }
    final int targetIndex = (_currentIndex + delta).clamp(0, count - 1);
    if (targetIndex == _currentIndex) {
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _pageController.jumpToPage(targetIndex);
      return;
    }
    unawaited(
      _pageController.animateToPage(
        targetIndex,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int count = widget.screenshots.length;
    final int safeIndex = _currentIndex.clamp(0, count - 1);
    final bool hasMultiple = count > 1;
    final String countLabel = count == 1
        ? '1 screen'
        : '${safeIndex + 1} / $count';

    final Widget pager = ScrollConfiguration(
      behavior: const CarouselScrollBehavior(),
      child: PageView.builder(
        key: ValueKey<String>('card-screenshot-pager-${widget.project.id}'),
        controller: _pageController,
        itemCount: count,
        onPageChanged: (int index) => setState(() => _currentIndex = index),
        itemBuilder: (BuildContext context, int index) {
          final ProjectScreenshot shot = widget.screenshots[index];
          return SmoothAssetImage(
            assetPath: shot.assetPath,
            alignment: shot.alignTop ? Alignment.topCenter : Alignment.center,
            cacheWidth: 640,
            excludeFromSemantics: true,
            placeholderColor: widget.colors.surfaceMuted,
          );
        },
      ),
    );

    final Widget mediaStack = ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned.fill(
            child: Semantics(
              button: widget.onPreviewTap != null,
              label:
                  'Open ${widget.project.title} screenshots '
                  '(${safeIndex + 1} of $count)',
              child: GestureDetector(
                key: ValueKey<String>(
                  'preview-screenshots-${widget.project.id}',
                ),
                behavior: HitTestBehavior.opaque,
                onTap: widget.onPreviewTap == null
                    ? null
                    : () => widget.onPreviewTap!(safeIndex),
                child: pager,
              ),
            ),
          ),
          if (hasMultiple && safeIndex > 0)
            Positioned(
              left: 6,
              child: _CardCarouselButton(
                buttonKey: ValueKey<String>('card-prev-${widget.project.id}'),
                icon: Icons.chevron_left_rounded,
                tooltip: 'Previous ${widget.project.title} screenshot',
                colors: widget.colors,
                onPressed: () => _stepPage(-1),
              ),
            ),
          if (hasMultiple && safeIndex < count - 1)
            Positioned(
              right: 6,
              child: _CardCarouselButton(
                buttonKey: ValueKey<String>('card-next-${widget.project.id}'),
                icon: Icons.chevron_right_rounded,
                tooltip: 'Next ${widget.project.title} screenshot',
                colors: widget.colors,
                onPressed: () => _stepPage(1),
              ),
            ),
          if (hasMultiple)
            Positioned(
              left: 10,
              bottom: 10,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: _CardCarouselDots(
                    count: count,
                    currentIndex: safeIndex,
                    colors: widget.colors,
                  ),
                ),
              ),
            ),
          Positioned(
            right: 10,
            bottom: 10,
            child: IgnorePointer(
              child: _CardPreviewBadge(
                counterKey: ValueKey<String>(
                  'card-counter-${widget.project.id}',
                ),
                label: countLabel,
                colors: widget.colors,
                badgeStyle: widget.badgeStyle,
              ),
            ),
          ),
        ],
      ),
    );

    if (widget.boundedHeight) {
      return SizedBox(height: 172, width: double.infinity, child: mediaStack);
    }
    return AspectRatio(aspectRatio: 16 / 10, child: mediaStack);
  }
}

class _CardCarouselButton extends StatelessWidget {
  final Key buttonKey;
  final IconData icon;
  final String tooltip;
  final PortfolioColors colors;
  final VoidCallback onPressed;

  const new({
    required this.buttonKey,
    required this.icon,
    required this.tooltip,
    required this.colors,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: buttonKey,
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, color: colors.inkPrimary),
      style: IconButton.styleFrom(
        iconSize: 22,
        minimumSize: const Size(48, 48),
        backgroundColor: colors.surface.withValues(alpha: 0.92),
        side: BorderSide(color: colors.border),
      ),
    );
  }
}

class _CardCarouselDots extends StatelessWidget {
  final int count;
  final int currentIndex;
  final PortfolioColors colors;

  const new({
    required this.count,
    required this.currentIndex,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List<Widget>.generate(count, (int index) {
          final bool active = index == currentIndex;
          return Container(
            width: active ? 14 : 6,
            height: 6,
            margin: EdgeInsets.only(right: index == count - 1 ? 0 : 4),
            decoration: BoxDecoration(
              color: active ? colors.accent : colors.borderHover,
              borderRadius: BorderRadius.circular(999),
            ),
          );
        }),
      ),
    );
  }
}

class _CardPreviewBadge extends StatelessWidget {
  final Key counterKey;
  final String label;
  final PortfolioColors colors;
  final TextStyle badgeStyle;

  const new({
    required this.counterKey,
    required this.label,
    required this.colors,
    required this.badgeStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.open_in_full_rounded, size: 12, color: colors.inkPrimary),
          const SizedBox(width: 5),
          Text(
            label,
            key: counterKey,
            style: badgeStyle.copyWith(
              color: colors.inkPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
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
                        (String tag) => _TagChip(
                          tag: tag,
                          colors: colors,
                          tagStyle: tagStyle,
                        ),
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
                    side: BorderSide(
                      color: colors.accent.withValues(alpha: 0.35),
                    ),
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
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ExcludeSemantics(
              child: Icon(
                Icons.schedule_rounded,
                size: 12,
                color: colors.inkSecondary,
              ),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                'Updated ${project.lastUpdatedLabel}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tagStyle.copyWith(color: colors.inkSecondary),
              ),
            ),
          ],
        ),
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
