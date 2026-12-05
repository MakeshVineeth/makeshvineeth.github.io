import 'package:material_ui/material_ui.dart';

import '../../../domain/models/highlighted_span.dart';
import '../../../domain/services/highlighted_text_parser.dart';
import '../theme/portfolio_palette.dart';

/// Text widget rendering `**bold**` metric spans with strong ink contrast.
class HighlightedText extends StatelessWidget {
  /// Source string optionally containing `**highlighted**` segments.
  final String text;

  /// Base text style applied to non-highlighted segments.
  final TextStyle? style;

  /// Optional override color for highlighted segments; defaults to primary ink.
  final Color? highlightColor;

  /// Creates a [HighlightedText].
  const new({required this.text, this.style, this.highlightColor, super.key});

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final TextStyle? baseStyle =
        style ?? Theme.of(context).textTheme.bodyMedium;
    final TextStyle boldStyle = (baseStyle ?? const TextStyle()).copyWith(
      color: highlightColor ?? colors.inkPrimary,
      fontWeight: FontWeight.w700,
    );
    final List<HighlightedSpan> spans = HighlightedTextParser.parse(text);

    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: spans
            .map(
              (HighlightedSpan span) => TextSpan(
                text: span.text,
                style: span.isHighlighted ? boldStyle : null,
              ),
            )
            .toList(growable: false),
      ),
    );
  }
}
