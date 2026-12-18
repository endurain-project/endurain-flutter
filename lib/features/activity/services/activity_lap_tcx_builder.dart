import 'package:endurain/core/utils/gpx_track_reader.dart';
import 'package:endurain/core/utils/tcx_document_builder.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';

/// How many points are written before the document so far is handed on, so a
/// long track is streamed instead of held in memory.
const int _pointsPerChunk = 1000;

/// The TCX document of a recording with [laps], built from the [points] of its
/// GPX, yielded in chunks.
///
/// Each lap becomes a `Lap` with its stored time and distance and the points
/// from its start up to the next lap's start; a point exactly at a lap's start
/// belongs to that lap, as the server windows laps. A `Track` holds the points
/// of one GPX segment within one lap, so the gap between two is a pause. A lap
/// without points is written without a track.
///
/// Throws [ArgumentError] when [laps] is empty: a recording without laps
/// uploads its GPX.
Stream<String> lappedTcxChunks({
  required ActivityType activityType,
  required List<RecordingLap> laps,
  required Stream<GpxSegmentPoint> points,
}) async* {
  if (laps.isEmpty) {
    throw ArgumentError.value(laps, 'laps', 'must hold at least one lap');
  }
  final buffer = StringBuffer();
  final writer = TcxDocumentWriter(
    buffer,
    cadenceOnFoot: activityType.isOnFoot,
  )..writeHeader(sport: activityType.tcxSport, startedAt: laps.first.startedAt);
  void beginLap(RecordingLap lap) => writer.beginLap(
    startedAt: lap.startedAt,
    totalTimeSeconds: lap.durationSeconds.toDouble(),
    distanceMeters: lap.distanceMeters,
  );

  var lapIndex = 0;
  beginLap(laps.first);
  int? trackSegment;
  var pending = 0;
  await for (final (:segment, :point) in points) {
    while (lapIndex + 1 < laps.length &&
        !point.time.isBefore(laps[lapIndex + 1].startedAt)) {
      if (trackSegment != null) {
        writer.endTrack();
        trackSegment = null;
      }
      writer.endLap();
      lapIndex++;
      beginLap(laps[lapIndex]);
    }
    if (trackSegment != segment) {
      if (trackSegment != null) {
        writer.endTrack();
      }
      writer.beginTrack();
      trackSegment = segment;
    }
    writer.writePoint(
      TcxTrackPoint(
        time: point.time,
        latitude: point.latitude,
        longitude: point.longitude,
        altitudeMeters: point.elevationMeters,
        heartRate: point.heartRate,
        cadence: point.cadence,
        powerWatts: point.powerWatts,
      ),
    );
    if (++pending == _pointsPerChunk) {
      yield buffer.toString();
      buffer.clear();
      pending = 0;
    }
  }
  if (trackSegment != null) {
    writer.endTrack();
  }
  writer.endLap();
  for (final lap in laps.skip(lapIndex + 1)) {
    beginLap(lap);
    writer.endLap();
  }
  writer.writeFooter();
  yield buffer.toString();
}
