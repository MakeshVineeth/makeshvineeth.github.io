import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:makesh_gitpage/src/core/utils/app_logger.dart';

void main() {
  group('AppLogger', () {
    test('debug and warning log with prefix in debug mode without throwing', () {
      final List<String?> captured = <String?>[];
      final DebugPrintCallback original = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) {
        captured.add(message);
      };

      addTearDown(() {
        debugPrint = original;
      });

      AppLogger.debug('hello');
      AppLogger.warning('careful', StateError('boom'));

      expect(captured.length, 2);
      expect(captured[0], '[MakeshTech] hello');
      expect(captured[1], contains('[MakeshTech][WARN] careful'));
    });
  });
}
