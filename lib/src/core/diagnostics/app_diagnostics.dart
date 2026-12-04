import 'package:flutter/foundation.dart';

/// Debug-only diagnostic logger replacing raw `print` calls.
abstract final class AppDiagnostics {
  /// Writes an informational [message] when running in debug mode.
  static void logDebug(String message) {
    if (kDebugMode) {
      debugPrint('[MakeshTech] $message');
    }
  }

  /// Writes a warning [message] and optional [error] when in debug mode.
  static void logWarning(String message, [Object? error]) {
    if (kDebugMode) {
      final String suffix = error != null ? ' | $error' : '';
      debugPrint('[MakeshTech][WARN] $message$suffix');
    }
  }
}
