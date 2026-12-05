/// Semantic classification for footer and social navigation items.
enum SocialLinkKind {
  /// Direct email contact via `mailto:`.
  email,

  /// Public privacy policy web page.
  privacy,

  /// Google Play Store developer catalog.
  playStore,

  /// Professional LinkedIn profile.
  linkedIn,

  /// Public X profile.
  x,

  /// Public GitHub profile.
  github,

  /// Non-interactive copyright notice.
  copyright,
}

/// Immutable footer or social item rendered in the portfolio footer.
class SocialLink {
  /// Display label shown to the visitor.
  final String label;

  /// Semantic link category.
  final SocialLinkKind kind;

  /// Optional outbound URI string; empty for non-interactive items.
  final String url;

  /// Creates an immutable [SocialLink].
  const new({required this.label, required this.kind, this.url = ''});

  /// Whether activating this item should open an external URI.
  bool get isNavigable => url.isNotEmpty;
}
