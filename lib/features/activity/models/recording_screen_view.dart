/// What the recording screen shows while a recording is active.
enum RecordingScreenView {
  /// The large live stats and splits.
  stats('stats'),

  /// The map with the route and the controls over it.
  map('map');

  const RecordingScreenView(this.storedValue);

  /// The value saved in preferences.
  final String storedValue;

  /// The other view, the one the toggle switches to.
  RecordingScreenView get other => switch (this) {
    stats => map,
    map => stats,
  };

  /// The view saved as [value]; stats for a missing or unknown value.
  static RecordingScreenView fromStored(String? value) {
    return value == map.storedValue ? map : stats;
  }
}
