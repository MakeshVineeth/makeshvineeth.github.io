import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../domain/models/project_entry.dart';
import '../../../../../domain/models/project_screenshot.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import '../../../../core/widgets/carousel_scroll_behavior.dart';
import '../../../../core/widgets/smooth_asset_image.dart';
import '../../../../core/widgets/zoomable_image_viewer.dart';

/// Interactive modal gallery displaying zoomable screenshots for a [ProjectEntry].
class ProjectScreenshotGalleryDialog extends StatefulWidget {
  /// Project whose bundled screenshots are displayed in the gallery.
  final ProjectEntry project;

  /// Zero-based index of the screenshot shown when the gallery opens.
  final int initialIndex;

  /// Callback invoked when the visitor chooses to open the live project link.
  final VoidCallback onOpenProject;

  /// Creates a [ProjectScreenshotGalleryDialog].
  const new({
    required this.project,
    required this.onOpenProject,
    this.initialIndex = 0,
    super.key,
  });

  /// Opens the screenshot lightbox dialog for [project].
  static Future<void> show(
    BuildContext context, {
    required ProjectEntry project,
    required VoidCallback onOpenProject,
    int initialIndex = 0,
  }) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return ProjectScreenshotGalleryDialog(
          project: project,
          initialIndex: initialIndex,
          onOpenProject: onOpenProject,
        );
      },
    );
  }

  @override
  State<ProjectScreenshotGalleryDialog> createState() =>
      _ProjectScreenshotGalleryDialogState();
}

class _ProjectScreenshotGalleryDialogState
    extends State<ProjectScreenshotGalleryDialog> {
  late final PageController _pageController;
  final TransformationController _zoomController = TransformationController();
  bool _isInitialized = false;
  int _currentIndex = 0;
  double _zoomScale = 1.0;
  Size _viewportSize = Size.zero;

  @override
  void initState() {
    super.initState();
    _zoomController.addListener(_onTransformChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final int count = widget.project
        .screenshotsForBrightness(isDark: isDark)
        .length;
    final int clamped = count == 0
        ? 0
        : (_isInitialized ? _currentIndex : widget.initialIndex).clamp(
            0,
            count - 1,
          );
    if (!_isInitialized) {
      _currentIndex = clamped;
      _pageController = PageController(initialPage: clamped);
      _isInitialized = true;
    } else if (clamped != _currentIndex) {
      _currentIndex = clamped;
      ZoomableImageViewer.resetZoom(_zoomController);
      if (_pageController.hasClients) {
        _pageController.jumpToPage(clamped);
      }
    }
  }

  @override
  void dispose() {
    _zoomController
      ..removeListener(_onTransformChanged)
      ..dispose();
    if (_isInitialized) {
      _pageController.dispose();
    }
    super.dispose();
  }

  void _onTransformChanged() {
    final double next = _zoomController.value.getMaxScaleOnAxis();
    if ((next - _zoomScale).abs() > 0.01 && mounted) {
      setState(() => _zoomScale = next);
    }
  }

  void _adjustZoom(double delta) {
    ZoomableImageViewer.stepZoom(
      _zoomController,
      focalPoint: _viewportSize.center(Offset.zero),
      delta: delta,
    );
  }

  void _resetZoom() => ZoomableImageViewer.resetZoom(_zoomController);

  void _stepPage(int delta) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final int count = widget.project
        .screenshotsForBrightness(isDark: isDark)
        .length;
    if (count <= 1) {
      return;
    }
    final int targetIndex = (_currentIndex + delta).clamp(0, count - 1);
    if (targetIndex == _currentIndex) {
      return;
    }
    _resetZoom();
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

  void _handlePageChanged(int index) {
    _resetZoom();
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final PortfolioTextStyles monoStyles = PortfolioTextStyles.of(context);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final List<ProjectScreenshot> screenshots = widget.project
        .screenshotsForBrightness(isDark: isDark);
    if (screenshots.isEmpty) {
      return const SizedBox.shrink();
    }
    final int safeIndex = _currentIndex.clamp(0, screenshots.length - 1);
    final ProjectScreenshot currentShot = screenshots[safeIndex];
    final bool hasMultiple = screenshots.length > 1;
    final bool isCompact = MediaQuery.sizeOf(context).width < 600;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _stepPage(-1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _stepPage(1),
        const SingleActivator(LogicalKeyboardKey.equal): () => _adjustZoom(0.4),
        const SingleActivator(LogicalKeyboardKey.add): () => _adjustZoom(0.4),
        const SingleActivator(LogicalKeyboardKey.minus): () =>
            _adjustZoom(-0.4),
        const SingleActivator(LogicalKeyboardKey.digit0): _resetZoom,
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
      },
      child: Focus(
        autofocus: true,
        child: Dialog(
          backgroundColor: colors.surface,
          insetPadding: EdgeInsets.symmetric(
            horizontal: isCompact ? 12 : 16,
            vertical: isCompact ? 16 : 20,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: colors.border),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 940,
              maxHeight: MediaQuery.sizeOf(context).height * 0.9,
            ),
            child: Padding(
              padding: EdgeInsets.all(isCompact ? 14 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _GalleryHeader(
                    title: widget.project.title,
                    currentIndex: safeIndex,
                    totalCount: screenshots.length,
                    colors: colors,
                    counterStyle: monoStyles.monoPlatform,
                    onClose: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        'Pinch or double-tap to zoom',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.inkSecondary),
                      ),
                      ZoomControlsBar(
                        keyPrefix: 'gallery-zoom',
                        scale: _zoomScale,
                        colors: colors,
                        textStyle: monoStyles.monoTag,
                        onZoomOut: () => _adjustZoom(-0.4),
                        onReset: _resetZoom,
                        onZoomIn: () => _adjustZoom(0.4),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: LayoutBuilder(
                      builder:
                          (BuildContext context, BoxConstraints constraints) {
                            _viewportSize = constraints.biggest;
                            return _GalleryViewport(
                              pageController: _pageController,
                              zoomController: _zoomController,
                              isZoomed: _zoomScale > 1.02,
                              projectTitle: widget.project.title,
                              screenshots: screenshots,
                              currentIndex: safeIndex,
                              hasMultiple: hasMultiple,
                              colors: colors,
                              onPageChanged: _handlePageChanged,
                              onPrevious: () => _stepPage(-1),
                              onNext: () => _stepPage(1),
                            );
                          },
                    ),
                  ),
                  const SizedBox(height: 14),
                  _GalleryFooter(
                    caption: currentShot.caption,
                    currentIndex: safeIndex,
                    totalCount: screenshots.length,
                    platformLabel: widget.project.platformLabel,
                    colors: colors,
                    onOpenProject: widget.onOpenProject,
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

class _GalleryHeader extends StatelessWidget {
  final String title;
  final int currentIndex;
  final int totalCount;
  final PortfolioColors colors;
  final TextStyle counterStyle;
  final VoidCallback onClose;

  const new({
    required this.title,
    required this.currentIndex,
    required this.totalCount,
    required this.colors,
    required this.counterStyle,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: colors.inkPrimary),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: colors.surfaceMuted,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: colors.border),
          ),
          child: Text(
            '${currentIndex + 1} / $totalCount',
            key: const ValueKey<String>('gallery-counter'),
            style: counterStyle.copyWith(color: colors.inkPrimary),
          ),
        ),
        const SizedBox(width: 6),
        IconButton(
          key: const ValueKey<String>('gallery-close-button'),
          tooltip: 'Close screenshots',
          onPressed: onClose,
          icon: Icon(Icons.close_rounded, color: colors.inkPrimary),
          style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
        ),
      ],
    );
  }
}

class _GalleryViewport extends StatelessWidget {
  final PageController pageController;
  final TransformationController zoomController;
  final bool isZoomed;
  final String projectTitle;
  final List<ProjectScreenshot> screenshots;
  final int currentIndex;
  final bool hasMultiple;
  final PortfolioColors colors;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const new({
    required this.pageController,
    required this.zoomController,
    required this.isZoomed,
    required this.projectTitle,
    required this.screenshots,
    required this.currentIndex,
    required this.hasMultiple,
    required this.colors,
    required this.onPageChanged,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            ScrollConfiguration(
              behavior: const CarouselScrollBehavior(),
              child: PageView.builder(
                controller: pageController,
                physics: isZoomed ? const NeverScrollableScrollPhysics() : null,
                itemCount: screenshots.length,
                onPageChanged: onPageChanged,
                itemBuilder: (BuildContext context, int index) {
                  final ProjectScreenshot shot = screenshots[index];
                  return ZoomableImageViewer(
                    controller: zoomController,
                    boundaryMargin: const EdgeInsets.all(20),
                    semanticLabel: '$projectTitle: ${shot.caption}',
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: SmoothAssetImage(
                        assetPath: shot.assetPath,
                        fit: BoxFit.contain,
                        semanticLabel: '$projectTitle: ${shot.caption}',
                        placeholderColor: colors.surfaceMuted,
                      ),
                    ),
                  );
                },
              ),
            ),
            if (hasMultiple && !isZoomed) ...<Widget>[
              Positioned(
                left: 10,
                child: _GalleryNavButton(
                  buttonKey: const ValueKey<String>('gallery-prev-button'),
                  icon: Icons.chevron_left_rounded,
                  tooltip: 'Previous screenshot',
                  enabled: currentIndex > 0,
                  colors: colors,
                  onPressed: currentIndex > 0 ? onPrevious : null,
                ),
              ),
              Positioned(
                right: 10,
                child: _GalleryNavButton(
                  buttonKey: const ValueKey<String>('gallery-next-button'),
                  icon: Icons.chevron_right_rounded,
                  tooltip: 'Next screenshot',
                  enabled: currentIndex < screenshots.length - 1,
                  colors: colors,
                  onPressed: currentIndex < screenshots.length - 1
                      ? onNext
                      : null,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GalleryNavButton extends StatelessWidget {
  final Key buttonKey;
  final IconData icon;
  final String tooltip;
  final bool enabled;
  final PortfolioColors colors;
  final VoidCallback? onPressed;

  const new({
    required this.buttonKey,
    required this.icon,
    required this.tooltip,
    required this.enabled,
    required this.colors,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: buttonKey,
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(
        icon,
        color: enabled
            ? colors.inkPrimary
            : colors.inkSecondary.withValues(alpha: 0.45),
      ),
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        backgroundColor: colors.surface.withValues(alpha: 0.92),
        disabledBackgroundColor: colors.surface.withValues(alpha: 0.55),
        side: BorderSide(color: colors.border),
      ),
    );
  }
}

class _GalleryFooter extends StatelessWidget {
  final String caption;
  final int currentIndex;
  final int totalCount;
  final String platformLabel;
  final PortfolioColors colors;
  final VoidCallback onOpenProject;

  const new({
    required this.caption,
    required this.currentIndex,
    required this.totalCount,
    required this.platformLabel,
    required this.colors,
    required this.onOpenProject,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 12,
      children: <Widget>[
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            caption,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.inkSecondary),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (totalCount > 1) ...<Widget>[
              ExcludeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List<Widget>.generate(totalCount, (int index) {
                    final bool active = index == currentIndex;
                    return Container(
                      width: active ? 18 : 7,
                      height: 7,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        color: active ? colors.accent : colors.borderHover,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(width: 10),
            ],
            FilledButton.icon(
              onPressed: onOpenProject,
              icon: const Icon(Icons.open_in_new_rounded, size: 17),
              label: Text('Open on $platformLabel'),
              style: FilledButton.styleFrom(
                backgroundColor: colors.accent,
                foregroundColor: colors.surface,
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
