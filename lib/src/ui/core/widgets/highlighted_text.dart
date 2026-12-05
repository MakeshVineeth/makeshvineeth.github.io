import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../domain/models/highlighted_span.dart';
import '../../../domain/services/highlighted_text_parser.dart';
import '../../../domain/services/search_highlight_matcher.dart';
import '../../features/portfolio/view_models/portfolio_view_model.dart';
import '../theme/portfolio_palette.dart';

/// Text widget rendering `**bold**` metrics and active search query highlights.
class HighlightedText extends StatelessWidget {
  /// Source string optionally containing `**highlighted**` segments.
  final String text;

  /// Base text style applied to non-highlighted segments.
  final TextStyle? style;

  /// Optional override color for bold metric segments; defaults to primary ink.
  final Color? highlightColor;

  /// Optional explicit search query; falls back to active [PortfolioViewModel].
  final String? searchQuery;

  /// Maximum number of lines to render before truncating.
  final int? maxLines;

  /// Overflow strategy used when [maxLines] is exceeded.
  final TextOverflow? overflow;

  /// Creates a [HighlightedText].
  const new({
    required this.text,
    this.style,
    this.highlightColor,
    this.searchQuery,
    this.maxLines,
    this.overflow,
    super.key,
  });

  String _resolveSearchQuery(BuildContext context) {
    if (searchQuery != null) {
      return searchQuery!;
    }
    try {
      return context.select((PortfolioViewModel vm) => vm.searchQuery);
    } on ProviderNotFoundException {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final PortfolioColors colors = PortfolioColors.of(context);
    final TextStyle? baseStyle =
        style ?? Theme.of(context).textTheme.bodyMedium;
    final TextStyle boldStyle = (baseStyle ?? const TextStyle()).copyWith(
      color: highlightColor ?? colors.inkPrimary,
      fontWeight: FontWeight.w700,
    );
    final String activeQuery = _resolveSearchQuery(context);
    final TextStyle searchMarkStyle = (baseStyle ?? const TextStyle()).copyWith(
      color: colors.badgeText,
      backgroundColor: colors.accent.withValues(alpha: 0.22),
      fontWeight: FontWeight.w700,
    );

    final List<HighlightedSpan> boldSpans = HighlightedTextParser.parse(text);
    final List<InlineSpan> children = <InlineSpan>[];

    for (final HighlightedSpan span in boldSpans) {
      final TextStyle? segmentStyle = span.isHighlighted ? boldStyle : null;
      if (activeQuery.trim().length < 2) {
        children.add(TextSpan(text: span.text, style: segmentStyle));
        continue;
      }
      final List<HighlightedSpan> matches = SearchHighlightMatcher.match(
        span.text,
        activeQuery,
      );
      for (final HighlightedSpan match in matches) {
        children.add(
          TextSpan(
            text: match.text,
            style: match.isHighlighted ? searchMarkStyle : segmentStyle,
          ),
        );
      }
    }

    return Text.rich(
      TextSpan(style: baseStyle, children: children),
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.clip,
    );
  }
}
