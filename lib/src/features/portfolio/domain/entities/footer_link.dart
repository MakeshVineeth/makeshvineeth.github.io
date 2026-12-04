/// Immutable domain entity representing an item in the portfolio footer.
class FooterLink {
  const FooterLink({required this.label, this.url = ''});

  final String label;
  final String url;

  bool get isClickable => url.isNotEmpty;
}
