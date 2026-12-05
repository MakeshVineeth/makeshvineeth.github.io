import 'dart:js_interop';

@JS('window.localStorage.getItem')
external JSString? _localStorageGetItem(JSString key);

@JS('window.localStorage.setItem')
external void _localStorageSetItem(JSString key, JSString value);

/// Reads raw persisted JSON string from browser localStorage safely.
String? readStoredPreferencesJson(String key) {
  try {
    return _localStorageGetItem(key.toJS)?.toDart;
  } on Object {
    return null;
  }
}

/// Writes raw persisted JSON string to browser localStorage safely.
void writeStoredPreferencesJson(String key, String value) {
  try {
    _localStorageSetItem(key.toJS, value.toJS);
  } on Object {
    // Ignore private-browsing or quota errors so the UI remains uninterrupted.
  }
}
