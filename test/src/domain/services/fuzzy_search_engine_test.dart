import 'package:flutter_test/flutter_test.dart';
import 'package:makesh_gitpage/src/domain/services/fuzzy_search_engine.dart';

void main() {
  group('FuzzySearchEngine', () {
    test('returns original list when query is empty or whitespace', () {
      const List<String> items = <String>['ContourGen', 'FluentPad', 'RPW'];
      expect(
        FuzzySearchEngine.filterAndRank<String>(
          query: '   ',
          items: items,
          fieldExtractor: (String s) => <String>[s],
        ),
        equals(items),
      );
      expect(FuzzySearchEngine.scoreFields('', const <String>['Alpha']), 1.0);
    });

    test('matches exact, prefix, subsequence, and typo-tolerant queries', () {
      const List<String> items = <String>[
        'Flutter Clock',
        'A2UI & AG-UI Protocols',
        'Kubernetes GitOps Platform',
        'OutSystems Associate Reactive (O11)',
      ];

      List<String> search(String q) => FuzzySearchEngine.filterAndRank<String>(
        query: q,
        items: items,
        fieldExtractor: (String s) => <String>[s],
      );

      expect(search('fluter'), <String>['Flutter Clock']);
      expect(search('kubernets'), <String>['Kubernetes GitOps Platform']);
      expect(search('outsystem'), <String>[
        'OutSystems Associate Reactive (O11)',
      ]);
      expect(search('a2ui'), <String>['A2UI & AG-UI Protocols']);
      expect(search('clk'), <String>['Flutter Clock']);
    });

    test('ranks exact and prefix matches above loose substring matches', () {
      const List<String> items = <String>[
        'Notes mentioning Fluent design',
        'FluentPad',
        'Fluid layout sample',
      ];

      final List<String> ranked = FuzzySearchEngine.filterAndRank<String>(
        query: 'fluentpad',
        items: items,
        fieldExtractor: (String s) => <String>[s],
      );

      expect(ranked.first, 'FluentPad');
    });

    test('enforces multi-token matching across item fields', () {
      const List<(String, String)> items = <(String, String)>[
        ('Senior Associate', 'Saxo Bank BDRC Kafka'),
        ('Associate Software Developer', 'Saxo Bank SlimRecord Kafka'),
        ('Junior Software Developer', 'Saxo Bank SFTR OutSystems'),
      ];

      final List<(String, String)> results =
          FuzzySearchEngine.filterAndRank<(String, String)>(
            query: 'saxo kafka slim',
            items: items,
            fieldExtractor: ((String, String) item) => <String>[
              item.$1,
              item.$2,
            ],
          );

      expect(results.length, 1);
      expect(results.first.$1, 'Associate Software Developer');
    });
  });
}
