import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Typewriter animation cycling through [messages] with reduced-motion parity.
class TypewriterTagline extends StatefulWidget {
  /// Ordered list of phrases typed sequentially.
  final List<String> messages;

  /// Delay between consecutive characters.
  final Duration characterInterval;

  /// Pause duration after each completed message.
  final Duration pauseDuration;

  /// Optional text style applied to the active message.
  final TextStyle? style;

  /// Creates a [TypewriterTagline].
  const new({
    required this.messages,
    this.characterInterval = const Duration(milliseconds: 55),
    this.pauseDuration = const Duration(milliseconds: 2200),
    this.style,
    super.key,
  });

  @override
  State<TypewriterTagline> createState() => _TypewriterTaglineState();
}

class _TypewriterTaglineState extends State<TypewriterTagline> {
  Timer? _timer;
  int _messageIndex = 0;
  int _visibleChars = 0;
  bool _initialized = false;
  bool _reducedMotion = false;

  List<String> get _currentGraphemes =>
      widget.messages[_messageIndex].characters.toList();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized || widget.messages.isEmpty) {
      return;
    }
    _initialized = true;
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (_reducedMotion) {
      _messageIndex = 0;
      _visibleChars = _currentGraphemes.length;
      return;
    }
    _scheduleTick();
  }

  void _scheduleTick() {
    _timer?.cancel();
    _timer = Timer(widget.characterInterval, _onCharacterTick);
  }

  void _onCharacterTick() {
    if (!mounted) {
      return;
    }
    final int total = _currentGraphemes.length;
    if (_visibleChars < total) {
      setState(() => _visibleChars++);
    }
    if (_visibleChars < total) {
      _scheduleTick();
    } else {
      _timer?.cancel();
      _timer = Timer(widget.pauseDuration, _advanceMessage);
    }
  }

  void _advanceMessage() {
    if (!mounted) {
      return;
    }
    setState(() {
      _messageIndex = (_messageIndex + 1) % widget.messages.length;
      _visibleChars = 0;
    });
    _scheduleTick();
  }

  void _revealFullMessage() {
    if (_reducedMotion || widget.messages.isEmpty) {
      return;
    }
    final int total = _currentGraphemes.length;
    if (_visibleChars >= total) {
      return;
    }
    _timer?.cancel();
    setState(() => _visibleChars = total);
    _timer = Timer(widget.pauseDuration, _advanceMessage);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.messages.isEmpty) {
      return const SizedBox.shrink();
    }
    final List<String> graphemes = _currentGraphemes;
    final String shown = graphemes
        .take(_visibleChars.clamp(0, graphemes.length))
        .join();

    return Semantics(
      label: widget.messages.join('. '),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _revealFullMessage,
        child: ExcludeSemantics(child: Text(shown, style: widget.style)),
      ),
    );
  }
}
