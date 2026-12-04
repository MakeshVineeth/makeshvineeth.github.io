import 'package:material_ui/material_ui.dart';

/// Centers [child] within a maximum readable width and adaptive padding.
class MaxWidthSection extends StatelessWidget {
  /// Maximum horizontal width allocated to section content.
  static const double defaultMaxWidth = 1160.0;

  /// Content widget constrained by this section wrapper.
  final Widget child;

  /// Maximum horizontal content width.
  final double maxWidth;

  /// Creates a [MaxWidthSection].
  const new({required this.child, this.maxWidth = defaultMaxWidth, super.key});

  @override
  Widget build(BuildContext context) {
    final double viewportWidth = MediaQuery.sizeOf(context).width;
    final double horizontalPadding = switch (viewportWidth) {
      < 600 => 20.0,
      < 1024 => 32.0,
      _ => 48.0,
    };

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: child,
        ),
      ),
    );
  }
}
