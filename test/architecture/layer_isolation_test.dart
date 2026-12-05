import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Architecture & Code Hygiene Gates', () {
    test('domain and core/security layers contain zero Flutter UI, web, or plugin imports', () {
      final Directory srcDir = Directory('lib/src');
      expect(srcDir.existsSync(), isTrue);

      const List<String> forbiddenPrefixes = <String>[
        'package:flutter/',
        'package:material_ui/',
        'package:cupertino_ui/',
        'package:google_fonts/',
        'package:share_plus/',
        'package:url_launcher/',
        'package:provider/',
        'dart:ui',
        'dart:html',
        'dart:js',
        'dart:js_interop',
        'package:web/',
      ];

      final List<File> pureDartFiles = srcDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((File file) {
            final String normalized = file.path.replaceAll(r'\', '/');
            return normalized.endsWith('.dart') &&
                (normalized.contains('/domain/') ||
                    normalized.contains('/core/security/'));
          })
          .toList();

      expect(pureDartFiles, isNotEmpty);

      final RegExp importPattern = RegExp(
        r'''^\s*import\s+['"]([^'"]+)['"]''',
        multiLine: true,
      );

      for (final File file in pureDartFiles) {
        final String source = file.readAsStringSync();
        for (final RegExpMatch match in importPattern.allMatches(source)) {
          final String importUri = match.group(1) ?? '';
          for (final String forbidden in forbiddenPrefixes) {
            expect(
              importUri.startsWith(forbidden),
              isFalse,
              reason:
                  'Forbidden import "$importUri" found in pure-Dart file ${file.path}',
            );
          }
        }
      }
    });

    test('lib/ contains zero raw print() calls', () {
      final List<File> dartFiles = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((File file) => file.path.endsWith('.dart'))
          .toList();

      expect(dartFiles, isNotEmpty);

      final RegExp rawPrintPattern = RegExp(r'(^|[^\w.])print\s*\(');
      for (final File file in dartFiles) {
        final List<String> lines = file.readAsLinesSync();
        for (int index = 0; index < lines.length; index++) {
          final String trimmed = lines[index].trimLeft();
          if (trimmed.startsWith('//') || trimmed.startsWith('*')) {
            continue;
          }
          expect(
            rawPrintPattern.hasMatch(lines[index]),
            isFalse,
            reason: 'Raw print() found in ${file.path}:${index + 1}',
          );
        }
      }
    });
  });
}
