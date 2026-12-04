import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Pure-Flutter typewriter text animation replacing `animated_text_kit`'s
/// `TyperAnimatedText` with proper resource disposal and reduced-motion support.
class TyperText extends StatefulWidget {
  const TyperText({
    required this.texts,
    required this.speed,
    this.pause = Duration.zero,
    this.totalRepeatCount = 1,
    this.isRepeating = true,
    this.displayFullTextOnTap = false,
    this.textStyle,
    super.key,
  });

  final List<String> texts;
  final Duration speed;
  final Duration pause;
  final int totalRepeatCount;
  final bool isRepeating;
  final bool displayFullTextOnTap;
  final TextStyle? textStyle;

  @override
  State<TyperText> createState() => _TyperTextState();
}

class _TyperTextState extends State<TyperText> {
  Timer? _timer;
  int _textIndex = 0;
  int _charCount = 0;
  int _completedCycles = 0;
  bool _initialized = false;
  bool _reducedMotion = false;

  int get _maxCycles => widget.isRepeating ? widget.totalRepeatCount : 1;

  List<String> get _currentGraphemes =>
      widget.texts[_textIndex].characters.toList();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized || widget.texts.isEmpty) {
      return;
    }
    _initialized = true;
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (_reducedMotion) {
      _textIndex = widget.texts.length - 1;
      _charCount = _currentGraphemes.length;
      return;
    }
    _scheduleNextCharacter();
  }

  void _scheduleNextCharacter() {
    _timer?.cancel();
    _timer = Timer(widget.speed, _onCharacterTick);
  }

  void _onCharacterTick() {
    if (!mounted) {
      return;
    }
    final int totalChars = _currentGraphemes.length;
    if (_charCount < totalChars) {
      setState(() {
        _charCount++;
      });
      if (_charCount < totalChars) {
        _scheduleNextCharacter();
      } else {
        _handleTextCompleted();
      }
    } else {
      _handleTextCompleted();
    }
  }

  void _handleTextCompleted() {
    final bool isLastTextInCycle = _textIndex >= widget.texts.length - 1;
    final bool hasMoreCycles = _completedCycles + 1 < _maxCycles;
    if (isLastTextInCycle && !hasMoreCycles) {
      return;
    }
    _timer?.cancel();
    _timer = Timer(widget.pause, _advanceToNextText);
  }

  void _advanceToNextText() {
    if (!mounted) {
      return;
    }
    setState(() {
      if (_textIndex < widget.texts.length - 1) {
        _textIndex++;
      } else {
        _completedCycles++;
        _textIndex = 0;
      }
      _charCount = 0;
    });
    _scheduleNextCharacter();
  }

  void _handleTap() {
    if (_reducedMotion || widget.texts.isEmpty) {
      return;
    }
    final int totalChars = _currentGraphemes.length;
    if (_charCount >= totalChars) {
      return;
    }
    _timer?.cancel();
    setState(() {
      _charCount = totalChars;
    });
    _handleTextCompleted();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.texts.isEmpty) {
      return const SizedBox.shrink();
    }

    final List<String> graphemes = _currentGraphemes;
    final int visibleCount = _charCount.clamp(0, graphemes.length);
    final String visibleText = graphemes.take(visibleCount).join();

    final Widget textWidget = Text(visibleText, style: widget.textStyle);
    if (!widget.displayFullTextOnTap) {
      return textWidget;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: textWidget,
    );
  }
}
