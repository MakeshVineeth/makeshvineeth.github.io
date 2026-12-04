import 'package:flutter_test/flutter_test.dart';
import 'package:makesh_gitpage/src/core/security/url_security_policy.dart';

void main() {
  group('UrlSecurityPolicy', () {
    test('accepts valid https URIs', () {
      final Uri? uri = UrlSecurityPolicy.parseAllowedUri(
        'https://makeshvineeth.github.io/portfolio/',
      );
      expect(uri, isNotNull);
      expect(uri?.scheme, 'https');
      expect(uri?.host, 'makeshvineeth.github.io');
    });

    test('accepts valid mailto URIs', () {
      final Uri? uri = UrlSecurityPolicy.parseAllowedUri(
        'mailto:makeshvineeth9@gmail.com',
      );
      expect(uri, isNotNull);
      expect(uri?.scheme, 'mailto');
      expect(uri?.path, 'makeshvineeth9@gmail.com');
    });

    test('rejects insecure or dangerous URI schemes', () {
      const List<String> disallowed = <String>[
        'http://example.com',
        'javascript:alert(1)',
        'data:text/html,<script>alert(1)</script>',
        'file:///etc/passwd',
        'vbscript:msgbox(1)',
        'ftp://example.com/archive.zip',
      ];

      for (final String raw in disallowed) {
        expect(UrlSecurityPolicy.parseAllowedUri(raw), isNull);
      }
    });

    test('rejects malformed, oversized, and mailto injection inputs', () {
      expect(UrlSecurityPolicy.parseAllowedUri(''), isNull);
      expect(UrlSecurityPolicy.parseAllowedUri('   '), isNull);
      expect(UrlSecurityPolicy.parseAllowedUri('https://'), isNull);
      expect(
        UrlSecurityPolicy.parseAllowedUri('https://user:pass@example.com'),
        isNull,
      );
      expect(
        UrlSecurityPolicy.parseAllowedUri('https://example.com/\ninjected'),
        isNull,
      );
      expect(UrlSecurityPolicy.parseAllowedUri('mailto:invalid'), isNull);
      expect(
        UrlSecurityPolicy.parseAllowedUri('mailto://user@example.com'),
        isNull,
      );
      expect(
        UrlSecurityPolicy.parseAllowedUri('mailto:user@example.com?subject=hi'),
        isNull,
      );
      expect(
        UrlSecurityPolicy.parseAllowedUri('mailto:user@example.com#frag'),
        isNull,
      );
      expect(
        UrlSecurityPolicy.parseAllowedUri('mailto:a..b@example.com'),
        isNull,
      );
      final String oversized = 'https://example.com/${'a' * 2048}';
      expect(UrlSecurityPolicy.parseAllowedUri(oversized), isNull);
    });
  });
}
