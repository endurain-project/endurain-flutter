enum ActivityType {
  run('run'),
  ride('ride'),
  walk('walk'),
  hike('hike'),
  other('other');

  const ActivityType(this.apiValue);

  final String apiValue;

  /// Whether a GPX holds the cadence of this activity as the rate of one leg,
  /// half the steps per minute the app records and shows.
  ///
  /// The server doubles it for these activities only: it stores the cadence of
  /// a walk or hike as the file holds it.
  bool get hasOneLegGpxCadence => this == ActivityType.run;

  static ActivityType fromApiValue(String? value) {
    for (final type in values) {
      if (type.apiValue == value) {
        return type;
      }
    }
    return ActivityType.other;
  }
}
