/// Immutable domain metadata for a single bundled application screenshot.
class ProjectScreenshot {
  /// Relative Flutter asset path to the optimized screenshot image.
  final String assetPath;

  /// Concise screen caption displayed inside the gallery viewer.
  final String caption;

  /// Whether preview cards should crop from the top edge instead of centering.
  final bool alignTop;

  /// Creates an immutable [ProjectScreenshot].
  const new({
    required this.assetPath,
    required this.caption,
    this.alignTop = false,
  });
}
