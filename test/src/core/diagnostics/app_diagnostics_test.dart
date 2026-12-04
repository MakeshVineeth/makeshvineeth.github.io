import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:makesh_gitpage/src/core/diagnostics/app_diagnostics.dart';

void main() {
  group('AppDiagnostics', () {
    test('formats debug and warning messages cleanly', () {
      final List<String?> logs = <String?>[];
      final DebugPrintCallback previous = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) => logs.add(message);
      addTearDown(() => debugPrint = previous);

      AppDiagnostics.logDebug('loaded');
      AppDiagnostics.logWarning('failed', StateError('network'));

      expect(logs.length, 2);
      expect(logs[0], '[MakeshTech] loaded');
      expect(logs[1], contains('[MakeshTech][WARN] failed'));
    });
  });
}
