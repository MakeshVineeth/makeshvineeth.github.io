/// Immutable professional credential or certification record.
class CertificationEntry {
  /// Full official certification name.
  final String title;

  /// Issuing organization or vendor name.
  final String issuer;

  /// Creates an immutable [CertificationEntry].
  const new({required this.title, required this.issuer});
}
