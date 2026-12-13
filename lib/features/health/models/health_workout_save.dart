import 'package:endurain/core/utils/gpx_document_builder.dart';

/// A period of a workout the user paused.
class HealthWorkoutPause {
  const HealthWorkoutPause({required this.start, required this.end});

  final DateTime start;
  final DateTime end;
}

/// One heart rate reading at [time].
class HealthWorkoutHeartRate {
  const HealthWorkoutHeartRate({required this.time, required this.bpm});

  final DateTime time;
  final int bpm;
}

/// A workout recorded in Endurain, as it is saved to Apple Health or Health
/// Connect.
///
/// [id] is the local activity id. The platform keeps it with the workout
/// (HealthKit's sync identifier, Health Connect's client record id), so
/// saving the same recording again replaces the workout instead of adding a
/// second one.
class HealthWorkoutSave {
  const HealthWorkoutSave({
    required this.id,
    required this.activityType,
    required this.start,
    required this.end,
    required this.distanceMeters,
    required this.pauses,
    required this.route,
    required this.heartRate,
  });

  final String id;

  /// The activity's API value, mapped to the platform's workout type by the
  /// native side (pinned by `test/fixtures/activity_type_vectors.json`).
  final String activityType;
  final DateTime start;
  final DateTime end;

  /// The whole workout's distance; none when it is zero.
  final double? distanceMeters;
  final List<HealthWorkoutPause> pauses;

  /// The recorded points, in time order.
  final List<GpxTrackPoint> route;

  /// Readings saved with the workout; empty when Health has heart rate for
  /// this time already.
  final List<HealthWorkoutHeartRate> heartRate;

  HealthWorkoutSave withoutHeartRate() => HealthWorkoutSave(
    id: id,
    activityType: activityType,
    start: start,
    end: end,
    distanceMeters: distanceMeters,
    pauses: pauses,
    route: route,
    heartRate: const [],
  );
}
