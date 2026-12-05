import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

/// Non-blocking image loader with shimmer placeholder, watchdog, and recovery.
class SmoothAssetImage extends StatefulWidget {
  /// Relative asset path passed to [Image.asset].
  final String assetPath;

  /// How the decoded image should be inscribed into the allocated bounds.
  final BoxFit fit;

  /// Alignment used when cropping the decoded image within its bounds.
  final AlignmentGeometry alignment;

  /// Optional decoded horizontal cache width for native scroll performance.
  final int? cacheWidth;

  /// Optional accessible description of the rendered image.
  final String? semanticLabel;

  /// Whether to exclude the image from the semantics tree.
  final bool excludeFromSemantics;

  /// Base surface color displayed before image decoding completes.
  final Color? placeholderColor;

  /// Creates a [SmoothAssetImage].
  const new({
    required this.assetPath,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.cacheWidth,
    this.semanticLabel,
    this.excludeFromSemantics = false,
    this.placeholderColor,
    super.key,
  });

  @override
  State<SmoothAssetImage> createState() => _SmoothAssetImageState();
}

class _SmoothAssetImageState extends State<SmoothAssetImage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const int _maxAutoRetries = 2;
  static const Duration _loadWatchdogDuration = Duration(seconds: 5);

  late final AnimationController _shimmerController;
  Timer? _retryTimer;
  Timer? _watchdogTimer;
  int _retryAttempt = 0;
  bool _isLoaded = false;
  bool _hasTerminalError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _armWatchdog();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_isLoaded && mounted) {
      _evictAndReload(resetAttempts: true);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isLoaded ||
        _hasTerminalError ||
        MediaQuery.disableAnimationsOf(context)) {
      _shimmerController.stop();
    } else if (!_shimmerController.isAnimating) {
      _shimmerController.repeat();
    }
  }

  @override
  void didUpdateWidget(SmoothAssetImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPath != widget.assetPath) {
      _retryTimer?.cancel();
      _watchdogTimer?.cancel();
      _retryAttempt = 0;
      _isLoaded = false;
      _hasTerminalError = false;
      _armWatchdog();
      if (!MediaQuery.disableAnimationsOf(context)) {
        _shimmerController.repeat();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _retryTimer?.cancel();
    _watchdogTimer?.cancel();
    _shimmerController.dispose();
    super.dispose();
  }

  void _armWatchdog() {
    _watchdogTimer?.cancel();
    if (!kIsWeb) {
      return;
    }
    _watchdogTimer = Timer(_loadWatchdogDuration, () {
      if (!mounted || _isLoaded || _hasTerminalError) {
        return;
      }
      _scheduleRetry();
    });
  }

  void _markLoaded() {
    if (_isLoaded) {
      return;
    }
    _isLoaded = true;
    _hasTerminalError = false;
    _retryTimer?.cancel();
    _watchdogTimer?.cancel();
    _shimmerController.stop();
    if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {});
        }
      });
    }
  }

  void _scheduleRetry() {
    _watchdogTimer?.cancel();
    if (_retryAttempt >= _maxAutoRetries) {
      if (!_hasTerminalError && mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) {
            return;
          }
          _shimmerController.stop();
          setState(() => _hasTerminalError = true);
        });
      }
      return;
    }
    if (_retryTimer?.isActive ?? false) {
      return;
    }
    final Duration delay = _retryAttempt == 0
        ? const Duration(milliseconds: 350)
        : const Duration(milliseconds: 900);
    _retryTimer = Timer(delay, () => _evictAndReload(resetAttempts: false));
  }

  void _evictAndReload({required bool resetAttempts}) {
    if (!mounted) {
      return;
    }
    _retryTimer?.cancel();
    PaintingBinding.instance.imageCache.evict(AssetImage(widget.assetPath));
    setState(() {
      _retryAttempt = resetAttempts ? 0 : _retryAttempt + 1;
      _isLoaded = false;
      _hasTerminalError = false;
      if (!MediaQuery.disableAnimationsOf(context)) {
        _shimmerController.repeat();
      }
    });
    _armWatchdog();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color baseColor =
        widget.placeholderColor ?? scheme.surfaceContainerHighest;
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);
    final int? effectiveCacheWidth = kIsWeb ? null : widget.cacheWidth;

    return ColoredBox(
      color: baseColor,
      child: Stack(
        fit: StackFit.passthrough,
        children: <Widget>[
          if (!_isLoaded && !_hasTerminalError)
            Positioned.fill(
              child: disableAnimations
                  ? ColoredBox(color: baseColor)
                  : _SheenPlaceholder(
                      animation: _shimmerController,
                      baseColor: baseColor,
                      highlightColor: scheme.surface.withValues(alpha: 0.45),
                    ),
            ),
          if (_hasTerminalError)
            _RetryImagePlaceholder(
              onRetry: () => _evictAndReload(resetAttempts: true),
              color: scheme.onSurfaceVariant,
            )
          else
            Image.asset(
              widget.assetPath,
              key: ValueKey<String>('${widget.assetPath}#$_retryAttempt'),
              fit: widget.fit,
              alignment: widget.alignment,
              cacheWidth: effectiveCacheWidth,
              gaplessPlayback: true,
              semanticLabel: widget.semanticLabel,
              excludeFromSemantics: widget.excludeFromSemantics,
              errorBuilder:
                  (BuildContext context, Object error, StackTrace? trace) {
                    _scheduleRetry();
                    return const SizedBox.expand();
                  },
              frameBuilder:
                  (
                    BuildContext context,
                    Widget child,
                    int? frame,
                    bool wasSynchronouslyLoaded,
                  ) {
                    if (wasSynchronouslyLoaded) {
                      _isLoaded = true;
                      _hasTerminalError = false;
                      _watchdogTimer?.cancel();
                      _shimmerController.stop();
                      return child;
                    }
                    if (frame != null) {
                      _markLoaded();
                    }
                    return AnimatedOpacity(
                      opacity: frame == null ? 0.0 : 1.0,
                      duration: disableAnimations
                          ? Duration.zero
                          : const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      child: child,
                    );
                  },
            ),
        ],
      ),
    );
  }
}

class _RetryImagePlaceholder extends StatelessWidget {
  final VoidCallback onRetry;
  final Color color;

  const new({required this.onRetry, required this.color});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton.icon(
        onPressed: onRetry,
        icon: Icon(Icons.refresh_rounded, size: 18, color: color),
        label: Text(
          'Tap to retry',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
        ),
      ),
    );
  }
}

class _SheenPlaceholder extends StatelessWidget {
  final Animation<double> animation;
  final Color baseColor;
  final Color highlightColor;

  const new({
    required this.animation,
    required this.baseColor,
    required this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, Widget? child) {
        final double slide = (animation.value * 3.0) - 1.5;
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(slide - 0.8, -0.2),
              end: Alignment(slide + 0.8, 0.2),
              colors: <Color>[baseColor, highlightColor, baseColor],
              stops: const <double>[0.1, 0.5, 0.9],
            ),
          ),
        );
      },
    );
  }
}
