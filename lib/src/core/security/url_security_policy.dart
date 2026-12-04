/// Pure-Dart URI allowlist policy enforcing safe outbound navigation.
abstract final class UrlSecurityPolicy {
  /// Maximum permitted character length for any outbound URI.
  static const int maxUriLength = 2048;

  /// Explicit set of allowed outbound URI schemes.
  static const Set<String> allowedSchemes = <String>{'https', 'mailto'};

  static final RegExp _emailPattern = RegExp(
    r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
  );

  static final RegExp _controlCharacters = RegExp(r'[\x00-\x1F\x7F]');

  /// Validates [rawUrl] against [allowedSchemes] and safety constraints.
  ///
  /// Returns the parsed [Uri] when valid, or `null` when empty, oversized,
  /// malformed, or targeting a disallowed scheme.
  static Uri? parseAllowedUri(String rawUrl) {
    final String trimmed = rawUrl.trim();
    if (!_hasSafeLengthAndCharacters(trimmed)) {
      return null;
    }

    final Uri? parsed = Uri.tryParse(trimmed);
    if (parsed == null) {
      return null;
    }

    return switch (parsed.scheme.toLowerCase()) {
      'https' => _validateHttpsUri(parsed),
      'mailto' => _validateMailtoUri(parsed),
      _ => null,
    };
  }

  static bool _hasSafeLengthAndCharacters(String value) {
    if (value.isEmpty || value.length > maxUriLength) {
      return false;
    }
    return !_controlCharacters.hasMatch(value);
  }

  static Uri? _validateHttpsUri(Uri uri) {
    if (uri.host.isEmpty || uri.userInfo.isNotEmpty) {
      return null;
    }
    return uri;
  }

  static Uri? _validateMailtoUri(Uri uri) {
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
