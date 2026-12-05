/// Sort strategies supported by the project showcase grid.
enum ProjectSortMode {
  /// Orders projects by most recently updated release date first.
  lastUpdated('Latest'),

  /// Orders flagship projects by engineering and user impact first.
  impact('Most impactful');

  /// Short label displayed on sort controls.
  final String label;

  const ProjectSortMode(this.label);
}
