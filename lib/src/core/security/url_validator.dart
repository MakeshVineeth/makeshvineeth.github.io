/// Pure-Dart URL validator enforcing an explicit scheme allowlist
/// and rejecting malformed, oversized, or potentially dangerous URIs.
abstract final class UrlValidator {
  static const int maxUrlLength = 2048;

  static const Set<String> allowedSchemes = <String>{'https', 'mailto'};

  static final RegExp _emailPattern = RegExp(
    r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
  );

  static final RegExp _controlCharsPattern = RegExp(r'[\x00-\x1F\x7F]');

  /// Parses and validates [rawUrl]. Returns a safe [Uri] if valid,
  /// or `null` if rejected.
  static Uri? tryParseAllowed(String rawUrl) {
    final String trimmed = rawUrl.trim();
    if (!_hasValidLengthAndChars(trimmed)) {
      return null;
    }

    final Uri? uri = Uri.tryParse(trimmed);
    if (uri == null || !allowedSchemes.contains(uri.scheme.toLowerCase())) {
      return null;
    }

    return switch (uri.scheme.toLowerCase()) {
      'https' => _validateHttps(uri),
      'mailto' => _validateMailto(uri),
      _ => null,
    };
  }

  static bool _hasValidLengthAndChars(String value) {
    if (value.isEmpty || value.length > maxUrlLength) {
      return false;
    }
    return !_controlCharsPattern.hasMatch(value);
  }

  static Uri? _validateHttps(Uri uri) {
    if (uri.host.isEmpty || uri.userInfo.isNotEmpty) {
      return null;
    }
    return uri;
  }

  static Uri? _validateMailto(Uri uri) {
    if (uri.hasAuthority || uri.hasQuery || uri.hasFragment) {
      return null;
    }
    final String address = uri.path.trim();
    if (address.isEmpty ||
        address.contains('..') ||
        !_emailPattern.hasMatch(address)) {
      return null;
    }
    return uri;
  }
}
