import 'package:flutter_test/flutter_test.dart';
import 'package:makesh_gitpage/src/core/security/url_validator.dart';

void main() {
  group('UrlValidator', () {
    test('accepts valid https URLs with hosts', () {
      final Uri? uri = UrlValidator.tryParseAllowed(
        'https://makeshvineeth.github.io/portfolio/',
      );
      expect(uri, isNotNull);
      expect(uri?.scheme, 'https');
      expect(uri?.host, 'makeshvineeth.github.io');
    });

    test('accepts valid mailto URIs', () {
      final Uri? uri = UrlValidator.tryParseAllowed(
        'mailto:makeshvineeth9@gmail.com',
      );
      expect(uri, isNotNull);
      expect(uri?.scheme, 'mailto');
      expect(uri?.path, 'makeshvineeth9@gmail.com');
    });

    test('trims surrounding whitespace on valid URLs', () {
      final Uri? uri = UrlValidator.tryParseAllowed(
        '  https://www.linkedin.com/in/makeshvineeth/  ',
      );
      expect(uri, isNotNull);
      expect(uri?.host, 'www.linkedin.com');
    });

    test('rejects insecure or dangerous schemes', () {
      const List<String> disallowed = <String>[
        'http://example.com',
        'javascript:alert(1)',
        'data:text/html,<script>alert(1)</script>',
        'file:///etc/passwd',
        'vbscript:msgbox(1)',
        'ftp://example.com/file',
        'tel:+1234567890',
      ];

      for (final String url in disallowed) {
        expect(
          UrlValidator.tryParseAllowed(url),
          isNull,
          reason: 'Expected "$url" to be rejected',
        );
      }
    });

    test('rejects empty, malformed, control chars, credentials, and oversized URLs', () {
      expect(UrlValidator.tryParseAllowed(''), isNull);
      expect(UrlValidator.tryParseAllowed('   '), isNull);
      expect(UrlValidator.tryParseAllowed('https://'), isNull);
      expect(
        UrlValidator.tryParseAllowed('https://user:pass@example.com'),
        isNull,
      );
      expect(UrlValidator.tryParseAllowed('mailto:invalid-email'), isNull);
      expect(UrlValidator.tryParseAllowed('mailto:'), isNull);
      expect(
        UrlValidator.tryParseAllowed('mailto://user@example.com'),
        isNull,
      );
      expect(
        UrlValidator.tryParseAllowed('mailto:user@example.com?subject=hi'),
        isNull,
      );
      expect(
        UrlValidator.tryParseAllowed('mailto:user@example.com#frag'),
        isNull,
      );
      expect(UrlValidator.tryParseAllowed('mailto:a..b@example.com'), isNull);
      expect(
        UrlValidator.tryParseAllowed('https://example.com/\ninjected'),
        isNull,
      );
      final String oversized = 'https://example.com/${'a' * 2048}';
      expect(UrlValidator.tryParseAllowed(oversized), isNull);
    });
  });
}
