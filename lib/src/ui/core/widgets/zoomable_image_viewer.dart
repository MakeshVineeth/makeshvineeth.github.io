import 'package:material_ui/material_ui.dart';

import '../theme/portfolio_palette.dart';

/// Compact accessible zoom-in, reset, and zoom-out bar for media dialogs.
class ZoomControlsBar extends StatelessWidget {
  /// Current magnification factor (`1.0` equals 100%).
  final double scale;

  /// Minimum permitted zoom factor.
  final double minScale;

  /// Maximum permitted zoom factor.
  final double maxScale;

  /// Active theme palette.
  final PortfolioColors colors;

  /// Monospace label style for the zoom percentage badge.
  final TextStyle textStyle;

  /// Callback invoked when the user steps magnification down.
  final VoidCallback onZoomOut;

  /// Callback invoked when the user resets magnification back to `1.0`.
  final VoidCallback onReset;

  /// Callback invoked when the user steps magnification up.
  final VoidCallback onZoomIn;

  /// Optional test key prefix distinguishing multiple bars in one test.
  final String keyPrefix;

  /// Creates a [ZoomControlsBar].
  const new({
    required this.scale,
    required this.colors,
    required this.textStyle,
    required this.onZoomOut,
    required this.onReset,
    required this.onZoomIn,
    this.minScale = 1.0,
    this.maxScale = 3.5,
    this.keyPrefix = 'zoom',
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool canZoomOut = scale > minScale + 0.02;
    final bool canZoomIn = scale < maxScale - 0.02;
    final int percent = (scale * 100).round();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          IconButton(
            key: ValueKey<String>('$keyPrefix-out-button'),
            tooltip: 'Zoom out',
            onPressed: canZoomOut ? onZoomOut : null,
            icon: Icon(
              Icons.zoom_out_rounded,
              size: 19,
              color: canZoomOut
                  ? colors.inkPrimary
                  : colors.inkSecondary.withValues(alpha: 0.45),
            ),
            style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
          ),
          Semantics(
            button: true,
            label: 'Reset zoom to 100 percent',
            child: InkWell(
              key: ValueKey<String>('$keyPrefix-reset-button'),
              borderRadius: BorderRadius.circular(8),
              onTap: onReset,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 52, minHeight: 48),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      '$percent%',
                      key: ValueKey<String>('$keyPrefix-percent-label'),
                      style: textStyle.copyWith(
                        color: colors.inkPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            key: ValueKey<String>('$keyPrefix-in-button'),
            tooltip: 'Zoom in',
            onPressed: canZoomIn ? onZoomIn : null,
            icon: Icon(
              Icons.zoom_in_rounded,
              size: 19,
              color: canZoomIn
                  ? colors.inkPrimary
                  : colors.inkSecondary.withValues(alpha: 0.45),
            ),
            style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
          ),
        ],
      ),
    );
  }
}

/// Touch-friendly pinch, pan, and double-tap zoom container wrapping [child].
class ZoomableImageViewer extends StatefulWidget {
  /// Controller driving scale and pan transforms across gestures and buttons.
  final TransformationController controller;

  /// Content widget scaled and panned within the viewport.
  final Widget child;

  /// Minimum permitted zoom scale.
  final double minScale;

  /// Maximum permitted zoom scale.
  final double maxScale;

  /// Target magnification applied on double-tap when starting from `1.0`.
  final double doubleTapScale;

  /// Margin allowed around [child] when panning.
  final EdgeInsets boundaryMargin;

  /// Whether [child] should be tightly constrained to the viewport dimensions.
  final bool constrained;

  /// Semantic description surfaced when inspecting the image viewer.
  final String? semanticLabel;

  /// Updates magnification by [delta] around [focalPoint] within bounds.
  static void stepZoom(
    TransformationController controller, {
    required Offset focalPoint,
    required double delta,
    double minScale = 1.0,
    double maxScale = 3.5,
  }) {
    final double current = controller.value.getMaxScaleOnAxis();
    final double next = (current + delta).clamp(minScale, maxScale);
    if ((next - current).abs() < 0.001) {
      return;
    }
    setScaleAroundPoint(controller, scale: next, focalPoint: focalPoint);
  }

  /// Sets an exact [scale] factor anchored at [focalPoint].
  static void setScaleAroundPoint(
    TransformationController controller, {
    required double scale,
    required Offset focalPoint,
  }) {
    if ((scale - 1.0).abs() < 0.01) {
      controller.value = Matrix4.identity();
      return;
    }
    final double current = controller.value.getMaxScaleOnAxis();
    final double factor = scale / (current <= 0 ? 1.0 : current);
    final Matrix4 updated = Matrix4.copy(controller.value)
      ..translateByDouble(focalPoint.dx, focalPoint.dy, 0, 1)
      ..scaleByDouble(factor, factor, factor, 1)
      ..translateByDouble(-focalPoint.dx, -focalPoint.dy, 0, 1);
    controller.value = updated;
  }

  /// Resets pan and zoom back to identity (`1.0x`).
  static void resetZoom(TransformationController controller) {
    controller.value = Matrix4.identity();
  }

  /// Creates a [ZoomableImageViewer].
  const new({
    required this.controller,
    required this.child,
    this.minScale = 1.0,
    this.maxScale = 3.5,
    this.doubleTapScale = 2.2,
    this.boundaryMargin = EdgeInsets.zero,
    this.constrained = true,
    this.semanticLabel,
    super.key,
  });

  @override
  State<ZoomableImageViewer> createState() => _ZoomableImageViewerState();
}

class _ZoomableImageViewerState extends State<ZoomableImageViewer> {
  Offset _doubleTapPosition = Offset.zero;

  void _handleDoubleTap() {
    final double current = widget.controller.value.getMaxScaleOnAxis();
    if (current > 1.05) {
      ZoomableImageViewer.resetZoom(widget.controller);
      return;
    }
    ZoomableImageViewer.setScaleAroundPoint(
      widget.controller,
      scale: widget.doubleTapScale.clamp(widget.minScale, widget.maxScale),
      focalPoint: _doubleTapPosition,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel,
      child: GestureDetector(
        onDoubleTapDown: (TapDownDetails details) =>
            _doubleTapPosition = details.localPosition,
        onDoubleTap: _handleDoubleTap,
        child: InteractiveViewer(
          transformationController: widget.controller,
          constrained: widget.constrained,
          minScale: widget.minScale,
          maxScale: widget.maxScale,
          boundaryMargin: widget.boundaryMargin,
          child: widget.child,
        ),
      ),
    );
  }
}
