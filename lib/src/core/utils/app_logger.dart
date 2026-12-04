import 'package:flutter/foundation.dart';

/// Debug-only logger replacing raw `print()` calls.
abstract final class AppLogger {
  static void debug(String message) {
    if (kDebugMode) {
      debugPrint('[MakeshTech] $message');
    }
  }

  static void warning(String message, [Object? error]) {
    if (kDebugMode) {
      final String suffix = error != null ? ' | $error' : '';
      debugPrint('[MakeshTech][WARN] $message$suffix');
    }
  }
}
