import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/health/models/health_workout_save.dart';

/// Builds the [HealthWorkoutSave] of a stored recording from its record and
/// the segments of its GPX track.
///
/// The recorder starts a new segment after each pause, so the gap between two
/// segments is a pause. Heart rate comes from the points that carry it.
class HealthWorkoutSaveBuilder {
  const HealthWorkoutSaveBuilder();

  HealthWorkoutSave build({
    required LocalActivityRecord record,
    required List<List<GpxTrackPoint>> segments,
  }) {
    final route = [for (final segment in segments) ...segment]
      ..sort((a, b) => a.time.compareTo(b.time));
    return HealthWorkoutSave(
      id: record.id,
      activityType: record.activityType.apiValue,
      start: record.startedAt.toUtc(),
      end: record.endedAt.toUtc(),
      distanceMeters: record.distanceMeters > 0 ? record.distanceMeters : null,
      pauses: _pausesBetween(segments),
      route: route,
      heartRate: [
        for (final point in route)
          if (point.heartRate case final bpm? when bpm > 0)
            HealthWorkoutHeartRate(time: point.time, bpm: bpm),
      ],
    );
  }

  List<HealthWorkoutPause> _pausesBetween(List<List<GpxTrackPoint>> segments) {
    final pauses = <HealthWorkoutPause>[];
    for (var i = 1; i < segments.length; i++) {
      final pausedAt = segments[i - 1].last.time;
      final resumedAt = segments[i].first.time;
      if (resumedAt.isAfter(pausedAt)) {
        pauses.add(HealthWorkoutPause(start: pausedAt, end: resumedAt));
      }
    }
    return pauses;
  }
}
