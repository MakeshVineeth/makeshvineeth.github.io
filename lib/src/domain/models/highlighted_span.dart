/// Immutable text run paired with whether it carries inline emphasis.
class HighlightedSpan {
  /// Plain display characters contained in this text run.
  final String text;

  /// Whether this run should render with strong recruiter metric emphasis.
  final bool isHighlighted;

  /// Creates an immutable [HighlightedSpan].
  const new({required this.text, required this.isHighlighted});
}
