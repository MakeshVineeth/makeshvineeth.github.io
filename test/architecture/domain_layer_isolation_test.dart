import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Architecture & Code Hygiene Gates', () {
    test(
      'domain layer and core/security contain zero Flutter UI, web, or plugin imports',
      () {
        final Directory libDir = Directory('lib/src');
        expect(libDir.existsSync(), isTrue);

        final List<String> forbiddenPrefixes = <String>[
          'package:flutter/',
          'package:material_ui/',
          'package:cupertino_ui/',
          'dart:ui',
          'dart:html',
          'dart:js',
          'dart:js_interop',
          'package:web/',
          'package:url_launcher/',
          'package:provider/',
        ];

        final List<File> targetFiles = libDir
            .listSync(recursive: true)
            .whereType<File>()
            .where((File f) {
              final String normalized = f.path.replaceAll('\\', '/');
              final bool isDart = normalized.endsWith('.dart');
              final bool isDomain = normalized.contains('/domain/');
              final bool isSecurity = normalized.contains('/core/security/');
              return isDart && (isDomain || isSecurity);
            })
            .toList();

        expect(targetFiles, isNotEmpty);

        final RegExp importPattern = RegExp(
          r'''^\s*import\s+['"]([^'"]+)['"]''',
          multiLine: true,
        );

        for (final File file in targetFiles) {
          final String source = file.readAsStringSync();
          for (final RegExpMatch match in importPattern.allMatches(source)) {
            final String uri = match.group(1) ?? '';
            for (final String forbidden in forbiddenPrefixes) {
              expect(
                uri.startsWith(forbidden),
                isFalse,
                reason:
                    'Forbidden import "$uri" found in pure-Dart file ${file.path}',
              );
            }
          }
        }
      },
    );

    test('lib/ contains zero raw print() calls', () {
      final Directory libDir = Directory('lib');
      final List<File> dartFiles = libDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((File f) => f.path.endsWith('.dart'))
          .toList();

      expect(dartFiles, isNotEmpty);

      final RegExp rawPrintPattern = RegExp(r'(^|[^\w.])print\s*\(');
      for (final File file in dartFiles) {
        final List<String> lines = file.readAsLinesSync();
        for (int i = 0; i < lines.length; i++) {
          final String trimmed = lines[i].trimLeft();
          if (trimmed.startsWith('//') || trimmed.startsWith('*')) {
            continue;
          }
          expect(
            rawPrintPattern.hasMatch(lines[i]),
            isFalse,
            reason: 'Raw print() found in ${file.path}:${i + 1}',
          );
        }
      }
    });
  });
}
