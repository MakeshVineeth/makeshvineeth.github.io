import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Pure-Flutter fade-in animation wrapper replacing the legacy `flutter_fadein`
/// package while preserving exact timing and curve semantics.
class FadeInBox extends StatefulWidget {
  const FadeInBox({
    required this.child,
    this.duration = const Duration(milliseconds: 250),
    this.curve = Curves.easeIn,
    super.key,
  });

  final Widget child;
  final Duration duration;
  final Curve curve;

  @override
  State<FadeInBox> createState() => _FadeInBoxState();
}

class _FadeInBoxState extends State<FadeInBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final CurvedAnimation _opacity = CurvedAnimation(
    parent: _controller,
    curve: widget.curve,
  );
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
    } else {
      unawaited(_controller.forward());
    }
  }

  @override
  void dispose() {
    _opacity.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _opacity, child: widget.child);
  }
}
