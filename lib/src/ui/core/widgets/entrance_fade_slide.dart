import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Composited fade and subtle vertical entrance animation for hero content.
class EntranceFadeSlide extends StatefulWidget {
  /// Target widget to animate into view.
  final Widget child;

  /// Stagger index controlling delay before entrance starts.
  final int index;

  /// Total duration of the opacity and slide transition.
  final Duration duration;

  /// Initial fractional vertical offset before settling at zero.
  final double fractionalOffset;

  /// Creates an [EntranceFadeSlide].
  const new({
    required this.child,
    this.index = 0,
    this.duration = const Duration(milliseconds: 380),
    this.fractionalOffset = 0.04,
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
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: Offset(0, widget.fractionalOffset),
    end: Offset.zero,
  ).animate(_curved);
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
    return FadeTransition(
      opacity: _curved,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
