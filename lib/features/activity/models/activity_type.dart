import 'package:endurain/core/utils/tcx_document_builder.dart';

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

  /// The sport a TCX file names for this activity.
  ///
  /// TCX names only running, biking and other, so walks and hikes are written
  /// as other; the server types them as a workout until their type is set
  /// ([needsServerTypeAfterTcxUpload]).
  TcxSport get tcxSport => switch (this) {
    ActivityType.run => TcxSport.running,
    ActivityType.ride => TcxSport.biking,
    ActivityType.walk ||
    ActivityType.hike ||
    ActivityType.other => TcxSport.other,
  };

  /// Whether the server types this activity as a workout from a TCX file and
  /// its type must be set after the upload: TCX names no walk or hike.
  bool get needsServerTypeAfterTcxUpload => switch (this) {
    ActivityType.walk || ActivityType.hike => true,
    ActivityType.run || ActivityType.ride || ActivityType.other => false,
  };

  static ActivityType fromApiValue(String? value) {
    for (final type in values) {
      if (type.apiValue == value) {
        return type;
      }
    }
    return ActivityType.other;
  }
}
