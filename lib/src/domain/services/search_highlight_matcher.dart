import '../models/highlighted_span.dart';

/// Splits text into plain and matched spans for active search highlighting.
final class SearchHighlightMatcher {
  const SearchHighlightMatcher._();

  /// Highlights all case-insensitive token matches of [query] inside [text].
  static List<HighlightedSpan> match(String text, String query) {
    final List<String> tokens = _extractTokens(query);
    if (text.isEmpty || tokens.isEmpty) {
      return text.isEmpty
          ? const <HighlightedSpan>[]
          : <HighlightedSpan>[
              HighlightedSpan(text: text, isHighlighted: false),
            ];
    }

    final List<(int, int)> ranges = _collectRanges(text.toLowerCase(), tokens);
    if (ranges.isEmpty) {
      return <HighlightedSpan>[
        HighlightedSpan(text: text, isHighlighted: false),
      ];
    }

    final List<(int, int)> merged = _mergeRanges(ranges);
    final List<HighlightedSpan> spans = <HighlightedSpan>[];
    int cursor = 0;
    for (final (int start, int end) in merged) {
      if (start > cursor) {
        spans.add(
          HighlightedSpan(
            text: text.substring(cursor, start),
            isHighlighted: false,
          ),
        );
      }
      spans.add(
        HighlightedSpan(text: text.substring(start, end), isHighlighted: true),
      );
      cursor = end;
    }
    if (cursor < text.length) {
      spans.add(
        HighlightedSpan(text: text.substring(cursor), isHighlighted: false),
      );
    }
    return spans;
  }

  static List<String> _extractTokens(String query) {
    final String normalized = query.trim().toLowerCase();
    if (normalized.length < 2) {
      return const <String>[];
    }
    return normalized
        .split(RegExp(r'\s+'))
        .where((String token) => token.length >= 2)
        .toSet()
        .toList(growable: false);
  }

  static List<(int, int)> _collectRanges(
    String lowerText,
    List<String> tokens,
  ) {
    final List<(int, int)> ranges = <(int, int)>[];
    for (final String token in tokens) {
      int searchFrom = 0;
      while (searchFrom < lowerText.length) {
        final int idx = lowerText.indexOf(token, searchFrom);
        if (idx == -1) {
          break;
        }
        ranges.add((idx, idx + token.length));
        searchFrom = idx + token.length;
      }
    }
    return ranges;
  }

  static List<(int, int)> _mergeRanges(List<(int, int)> ranges) {
    ranges.sort(((int, int) a, (int, int) b) => a.$1.compareTo(b.$1));
    final List<(int, int)> merged = <(int, int)>[ranges.first];
    for (int i = 1; i < ranges.length; i++) {
      final (int start, int end) = ranges[i];
      final (int lastStart, int lastEnd) = merged.last;
      if (start <= lastEnd) {
        merged[merged.length - 1] = (lastStart, end > lastEnd ? end : lastEnd);
      } else {
        merged.add((start, end));
      }
    }
    return merged;
  }
}
