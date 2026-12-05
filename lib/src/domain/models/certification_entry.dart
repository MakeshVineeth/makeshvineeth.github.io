/// Immutable professional credential or certification record.
class CertificationEntry {
  /// Stable identifier used for widget keys and modal previews.
  final String id;

  /// Full official certification name.
  final String title;

  /// Issuing organization or vendor name.
  final String issuer;

  /// Optional issue date displayed beneath the issuer label.
  final String? issuedDate;

  /// Optional official HTTPS verification URL for this credential.
  final String? credentialUrl;

  /// Optional concise label for the verification hyperlink button.
  final String? credentialLabel;

  /// Optional bundled asset path displaying the achieved certificate image.
  final String? imageAssetPath;

  /// Creates an immutable [CertificationEntry].
  const new({
    required this.id,
    required this.title,
    required this.issuer,
    this.issuedDate,
    this.credentialUrl,
    this.credentialLabel,
    this.imageAssetPath,
  });
}
