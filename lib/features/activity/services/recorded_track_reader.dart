import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/recorded_activity_point.dart';
import 'package:endurain/features/activity/models/recorded_track.dart';
import 'package:endurain/features/activity/services/activity_location_recorder.dart';

/// Splits recorded points into [TrackRun]s: a new segment starts whenever the
/// recorder's segment index changes after the current segment has points.
///
/// Keeps the last segment index seen, so consecutive batches of one
/// recording split the same way as the whole stored track would.
class TrackRunSplitter {
  TrackRunSplitter({int? lastSegmentIndex})
    : _lastSegmentIndex = lastSegmentIndex;

  int? _lastSegmentIndex;

  /// The segment index of the last point split, or `null` before any.
  int? get lastSegmentIndex => _lastSegmentIndex;

  /// [points] as runs to append to a track whose newest segment holds points
  /// when [segmentHasPoints] is set.
  List<TrackRun> split(
    List<RecordedActivityPoint> points, {
    required bool segmentHasPoints,
    required ActivityTrackPoint Function(RecordedActivityPoint point)
    toTrackPoint,
  }) {
    final runs = <TrackRun>[];
    var current = <ActivityTrackPoint>[];
    var startsNewSegment = false;
    var hasPoints = segmentHasPoints;
    for (final recordedPoint in points) {
      if (_lastSegmentIndex != recordedPoint.segmentIndex && hasPoints) {
        if (current.isNotEmpty) {
          runs.add(TrackRun(current, startsNewSegment: startsNewSegment));
        }
        current = <ActivityTrackPoint>[];
        startsNewSegment = true;
      }
      current.add(toTrackPoint(recordedPoint));
      hasPoints = true;
      _lastSegmentIndex = recordedPoint.segmentIndex;
    }
    if (current.isNotEmpty) {
      runs.add(TrackRun(current, startsNewSegment: startsNewSegment));
    }
    return runs;
  }
}

/// One page of a recorder's stored points and the stored-entry offset it
/// starts at.
typedef RecordedPointPage = ({int offset, List<RecordedActivityPoint> points});

/// A track rebuilt from a recorder's store, with what is needed to continue
/// it from live point batches.
typedef StoredTrack = ({
  RecordedTrack track,
  int storedCount,
  int? lastSegmentIndex,
});

/// Reads a recording's points from the recorder's durable store one page at
/// a time, so the whole track is never held in memory.
class RecordedTrackReader {
  RecordedTrackReader({
    required ActivityLocationRecorder recorder,
    required ActivityTrackPoint Function(RecordedActivityPoint point)
    toTrackPoint,
    this.pageSize = defaultPageSize,
  }) : _recorder = recorder,
       _toTrackPoint = toTrackPoint;

  /// Points per recorder read: large enough that a long track takes few
  /// channel calls, small enough that one page stays a few hundred kilobytes.
  static const int defaultPageSize = 1000;

  final ActivityLocationRecorder _recorder;
  final ActivityTrackPoint Function(RecordedActivityPoint point) _toTrackPoint;

  /// Points per read.
  final int pageSize;

  /// Whether the store holds any point.
  Future<bool> hasPoints() async =>
      (await _recorder.drain(limit: 1)).isNotEmpty;

  /// The stored points from [sinceOffset] to the end of the store.
  ///
  /// Offsets count stored entries, so they advance by
  /// [RecordedActivityPointBatch.sourceCountOf], never by the parsed length.
  Stream<RecordedPointPage> pages({int sinceOffset = 0}) async* {
    var offset = sinceOffset;
    while (true) {
      final points = await _recorder.drain(
        sinceOffset: offset,
        limit: pageSize,
      );
      final count = RecordedActivityPointBatch.sourceCountOf(points);
      if (count > 0) {
        yield (offset: offset, points: points);
      }
      if (count < pageSize) {
        return;
      }
      offset += count;
    }
  }

  /// The stored track as runs, one list per page.
  Stream<List<TrackRun>> runs() async* {
    final splitter = TrackRunSplitter();
    var hasPoints = false;
    await for (final page in pages()) {
      final runs = splitter.split(
        page.points,
        segmentHasPoints: hasPoints,
        toTrackPoint: _toTrackPoint,
      );
      hasPoints = hasPoints || runs.isNotEmpty;
      yield runs;
    }
  }

  /// The whole stored track of [activityType], rebuilt page by page, with its
  /// distance captured at each of [lapTimes]. A store without points gives a
  /// track with one empty segment.
  Future<StoredTrack> read(
    ActivityType? activityType, {
    Iterable<DateTime> lapTimes = const [],
  }) async {
    final splitter = TrackRunSplitter();
    var track = RecordedTrack(activityType: activityType, lapTimes: lapTimes);
    var storedCount = 0;
    await for (final page in pages()) {
      track = track.append(
        splitter.split(
          page.points,
          segmentHasPoints: track.lastSegmentHasPoints,
          toTrackPoint: _toTrackPoint,
        ),
      );
      storedCount =
          page.offset + RecordedActivityPointBatch.sourceCountOf(page.points);
    }
    if (track.segmentCount == 0) {
      track = track.startSegment();
    }
    return (
      track: track,
      storedCount: storedCount,
      lastSegmentIndex: splitter.lastSegmentIndex,
    );
  }
}
