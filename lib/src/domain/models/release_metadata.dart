/// Immutable freshness and downloadable resume metadata for the portfolio.
class ReleaseMetadata {
  /// Semantic application version synchronized with `pubspec.yaml`.
  final String siteVersion;

  /// Human-readable date when the portfolio site was last released.
  final String siteUpdatedLabel;

  /// Filename of the published public PDF resume.
  final String resumeFileName;

  /// Human-readable date when the public PDF resume was last modified.
  final String resumeUpdatedLabel;

  /// Public viewer URL for the latest resume on Google Drive.
  final String resumeViewUrl;

  /// Direct HTTPS download URL for the latest PDF resume.
  final String resumeDownloadUrl;

  /// Canonical public HTTPS URL of the portfolio website for sharing.
  final String portfolioUrl;

  /// Bundled high-resolution page assets rendered from the active PDF resume.
  final List<String> resumePreviewPages;

  /// Creates an immutable [ReleaseMetadata].
  const new({
    required this.siteVersion,
    required this.siteUpdatedLabel,
    required this.resumeFileName,
    required this.resumeUpdatedLabel,
    required this.resumeViewUrl,
    required this.resumeDownloadUrl,
    required this.portfolioUrl,
    this.resumePreviewPages = const <String>[],
  });
}
