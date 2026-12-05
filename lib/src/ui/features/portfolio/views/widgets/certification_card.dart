import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../domain/models/certification_entry.dart';
import '../../../../core/theme/portfolio_palette.dart';
import '../../../../core/theme/portfolio_typography.dart';
import '../../../../core/widgets/highlighted_text.dart';
import '../../../../core/widgets/smooth_asset_image.dart';
import '../../../../core/widgets/zoomable_image_viewer.dart';

/// Card presenting a verified [CertificationEntry] with thumbnail zoom and link.
class CertificationCard extends StatelessWidget {
  /// Certification record rendered in this card.
  final CertificationEntry certification;

  /// Active theme palette.
  final PortfolioColors colors;

  /// Active secondary typography styles.
  final PortfolioTextStyles styles;

  /// Callback invoked when the visitor opens the external verification link.
  final VoidCallback? onVerifyCredential;

  /// Creates a [CertificationCard].
  const new({
    required this.certification,
    required this.colors,
    required this.styles,
    this.onVerifyCredential,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final String? imagePath = certification.imageAssetPath;
    final bool hasCredentialUrl =
        certification.credentialUrl != null && onVerifyCredential != null;

    return RepaintBoundary(
      child: DecoratedBox(
        key: ValueKey<String>('cert-card-${certification.id}'),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (imagePath != null) ...<Widget>[
              Semantics(
                button: true,
                label: 'Preview ${certification.title} certificate',
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(17),
                  ),
                  child: Stack(
                    children: <Widget>[
                      SizedBox(
                        height: 172,
                        width: double.infinity,
                        child: ColoredBox(
                          color: colors.surfaceMuted,
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: colors.border.withValues(alpha: 0.7),
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(7),
                                child: SmoothAssetImage(
                                  assetPath: imagePath,
                                  fit: BoxFit.contain,
                                  cacheWidth: 640,
                                  excludeFromSemantics: true,
                                  placeholderColor: colors.surfaceMuted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            key: ValueKey<String>(
                              'cert-preview-${certification.id}',
                            ),
                            onTap: () => CertificationPreviewDialog.show(
                              context,
                              certification: certification,
                              onVerifyCredential: onVerifyCredential,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 10,
                        bottom: 10,
                        child: IgnorePointer(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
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
                                  Icons.open_in_full_rounded,
                                  size: 12,
                                  color: colors.inkPrimary,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'View cert',
                                  style: styles.monoTag.copyWith(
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
              ),
              Divider(height: 1, thickness: 1, color: colors.border),
            ],
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: colors.badgeBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.workspace_premium_rounded,
                          size: 19,
                          color: colors.badgeText,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            HighlightedText(
                              text: certification.title,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    fontSize: 15.5,
                                    color: colors.inkPrimary,
                                  ),
                            ),
                            const SizedBox(height: 3),
                            HighlightedText(
                              text: certification.issuer,
                              style: styles.monoTag.copyWith(
                                color: colors.inkSecondary,
                              ),
                            ),
                            if (certification.issuedDate != null) ...<Widget>[
                              const SizedBox(height: 2),
                              Text(
                                certification.issuedDate!,
                                style: styles.monoTag.copyWith(
                                  color: colors.accent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (hasCredentialUrl) ...<Widget>[
                    const SizedBox(height: 14),
                    Semantics(
                      hint: 'Opens official credential verification page',
                      child: OutlinedButton.icon(
                        key: ValueKey<String>('cert-link-${certification.id}'),
                        onPressed: onVerifyCredential,
                        icon: const Icon(Icons.open_in_new_rounded, size: 15),
                        label: Text(
                          certification.credentialLabel ?? 'Verify credential',
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.accent,
                          side: BorderSide(
                            color: colors.accent.withValues(alpha: 0.35),
                          ),
                          minimumSize: const Size(48, 48),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lightbox modal displaying a zoomable high-resolution achieved certificate.
class CertificationPreviewDialog extends StatefulWidget {
  /// Certification rendered inside the modal dialog.
  final CertificationEntry certification;

  /// Optional callback invoked when the visitor clicks Verify Credential.
  final VoidCallback? onVerifyCredential;

  /// Creates a [CertificationPreviewDialog].
  const new({required this.certification, this.onVerifyCredential, super.key});

  /// Opens the certificate lightbox modal for [certification].
  static Future<void> show(
    BuildContext context, {
    required CertificationEntry certification,
    VoidCallback? onVerifyCredential,
  }) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => CertificationPreviewDialog(
        certification: certification,
        onVerifyCredential: onVerifyCredential,
      ),
    );
  }

  @override
  State<CertificationPreviewDialog> createState() =>
      _CertificationPreviewDialogState();
}

class _CertificationPreviewDialogState
    extends State<CertificationPreviewDialog> {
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
    ZoomableImageViewer.stepZoom(
      _zoomController,
      focalPoint: _viewportSize.center(Offset.zero),
      delta: delta,
    );
  }

  void _resetZoom() => ZoomableImageViewer.resetZoom(_zoomController);

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final PortfolioTextStyles styles = PortfolioTextStyles.of(context);
    final String? imagePath = widget.certification.imageAssetPath;
    if (imagePath == null) {
      return const SizedBox.shrink();
    }
    final bool isCompact = MediaQuery.sizeOf(context).width < 600;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
        const SingleActivator(LogicalKeyboardKey.equal): () => _adjustZoom(0.4),
        const SingleActivator(LogicalKeyboardKey.add): () => _adjustZoom(0.4),
        const SingleActivator(LogicalKeyboardKey.minus): () =>
            _adjustZoom(-0.4),
        const SingleActivator(LogicalKeyboardKey.digit0): _resetZoom,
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
              maxWidth: 880,
              maxHeight: MediaQuery.sizeOf(context).height * 0.9,
            ),
            child: Padding(
              padding: EdgeInsets.all(isCompact ? 14 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          widget.certification.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: colors.inkPrimary),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        key: const ValueKey<String>('cert-dialog-close'),
                        tooltip: 'Close certificate',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.close_rounded,
                          color: colors.inkPrimary,
                        ),
                        style: IconButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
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
                      Text(
                        'Pinch or double-tap to zoom',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.inkSecondary),
                      ),
                      ZoomControlsBar(
                        keyPrefix: 'cert-zoom',
                        scale: _zoomScale,
                        colors: colors,
                        textStyle: styles.monoTag,
                        onZoomOut: () => _adjustZoom(-0.4),
                        onReset: _resetZoom,
                        onZoomIn: () => _adjustZoom(0.4),
                      ),
                    ],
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
                        child: LayoutBuilder(
                          builder:
                              (
                                BuildContext context,
                                BoxConstraints constraints,
                              ) {
                                _viewportSize = constraints.biggest;
                                return ZoomableImageViewer(
                                  controller: _zoomController,
                                  boundaryMargin: const EdgeInsets.all(20),
                                  semanticLabel: widget.certification.title,
                                  child: Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: SmoothAssetImage(
                                      assetPath: imagePath,
                                      fit: BoxFit.contain,
                                      semanticLabel: widget.certification.title,
                                      placeholderColor: colors.surfaceMuted,
                                    ),
                                  ),
                                );
                              },
                        ),
                      ),
                    ),
                  ),
                  if (widget.certification.credentialUrl != null &&
                      widget.onVerifyCredential != null) ...<Widget>[
                    const SizedBox(height: 14),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: widget.onVerifyCredential,
                        icon: const Icon(Icons.open_in_new_rounded, size: 17),
                        label: Text(
                          widget.certification.credentialLabel ??
                              'Verify credential',
                        ),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                      ),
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
