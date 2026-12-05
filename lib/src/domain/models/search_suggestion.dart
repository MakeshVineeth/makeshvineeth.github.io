import 'portfolio_section_tab.dart';

/// Ranked search suggestion surfaced in the search bar dropdown and hints.
class SearchSuggestion {
  /// Exact query string applied when the visitor selects this suggestion.
  final String query;

  /// Human-readable display label shown in the dropdown list.
  final String label;

  /// Target tab containing the primary match for this suggestion.
  final PortfolioSectionTab targetTab;

  /// Short category descriptor displayed as a subtle metadata badge.
  final String categoryLabel;

  /// Mathematical relevance score computed by `SearchSuggestionEngine`.
  final double score;

  /// Whether this suggestion originated from the visitor's recent history.
  final bool isRecent;

  /// Creates an immutable [SearchSuggestion].
  const new({
    required this.query,
    required this.label,
    required this.targetTab,
    required this.categoryLabel,
    required this.score,
    this.isRecent = false,
  });
}
