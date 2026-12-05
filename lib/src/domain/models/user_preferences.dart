/// Pure-Dart snapshot of persisted visitor UI preferences and recent searches.
class UserPreferencesSnapshot {
  /// Persisted theme mode name (`system`, `light`, or `dark`), if saved.
  final String? themeModeName;

  /// Persisted top-level tab name (`projects`, `experience`, `skills`, `quickFacts`).
  final String? activeTabName;

  /// Most recent non-empty search queries ordered newest-first.
  final List<String> recentSearches;

  /// Creates an immutable [UserPreferencesSnapshot].
  const new({
    this.themeModeName,
    this.activeTabName,
    this.recentSearches = const <String>[],
  });
}
