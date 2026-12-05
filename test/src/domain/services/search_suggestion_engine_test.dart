import 'package:flutter_test/flutter_test.dart';
import 'package:makesh_gitpage/src/data/repositories/curated_portfolio_repository.dart';
import 'package:makesh_gitpage/src/domain/models/highlighted_span.dart';
import 'package:makesh_gitpage/src/domain/models/portfolio_section_tab.dart';
import 'package:makesh_gitpage/src/domain/models/portfolio_snapshot.dart';
import 'package:makesh_gitpage/src/domain/models/search_suggestion.dart';
import 'package:makesh_gitpage/src/domain/services/search_highlight_matcher.dart';
import 'package:makesh_gitpage/src/domain/services/search_suggestion_engine.dart';

void main() {
  group('SearchSuggestionEngine', () {
    test('generates diverse TF-IDF ranked suggestions spanning all tabs', () {
      final PortfolioSnapshot snapshot = const CuratedPortfolioRepository()
          .loadPortfolio();
      final List<SearchSuggestion> suggestions =
          SearchSuggestionEngine.buildRankedSuggestions(snapshot);

      expect(suggestions, isNotEmpty);
      expect(
        suggestions.map((SearchSuggestion s) => s.targetTab).toSet(),
        containsAll(PortfolioSectionTab.values),
      );
      expect(
        suggestions.any(
          (SearchSuggestion s) =>
              s.query.toLowerCase().contains('notice') ||
              s.query.toLowerCase().contains('hyderabad'),
        ),
        isTrue,
      );

      final List<String> hints = SearchSuggestionEngine.buildPlaceholderHints(
        snapshot,
      );
      expect(hints, isNotEmpty);
      expect(hints.first, startsWith('Search "'));
    });

    test('prioritizes recent searches and deduplicates dropdown entries', () {
      final PortfolioSnapshot snapshot = const CuratedPortfolioRepository()
          .loadPortfolio();
      final List<SearchSuggestion> dynamicSuggestions =
          SearchSuggestionEngine.buildRankedSuggestions(snapshot);

      final List<SearchSuggestion> dropdown =
          SearchSuggestionEngine.filterForDropdown(
            query: '',
            recentSearches: const <String>['Hyderabad', 'Databricks'],
            dynamicSuggestions: dynamicSuggestions,
          );

      expect(dropdown.first.isRecent, isTrue);
      expect(dropdown.first.query, 'Hyderabad');
      expect(dropdown.first.categoryLabel, 'Recent');
      expect(
        dropdown
            .where((SearchSuggestion s) => s.query.toLowerCase() == 'hyderabad')
            .length,
        1,
      );
    });
  });

  group('SearchHighlightMatcher', () {
    test(
      'highlights case-insensitive tokens and merges overlapping ranges',
      () {
        final List<HighlightedSpan> spans = SearchHighlightMatcher.match(
          'Apache Kafka and Kafka workers',
          'kafka',
        );
        final List<HighlightedSpan> highlighted = spans
            .where((HighlightedSpan s) => s.isHighlighted)
            .toList();
        expect(highlighted.length, 2);
        expect(highlighted.first.text, 'Kafka');
        expect(highlighted.last.text, 'Kafka');
      },
    );

    test('returns plain span when query is shorter than 2 characters', () {
      final List<HighlightedSpan> spans = SearchHighlightMatcher.match(
        'Flutter Web',
        'f',
      );
      expect(spans.length, 1);
      expect(spans.first.isHighlighted, isFalse);
      expect(spans.first.text, 'Flutter Web');
    });
  });
}
