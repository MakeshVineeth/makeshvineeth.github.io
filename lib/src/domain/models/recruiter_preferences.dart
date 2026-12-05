/// Strength of a location or work-arrangement preference.
enum PreferenceLevel {
  /// Most preferred option.
  first('1st choice'),

  /// Second most preferred option.
  second('2nd choice'),

  /// Acceptable option without a stated ranking.
  open('Also open to'),

  /// Acceptable only when no better option exists.
  lowest('Lowest preference');

  /// Human-readable label describing this preference level.
  final String label;

  /// Creates a [PreferenceLevel].
  const new(this.label);
}

/// Single ranked preference such as a city or a work arrangement.
class PreferenceItem {
  /// Display name of the city or work arrangement.
  final String label;

  /// Preference strength attached to [label].
  final PreferenceLevel level;

  /// Creates an immutable [PreferenceItem].
  const new({required this.label, required this.level});
}

/// Recruiter-facing hiring preferences kept separate from career history.
class RecruiterPreferences {
  /// Work locations ordered from most to least preferred.
  final List<PreferenceItem> locations;

  /// Work arrangements ordered from most to least preferred.
  final List<PreferenceItem> workArrangements;

  /// Optional generic joining-timeline note; hidden when `null`.
  final String? joiningTimelineNote;

  /// Creates immutable [RecruiterPreferences].
  const new({
    this.locations = const <PreferenceItem>[],
    this.workArrangements = const <PreferenceItem>[],
    this.joiningTimelineNote,
  });

  /// Whether no preference data has been provided.
  bool get isEmpty =>
      locations.isEmpty &&
      workArrangements.isEmpty &&
      joiningTimelineNote == null;
}
