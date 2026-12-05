import 'package:flutter_test/flutter_test.dart';
import 'package:makesh_gitpage/src/domain/models/highlighted_span.dart';
import 'package:makesh_gitpage/src/domain/services/highlighted_text_parser.dart';

void main() {
  group('HighlightedTextParser', () {
    test(
      'returns empty list for empty string and plain span without markers',
      () {
        expect(HighlightedTextParser.parse(''), isEmpty);

        final List<HighlightedSpan> plain = HighlightedTextParser.parse(
          'Plain description without markers.',
        );
        expect(plain.length, 1);
        expect(plain.first.isHighlighted, isFalse);
        expect(plain.first.text, 'Plain description without markers.');
      },
    );

    test('parses multiple bolded metric spans cleanly and strips markers', () {
      const String input =
          'Cut batch memory **90%** (**100 MB → 10 MB**) across **7 topics**.';
      final List<HighlightedSpan> spans = HighlightedTextParser.parse(input);

      expect(
        spans.map((s) => s.text).join(),
        'Cut batch memory 90% (100 MB → 10 MB) across 7 topics.',
      );
      expect(
        HighlightedTextParser.stripMarkers(input),
        'Cut batch memory 90% (100 MB → 10 MB) across 7 topics.',
      );

      final List<String> highlighted = spans
          .where((HighlightedSpan s) => s.isHighlighted)
          .map((HighlightedSpan s) => s.text)
          .toList();
      expect(highlighted, <String>['90%', '100 MB → 10 MB', '7 topics']);
    });

    test('preserves trailing text safely when delimiter is unclosed', () {
      final List<HighlightedSpan> spans = HighlightedTextParser.parse(
        'Achieved **zero findings** and **unclosed metric',
      );
      expect(spans.first.text, 'Achieved ');
      expect(spans.first.isHighlighted, isFalse);
      expect(spans[1].text, 'zero findings');
      expect(spans[1].isHighlighted, isTrue);
      expect(spans.last.text, ' and **unclosed metric');
      expect(spans.last.isHighlighted, isFalse);
    });
  });
}
