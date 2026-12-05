import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Smoothly interpolates discrete mouse-wheel scrolls on desktop browsers.
class SmoothWheelScrollWrapper extends StatefulWidget {
  /// Scroll controller driving the wrapped scrollable view.
  final ScrollController controller;

  /// Scrollable subtree receiving interpolated desktop wheel motion.
  final Widget child;

  /// Creates a [SmoothWheelScrollWrapper].
  const new({required this.controller, required this.child, super.key});

  @override
  State<SmoothWheelScrollWrapper> createState() =>
      _SmoothWheelScrollWrapperState();
}

class _SmoothWheelScrollWrapperState extends State<SmoothWheelScrollWrapper>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;
  double _targetOffset = 0.0;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _cancelSmoothScroll() {
    if (!_isAnimating) {
      return;
    }
    _isAnimating = false;
    if (_ticker.isActive) {
      _ticker.stop();
    }
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) {
      return;
    }
    if (event.kind != PointerDeviceKind.mouse ||
        event.scrollDelta.dy.abs() < 40.0 ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    if (widget.controller.positions.length != 1) {
      return;
    }
    final ScrollPosition position = widget.controller.position;
    if (position.maxScrollExtent <= position.minScrollExtent) {
      return;
    }
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      _applyResolvedSignal,
    );
  }

  void _applyResolvedSignal(PointerSignalEvent event) {
    if (!mounted ||
        event is! PointerScrollEvent ||
        widget.controller.positions.length != 1) {
      return;
    }
    final ScrollPosition position = widget.controller.position;
    final double baseOffset = _isAnimating ? _targetOffset : position.pixels;
    _targetOffset = (baseOffset + (event.scrollDelta.dy * 1.15)).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((_targetOffset - position.pixels).abs() <= 0.5) {
      return;
    }
    if (!_ticker.isActive) {
      _lastElapsed = Duration.zero;
      _isAnimating = true;
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    if (!mounted || widget.controller.positions.length != 1) {
      _cancelSmoothScroll();
      return;
    }
    final double dt = _lastElapsed == Duration.zero
        ? (1.0 / 60.0)
        : ((elapsed - _lastElapsed).inMicroseconds / 1000000.0).clamp(
            0.001,
            0.05,
          );
    _lastElapsed = elapsed;

    final ScrollPosition position = widget.controller.position;
    final double current = position.pixels;
    final double clampedTarget = _targetOffset.clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    final double diff = clampedTarget - current;

    if (diff.abs() <= 0.6) {
      widget.controller.jumpTo(clampedTarget);
      _cancelSmoothScroll();
      return;
    }

    final double factor = 1.0 - math.exp(-14.0 * dt);
    final double nextOffset = (current + (diff * factor)).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    widget.controller.jumpTo(nextOffset);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerSignal: _handlePointerSignal,
      onPointerDown: (_) => _cancelSmoothScroll(),
      child: widget.child,
    );
  }
}
