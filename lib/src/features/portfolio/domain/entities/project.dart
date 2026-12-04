/// Immutable domain entity representing a showcased engineering project.
class Project {
  const Project({
    required this.title,
    required this.url,
    this.description = '',
  });

  final String title;
  final String url;
  final String description;

  bool get hasDescription => description.isNotEmpty;
}
