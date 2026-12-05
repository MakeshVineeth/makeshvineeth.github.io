import 'dart:convert';

import '../../domain/models/user_preferences.dart';
import '../../domain/services/user_preferences_store.dart';
import 'browser_preferences_stub.dart'
    if (dart.library.js_interop) 'browser_preferences_web.dart'
    as storage;

/// Wasm-safe localStorage implementation of [UserPreferencesStore].
class BrowserUserPreferencesStore implements UserPreferencesStore {
  static const String _storageKey = 'makeshtech_hub_prefs_v1';
  static const int _maxRecentSearches = 6;

  /// Creates a [BrowserUserPreferencesStore].
  const new();

  @override
  UserPreferencesSnapshot load() {
    final String? raw = storage.readStoredPreferencesJson(_storageKey);
    if (raw == null || raw.isEmpty) {
      return const UserPreferencesSnapshot();
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) {
        return const UserPreferencesSnapshot();
      }
      final String? themeModeName = decoded['themeMode'] is String
          ? decoded['themeMode']! as String
          : null;
      final String? activeTabName = decoded['activeTab'] is String
          ? decoded['activeTab']! as String
          : null;
      final List<String> recent = <String>[];
      final Object? rawRecent = decoded['recentSearches'];
      if (rawRecent is List<Object?>) {
        for (final Object? entry in rawRecent) {
          if (entry is String && entry.trim().isNotEmpty) {
            recent.add(entry.trim());
            if (recent.length >= _maxRecentSearches) {
              break;
            }
          }
        }
      }
      return UserPreferencesSnapshot(
        themeModeName: themeModeName,
        activeTabName: activeTabName,
        recentSearches: List<String>.unmodifiable(recent),
      );
    } on Object {
      return const UserPreferencesSnapshot();
    }
  }

  @override
  void save(UserPreferencesSnapshot preferences) {
    final Map<String, Object?> payload = <String, Object?>{
      'themeMode': preferences.themeModeName,
      'activeTab': preferences.activeTabName,
      'recentSearches': preferences.recentSearches
          .take(_maxRecentSearches)
          .toList(growable: false),
    };
    storage.writeStoredPreferencesJson(_storageKey, jsonEncode(payload));
  }
}
