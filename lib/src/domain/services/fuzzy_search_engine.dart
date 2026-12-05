import 'dart:math' as math;

/// Pure-Dart fuzzy search and relevance ranking utility across text fields.
abstract final class FuzzySearchEngine {
  static final RegExp _whitespacePattern = RegExp(r'\s+');
  static final RegExp _wordSeparatorPattern = RegExp('[^a-z0-9]+');

  /// Splits [query] into normalized lowercase search tokens.
  static List<String> tokenize(String query) {
    final String trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) {
      return const <String>[];
    }
    return trimmed
        .split(_whitespacePattern)
        .where((String part) => part.isNotEmpty)
        .toList(growable: false);
  }

  /// Filters and ranks [items] matching [query] in descending relevance order.
  static List<T> filterAndRank<T>({
    required String query,
    required List<T> items,
    required List<String> Function(T) fieldExtractor,
  }) {
    final List<String> tokens = tokenize(query);
    if (tokens.isEmpty) {
      return items;
    }

    final List<({T item, int index, double score})> scored =
        <({T item, int index, double score})>[];
    for (int i = 0; i < items.length; i++) {
      final double score = _scoreTokens(tokens, fieldExtractor(items[i]));
      if (score > 0) {
        scored.add((item: items[i], index: i, score: score));
      }
    }

    scored.sort((a, b) {
      final int cmp = b.score.compareTo(a.score);
      return cmp != 0 ? cmp : a.index.compareTo(b.index);
    });
    return scored.map((e) => e.item).toList(growable: false);
  }

  /// Computes a normalized fuzzy match score (`0.0` when [query] misses).
  static double scoreFields(String query, List<String> fields) {
    final List<String> tokens = tokenize(query);
    if (tokens.isEmpty) {
      return 1.0;
    }
    return _scoreTokens(tokens, fields);
  }

  static double _scoreTokens(List<String> tokens, List<String> fields) {
    final List<String> normalizedFields = fields
        .map((String value) => value.toLowerCase())
        .where((String value) => value.isNotEmpty)
        .toList(growable: false);
    if (normalizedFields.isEmpty) {
      return 0.0;
    }

    double total = 0.0;
    for (final String token in tokens) {
      double bestTokenScore = 0.0;
      for (int i = 0; i < normalizedFields.length; i++) {
        final double fieldWeight = 1.0 + ((normalizedFields.length - i) * 0.05);
        final double rawScore = _scoreTokenInField(token, normalizedFields[i]);
        final double weighted = rawScore * fieldWeight;
        if (weighted > bestTokenScore) {
          bestTokenScore = weighted;
        }
      }
      if (bestTokenScore <= 0.0) {
        return 0.0;
      }
      total += bestTokenScore;
    }
    return total;
  }

  static double _scoreTokenInField(String token, String field) {
    if (field == token) {
      return 120.0;
    }
    final List<String> words = field
        .split(_wordSeparatorPattern)
        .where((String word) => word.isNotEmpty)
        .toList(growable: false);

    double best = 0.0;
    for (final String word in words) {
      if (word == token) {
        return 112.0;
      }
      if (word.startsWith(token)) {
        best = math.max(best, 98.0);
      }
    }
    if (best > 0.0) {
      return best;
    }
    if (field.contains(token)) {
      return 84.0;
    }

    final double typoScore = _bestWordTypoScore(token, words);
    if (typoScore > 0.0) {
      return typoScore;
    }
    return _bestWordSubsequenceScore(token, words);
  }

  static double _bestWordTypoScore(String token, List<String> words) {
    if (token.length < 4 || token.length > 24) {
      return 0.0;
    }
    final int maxDist = token.length <= 6 ? 1 : 2;
    double best = 0.0;
    for (final String word in words) {
      if ((word.length - token.length).abs() > maxDist) {
        continue;
      }
      final int distance = _damerauLevenshtein(token, word, maxDist);
      if (distance <= maxDist) {
        final double score = 68.0 - (distance * 14.0);
        if (score > best) {
          best = score;
        }
      }
    }
    return best;
  }

  static double _bestWordSubsequenceScore(String token, List<String> words) {
    if (token.length < 3) {
      return 0.0;
    }
    double best = 0.0;
    for (final String word in words) {
      if (word.length < token.length) {
        continue;
      }
      final double score = _wordSubsequenceScore(token, word);
      if (score > best) {
        best = score;
      }
    }
    return best;
  }

  static double _wordSubsequenceScore(String token, String word) {
    int tokenIdx = 0;
    int consecutive = 0;
    int lastMatch = -2;

    for (int i = 0; i < word.length && tokenIdx < token.length; i++) {
      if (word.codeUnitAt(i) != token.codeUnitAt(tokenIdx)) {
        continue;
      }
      if (i == lastMatch + 1) {
        consecutive++;
      }
      lastMatch = i;
      tokenIdx++;
    }

    if (tokenIdx < token.length) {
      return 0.0;
    }
    final bool anchored = word.codeUnitAt(0) == token.codeUnitAt(0);
    if (!anchored && consecutive < 2) {
      return 0.0;
    }
    final double ratio = token.length / math.max(word.length, 1);
    return 32.0 + (anchored ? 8.0 : 0.0) + (consecutive * 4.5) + (ratio * 16.0);
  }

  static int _damerauLevenshtein(String a, String b, int maxDist) {
    final int m = a.length;
    final int n = b.length;
    if ((m - n).abs() > maxDist) {
      return maxDist + 1;
    }

    List<int> prevPrev = List<int>.filled(n + 1, 0);
    List<int> prev = List<int>.generate(n + 1, (int j) => j);
    List<int> curr = List<int>.filled(n + 1, 0);

    for (int i = 1; i <= m; i++) {
      curr[0] = i;
      int rowMin = curr[0];
      final int ca = a.codeUnitAt(i - 1);

      for (int j = 1; j <= n; j++) {
        final int cb = b.codeUnitAt(j - 1);
        final int cost = ca == cb ? 0 : 1;
        int dist = math.min(
          math.min(prev[j] + 1, curr[j - 1] + 1),
          prev[j - 1] + cost,
        );
        if (i > 1 &&
            j > 1 &&
            ca == b.codeUnitAt(j - 2) &&
            a.codeUnitAt(i - 2) == cb) {
          dist = math.min(dist, prevPrev[j - 2] + 1);
        }
        curr[j] = dist;
        if (dist < rowMin) {
          rowMin = dist;
        }
      }

      if (rowMin > maxDist) {
        return maxDist + 1;
      }
      final List<int> temp = prevPrev;
      prevPrev = prev;
      prev = curr;
      curr = temp;
    }
    return prev[n];
  }
}
