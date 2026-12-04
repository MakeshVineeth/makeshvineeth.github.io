import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Staggered fade and subtle vertical entrance animation for section items.
class EntranceFadeSlide extends StatefulWidget {
  /// Target widget to animate into view.
  final Widget child;

  /// Stagger index controlling delay before entrance starts.
  final int index;

  /// Total duration of the opacity and slide transition.
  final Duration duration;

  /// Initial vertical pixel offset before settling at zero.
  final double verticalOffset;

  /// Creates an [EntranceFadeSlide].
  const new({
    required this.child,
    this.index = 0,
    this.duration = const Duration(milliseconds: 420),
    this.verticalOffset = 16.0,
    super.key,
  });

  @override
  State<EntranceFadeSlide> createState() => _EntranceFadeSlideState();
}

class _EntranceFadeSlideState extends State<EntranceFadeSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final CurvedAnimation _curved = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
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

    final Duration delay = Duration(milliseconds: widget.index * 55);
    if (delay == Duration.zero) {
      unawaited(_controller.forward());
    } else {
      _delayTimer = Timer(delay, () {
        if (mounted) {
          unawaited(_controller.forward());
        }
      });
    }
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
        final double t = _curved.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0.0, widget.verticalOffset * (1.0 - t)),
            child: child,
          ),
        );
      },
    );
  }
}
