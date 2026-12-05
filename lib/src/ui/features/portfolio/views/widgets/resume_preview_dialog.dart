import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../domain/models/release_metadata.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import '../../../../core/widgets/smooth_asset_image.dart';
import '../../../../core/widgets/zoomable_image_viewer.dart';

/// In-app pop-up Resume PDF viewer defaulting to 100% fit-to-width readability.
class ResumePreviewDialog extends StatefulWidget {
  /// Metadata containing bundled resume page images and direct download URL.
  final ReleaseMetadata releaseMetadata;

  /// Callback invoked when the visitor triggers PDF file download.
  final VoidCallback onDownloadPdf;

  /// Optional callback invoked when the visitor shares the resume link.
  final VoidCallback? onShareResume;

  /// Creates a [ResumePreviewDialog].
  const new({
    required this.releaseMetadata,
    required this.onDownloadPdf,
    this.onShareResume,
    super.key,
  });

  /// Opens the in-app Fit-to-Width PDF resume preview modal.
  static Future<void> show(
    BuildContext context, {
    required ReleaseMetadata releaseMetadata,
    required VoidCallback onDownloadPdf,
    VoidCallback? onShareResume,
  }) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => ResumePreviewDialog(
        releaseMetadata: releaseMetadata,
        onDownloadPdf: onDownloadPdf,
        onShareResume: onShareResume,
      ),
    );
  }

  @override
  State<ResumePreviewDialog> createState() => _ResumePreviewDialogState();
}

class _ResumePreviewDialogState extends State<ResumePreviewDialog> {
  static const double _minScale = 0.75;
  static const double _maxScale = 3.5;

  final TransformationController _zoomController = TransformationController();
  double _zoomScale = 1.0;
  Size _viewportSize = Size.zero;

  @override
  void initState() {
    super.initState();
    _zoomController.addListener(_onTransformChanged);
  }

  @override
  void dispose() {
    _zoomController
      ..removeListener(_onTransformChanged)
      ..dispose();
    super.dispose();
  }

  void _onTransformChanged() {
    final double next = _zoomController.value.getMaxScaleOnAxis();
    if ((next - _zoomScale).abs() > 0.01 && mounted) {
      setState(() => _zoomScale = next);
    }
  }

  void _adjustZoom(double delta) {
    final Offset focal = Offset(
      _viewportSize.width / 2,
      _viewportSize.height * 0.25,
    );
    ZoomableImageViewer.stepZoom(
      _zoomController,
      focalPoint: focal,
      delta: delta,
      minScale: _minScale,
    );
  }

  void _resetZoom() => ZoomableImageViewer.resetZoom(_zoomController);

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final PortfolioTextStyles styles = PortfolioTextStyles.of(context);
    final Size screenSize = MediaQuery.sizeOf(context);
    final bool isCompact = screenSize.width < 600;
    final ReleaseMetadata meta = widget.releaseMetadata;
    final List<String> pages = meta.resumePreviewPages;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
        const SingleActivator(LogicalKeyboardKey.equal): () =>
            _adjustZoom(0.35),
        const SingleActivator(LogicalKeyboardKey.add): () => _adjustZoom(0.35),
        const SingleActivator(LogicalKeyboardKey.minus): () =>
            _adjustZoom(-0.35),
        const SingleActivator(LogicalKeyboardKey.digit0): _resetZoom,
      },
      child: Focus(
        autofocus: true,
        child: Dialog(
          backgroundColor: colors.surface,
          insetPadding: EdgeInsets.symmetric(
            horizontal: isCompact ? 10 : 20,
            vertical: isCompact ? 14 : 20,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: colors.border),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 960,
              maxHeight: screenSize.height * 0.92,
            ),
            child: Padding(
              padding: EdgeInsets.all(isCompact ? 14 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _ResumeDialogHeader(
                    fileName: meta.resumeFileName,
                    updatedLabel: meta.resumeUpdatedLabel,
                    scale: _zoomScale,
                    minScale: _minScale,
                    maxScale: _maxScale,
                    colors: colors,
                    styles: styles,
                    onZoomOut: () => _adjustZoom(-0.35),
                    onReset: _resetZoom,
                    onZoomIn: () => _adjustZoom(0.35),
                    onClose: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.surfaceMuted,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: colors.border),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: pages.isEmpty
                            ? _EmptyResumeNotice(
                                colors: colors,
                                onDownloadPdf: widget.onDownloadPdf,
                              )
                            : LayoutBuilder(
                                builder:
                                    (
                                      BuildContext context,
                                      BoxConstraints constraints,
                                    ) {
                                      _viewportSize = constraints.biggest;
                                      return ZoomableImageViewer(
                                        controller: _zoomController,
                                        constrained: false,
                                        minScale: _minScale,
                                        doubleTapScale: 1.85,
                                        boundaryMargin: const EdgeInsets.all(
                                          24,
                                        ),
                                        semanticLabel:
                                            'Resume PDF document preview',
                                        child: SizedBox(
                                          width: constraints.maxWidth,
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              for (
                                                int i = 0;
                                                i < pages.length;
                                                i++
                                              )
                                                Padding(
                                                  padding: EdgeInsets.only(
                                                    bottom:
                                                        i == pages.length - 1
                                                        ? 0
                                                        : 12,
                                                  ),
                                                  child: DecoratedBox(
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      boxShadow: <BoxShadow>[
                                                        BoxShadow(
                                                          color: colors
                                                              .inkPrimary
                                                              .withValues(
                                                                alpha: 0.08,
                                                              ),
                                                          blurRadius: 14,
                                                          offset: const Offset(
                                                            0,
                                                            4,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    child: SmoothAssetImage(
                                                      assetPath: pages[i],
                                                      fit: BoxFit.fitWidth,
                                                      semanticLabel:
                                                          'Resume page ${i + 1} of ${pages.length}',
                                                      placeholderColor:
                                                          colors.surfaceMuted,
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ResumeDialogFooter(
                    fileName: meta.resumeFileName,
                    updatedLabel: meta.resumeUpdatedLabel,
                    colors: colors,
                    styles: styles,
                    onDownloadPdf: widget.onDownloadPdf,
                    onShareResume: widget.onShareResume,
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

class _ResumeDialogHeader extends StatelessWidget {
  final String fileName;
  final String updatedLabel;
  final double scale;
  final double minScale;
  final double maxScale;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;
  final VoidCallback onZoomOut;
  final VoidCallback onReset;
  final VoidCallback onZoomIn;
  final VoidCallback onClose;

  const new({
    required this.fileName,
    required this.updatedLabel,
    required this.scale,
    required this.minScale,
    required this.maxScale,
    required this.colors,
    required this.styles,
    required this.onZoomOut,
    required this.onReset,
    required this.onZoomIn,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Resume Viewer',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(color: colors.inkPrimary),
                  ),
                  Text(
                    'Fit to width · Drag to scroll · Pinch or double-tap to zoom',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.inkSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              key: const ValueKey<String>('resume-viewer-close'),
              tooltip: 'Close resume viewer',
              onPressed: onClose,
              icon: Icon(Icons.close_rounded, color: colors.inkPrimary),
              style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: colors.badgeBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'Updated $updatedLabel',
                style: styles.monoTag.copyWith(
                  color: colors.badgeText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ZoomControlsBar(
              keyPrefix: 'resume-zoom',
              scale: scale,
              minScale: minScale,
              maxScale: maxScale,
              colors: colors,
              textStyle: styles.monoTag,
              onZoomOut: onZoomOut,
              onReset: onReset,
              onZoomIn: onZoomIn,
            ),
          ],
        ),
      ],
    );
  }
}

class _ResumeDialogFooter extends StatelessWidget {
  final String fileName;
  final String updatedLabel;
  final PortfolioColors colors;
  final PortfolioTextStyles styles;
  final VoidCallback onDownloadPdf;
  final VoidCallback? onShareResume;

  const new({
    required this.fileName,
    required this.updatedLabel,
    required this.colors,
    required this.styles,
    required this.onDownloadPdf,
    this.onShareResume,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 10,
      children: <Widget>[
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Text(
            '$fileName · $updatedLabel',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: styles.monoTag.copyWith(color: colors.inkSecondary),
          ),
        ),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            if (onShareResume != null)
              OutlinedButton.icon(
                key: const ValueKey<String>('resume-viewer-share'),
                onPressed: onShareResume,
                icon: const Icon(Icons.share_rounded, size: 18),
                label: const Text('Share'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
              ),
            FilledButton.icon(
              key: const ValueKey<String>('resume-viewer-download'),
              onPressed: onDownloadPdf,
              icon: const Icon(Icons.download_rounded, size: 18),
              label: const Text('Download PDF'),
              style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
            ),
          ],
        ),
      ],
    );
  }
}

class _EmptyResumeNotice extends StatelessWidget {
  final PortfolioColors colors;
  final VoidCallback onDownloadPdf;

  const new({required this.colors, required this.onDownloadPdf});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.picture_as_pdf_outlined,
              size: 42,
              color: colors.inkSecondary,
            ),
            const SizedBox(height: 12),
            Text(
              'Download the latest PDF copy directly.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.inkPrimary),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onDownloadPdf,
              icon: const Icon(Icons.download_rounded, size: 18),
              label: const Text('Download PDF'),
            ),
          ],
        ),
      ),
    );
  }
}
