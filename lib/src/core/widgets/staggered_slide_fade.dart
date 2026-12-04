import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Pure-Flutter staggered horizontal slide + fade animation replacing the
/// legacy `flutter_staggered_animations` package with exact pixel-offset parity.
class StaggeredSlideFade extends StatefulWidget {
  const StaggeredSlideFade({
    required this.position,
    required this.duration,
    required this.horizontalOffset,
    required this.child,
    super.key,
  });

  final int position;
  final Duration duration;
  final double horizontalOffset;
  final Widget child;

  @override
  State<StaggeredSlideFade> createState() => _StaggeredSlideFadeState();
}

class _StaggeredSlideFadeState extends State<StaggeredSlideFade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final CurvedAnimation _curved = CurvedAnimation(
    parent: _controller,
    curve: Curves.ease,
  );
  Timer? _delayTimer;
  bool _hasStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasStarted) {
      return;
    }
    _hasStarted = true;

    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
      return;
    }

    final Duration staggerDelay = _computeStaggerDelay();
    if (staggerDelay == Duration.zero) {
      unawaited(_controller.forward());
    } else {
      _delayTimer = Timer(staggerDelay, () {
        if (mounted) {
          unawaited(_controller.forward());
        }
      });
    }
  }

  Duration _computeStaggerDelay() {
    if (widget.position <= 0) {
      return Duration.zero;
    }
    final int perItemMs = (widget.duration.inMilliseconds / 6).round();
    return Duration(milliseconds: perItemMs * widget.position);
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curved,
      child: widget.child,
      builder: (BuildContext context, Widget? child) {
        final double progress = _curved.value;
        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(widget.horizontalOffset * (1.0 - progress), 0.0),
            child: child,
          ),
        );
      },
    );
  }
}
