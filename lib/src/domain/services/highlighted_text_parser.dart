import '../models/highlighted_span.dart';

/// Pure-Dart parser splitting inline `**emphasized**` markers into styled runs.
abstract final class HighlightedTextParser {
  static const String _delimiter = '**';

  /// Parses [input] into ordered [HighlightedSpan] runs without failing on unclosed markers.
  static List<HighlightedSpan> parse(String input) {
    if (input.isEmpty) {
      return const <HighlightedSpan>[];
    }

    final List<HighlightedSpan> spans = <HighlightedSpan>[];
    int cursor = 0;

    while (cursor < input.length) {
      final int openIndex = input.indexOf(_delimiter, cursor);
      if (openIndex < 0) {
        spans.add(
          HighlightedSpan(text: input.substring(cursor), isHighlighted: false),
        );
        break;
      }

      final int closeIndex = input.indexOf(
        _delimiter,
        openIndex + _delimiter.length,
      );
      if (closeIndex < 0) {
        spans.add(
          HighlightedSpan(text: input.substring(cursor), isHighlighted: false),
        );
        break;
      }

      if (openIndex > cursor) {
        spans.add(
          HighlightedSpan(
            text: input.substring(cursor, openIndex),
            isHighlighted: false,
          ),
        );
      }

      final String highlighted = input.substring(
        openIndex + _delimiter.length,
        closeIndex,
      );
      if (highlighted.isNotEmpty) {
        spans.add(HighlightedSpan(text: highlighted, isHighlighted: true));
      }
      cursor = closeIndex + _delimiter.length;
    }

    return spans;
  }

  /// Strips `**` emphasis delimiters from [input] for plain-text consumers.
  static String stripMarkers(String input) {
    return input.replaceAll(_delimiter, '');
  }
}
