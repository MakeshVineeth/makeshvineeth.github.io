import '../models/user_preferences.dart';

/// Gateway interface persisting lightweight visitor UI preferences locally.
abstract interface class UserPreferencesStore {
  /// Loads the last persisted [UserPreferencesSnapshot], or defaults if absent.
  UserPreferencesSnapshot load();

  /// Persists [preferences] to local browser or in-memory storage.
  void save(UserPreferencesSnapshot preferences);
}
