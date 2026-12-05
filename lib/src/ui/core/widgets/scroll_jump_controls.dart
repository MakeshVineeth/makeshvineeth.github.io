import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/portfolio_palette.dart';

/// Floating bottom-right top/bottom jump controls for desktop viewports.
class ScrollJumpControls extends StatefulWidget {
  /// Scroll controller monitored and jumped by these controls.
  final ScrollController controller;

  /// Creates [ScrollJumpControls].
  const new({required this.controller, super.key});

  @override
  State<ScrollJumpControls> createState() => _ScrollJumpControlsState();
}

class _ScrollJumpControlsState extends State<ScrollJumpControls> {
  bool _canScrollUp = false;
  bool _canScrollDown = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_syncScrollState);
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncScrollState());
  }

  @override
  void didUpdateWidget(ScrollJumpControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_syncScrollState);
      widget.controller.addListener(_syncScrollState);
      WidgetsBinding.instance.addPostFrameCallback((_) => _syncScrollState());
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncScrollState);
    super.dispose();
  }

  void _syncScrollState() {
    if (!mounted || widget.controller.positions.length != 1) {
      return;
    }
    final ScrollPosition pos = widget.controller.position;
    final bool nextUp = pos.pixels > pos.minScrollExtent + 32.0;
    final bool nextDown = pos.pixels < pos.maxScrollExtent - 32.0;
    if (nextUp != _canScrollUp || nextDown != _canScrollDown) {
      setState(() {
        _canScrollUp = nextUp;
        _canScrollDown = nextDown;
      });
    }
  }

  void _jumpToBoundary({required bool toTop}) {
    if (widget.controller.positions.length != 1) {
      return;
    }
    final ScrollPosition pos = widget.controller.position;
    final double target = toTop ? pos.minScrollExtent : pos.maxScrollExtent;
    if (MediaQuery.disableAnimationsOf(context)) {
      widget.controller.jumpTo(target);
      return;
    }
    unawaited(
      widget.controller.animateTo(
        target,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_canScrollUp && !_canScrollDown) {
      return const SizedBox.shrink();
    }
    final PortfolioColors colors = PortfolioColors.of(context);
    return Material(
      color: Colors.transparent,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.border),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            IconButton(
              key: const ValueKey<String>('scroll-to-top-button'),
              tooltip: 'Scroll to top',
              onPressed: _canScrollUp
                  ? () => _jumpToBoundary(toTop: true)
                  : null,
              icon: Icon(
                Icons.keyboard_arrow_up_rounded,
                color: _canScrollUp
                    ? colors.inkPrimary
                    : colors.inkSecondary.withValues(alpha: 0.4),
              ),
              style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
            ),
            SizedBox(
              width: 30,
              child: Divider(height: 1, thickness: 1, color: colors.border),
            ),
            IconButton(
              key: const ValueKey<String>('scroll-to-bottom-button'),
              tooltip: 'Scroll to bottom',
              onPressed: _canScrollDown
                  ? () => _jumpToBoundary(toTop: false)
                  : null,
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: _canScrollDown
                    ? colors.inkPrimary
                    : colors.inkSecondary.withValues(alpha: 0.4),
              ),
              style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
            ),
          ],
        ),
      ),
    );
  }
}
