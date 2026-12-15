import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/core/utils/tcx_document_builder.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/health/models/health_workout_save.dart';

/// Builds the [HealthWorkoutSave] of a stored recording from its record and
/// the segments of its GPX track, or of its TCX tracks when it has no route.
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
    return _save(
      record: record,
      route: route,
      pauses: _pausesBetween([
        for (final segment in segments)
          (first: segment.first.time, last: segment.last.time),
      ]),
      heartRate: [
        for (final point in route)
          if (point.heartRate case final bpm? when bpm > 0)
            HealthWorkoutHeartRate(time: point.time, bpm: bpm),
      ],
    );
  }

  /// Builds the workout of a recording without a route from the [tracks] of
  /// its TCX file: no route, heart rate from the points that carry it.
  HealthWorkoutSave buildWithoutRoute({
    required LocalActivityRecord record,
    required List<List<TcxTrackPoint>> tracks,
  }) {
    final points = [for (final track in tracks) ...track]
      ..sort((a, b) => a.time.compareTo(b.time));
    return _save(
      record: record,
      route: const [],
      pauses: _pausesBetween([
        for (final track in tracks)
          (first: track.first.time, last: track.last.time),
      ]),
      heartRate: [
        for (final point in points)
          if (point.heartRate case final bpm? when bpm > 0)
            HealthWorkoutHeartRate(time: point.time, bpm: bpm),
      ],
    );
  }

  HealthWorkoutSave _save({
    required LocalActivityRecord record,
    required List<GpxTrackPoint> route,
    required List<HealthWorkoutPause> pauses,
    required List<HealthWorkoutHeartRate> heartRate,
  }) => HealthWorkoutSave(
    id: record.id,
    activityType: record.activityType.apiValue,
    start: record.startedAt.toUtc(),
    end: record.endedAt.toUtc(),
    distanceMeters: record.distanceMeters > 0 ? record.distanceMeters : null,
    pauses: pauses,
    route: route,
    heartRate: heartRate,
  );

  /// The gaps between the end of each span and the start of the next.
  List<HealthWorkoutPause> _pausesBetween(
    List<({DateTime first, DateTime last})> spans,
  ) {
    final pauses = <HealthWorkoutPause>[];
    for (var i = 1; i < spans.length; i++) {
      final pausedAt = spans[i - 1].last;
      final resumedAt = spans[i].first;
      if (resumedAt.isAfter(pausedAt)) {
        pauses.add(HealthWorkoutPause(start: pausedAt, end: resumedAt));
      }
    }
    return pauses;
  }
}
