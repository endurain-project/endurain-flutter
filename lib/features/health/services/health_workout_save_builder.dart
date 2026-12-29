import 'dart:io';
import 'dart:isolate';

import 'package:endurain/core/models/activity_file_format.dart';
import 'package:endurain/core/models/time_span.dart';
import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/core/utils/gpx_track_reader.dart';
import 'package:endurain/core/utils/tcx_document_builder.dart';
import 'package:endurain/core/utils/tcx_document_parser.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/health/models/health_workout_save.dart';

/// Builds the [HealthWorkoutSave] of a stored recording from its record and
/// the segments of its GPX track, or of its TCX tracks when it has no route.
///
/// The pauses are those stored with the recording. An older record has none
/// stored; the recorder starts a new segment after each pause, so the gaps
/// between its segments stand in for them, although a while without a GPS fix
/// leaves one too. Heart rate comes from the points that carry it.
class HealthWorkoutSaveBuilder {
  const HealthWorkoutSaveBuilder();

  /// Builds the workout of [record] from its activity file at [path].
  ///
  /// Runs on a background isolate: the file of a long recording is megabytes
  /// of text, which would hold up the UI.
  Future<HealthWorkoutSave> buildFromFile({
    required LocalActivityRecord record,
    required String path,
  }) => Isolate.run(() => _readFile(record, path));

  Future<HealthWorkoutSave> _readFile(
    LocalActivityRecord record,
    String path,
  ) async {
    if (record.fileFormat == ActivityFileFormat.tcx) {
      final tcx = await File(path).readAsString();
      return buildWithoutRoute(record: record, tracks: parseTcxTracks(tcx));
    }
    final segments = <int, List<GpxTrackPoint>>{};
    await for (final (:segment, :point) in readGpxFile(path)) {
      (segments[segment] ??= []).add(point);
    }
    return build(record: record, segments: segments.values.toList());
  }

  HealthWorkoutSave build({
    required LocalActivityRecord record,
    required List<List<GpxTrackPoint>> segments,
  }) {
    final route = [for (final segment in segments) ...segment]
      ..sort((a, b) => a.time.compareTo(b.time));
    return _save(
      record: record,
      route: route,
      spans: [
        for (final segment in segments)
          (start: segment.first.time, end: segment.last.time),
      ],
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
      spans: [
        for (final track in tracks)
          (start: track.first.time, end: track.last.time),
      ],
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
    required List<TimeSpan> spans,
    required List<HealthWorkoutHeartRate> heartRate,
  }) => HealthWorkoutSave(
    id: record.id,
    activityType: record.activityType.apiValue,
    start: record.startedAt.toUtc(),
    end: record.endedAt.toUtc(),
    distanceMeters: record.distanceMeters > 0 ? record.distanceMeters : null,
    pauses: _pausesWithin(record, record.pauses ?? _gapsBetween(spans)),
    route: route,
    heartRate: heartRate,
  );

  /// [pauses], which are in time order, clamped to the time of [record] and to
  /// the end of the pause before, without the empty ones: Health takes neither
  /// a pause outside the workout nor two that overlap.
  List<HealthWorkoutPause> _pausesWithin(
    LocalActivityRecord record,
    List<TimeSpan> pauses,
  ) {
    final within = <HealthWorkoutPause>[];
    var from = record.startedAt;
    for (final pause in pauses) {
      final start = pause.start.isBefore(from) ? from : pause.start;
      final end = pause.end.isAfter(record.endedAt)
          ? record.endedAt
          : pause.end;
      if (end.isAfter(start)) {
        within.add(HealthWorkoutPause(start: start, end: end));
        from = end;
      }
    }
    return within;
  }

  /// The gaps between the end of each span and the start of the next.
  List<TimeSpan> _gapsBetween(List<TimeSpan> spans) => [
    for (var i = 1; i < spans.length; i++)
      (start: spans[i - 1].end, end: spans[i].start),
  ];
}
