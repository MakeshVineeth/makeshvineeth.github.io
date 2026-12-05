/// Immutable domain metadata for a single bundled application screenshot.
class ProjectScreenshot {
  /// Relative Flutter asset path to the optimized screenshot image.
  final String assetPath;

  /// Concise screen caption displayed inside the gallery viewer.
  final String caption;

  /// Creates an immutable [ProjectScreenshot].
  const new({required this.assetPath, required this.caption});
}
