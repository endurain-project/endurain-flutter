import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/features/activity/models/activity_recording_stats.dart';
import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/append_only_list.dart';
import 'package:endurain/features/activity/services/activity_stats_calculator.dart';
import 'package:endurain/features/activity/services/activity_track_outlier_filter.dart';
import 'package:latlong2/latlong.dart';

/// Consecutive points to append to a recording's track: they continue the last
/// segment, or open a new one when [startsNewSegment] is set.
class TrackRun {
  const TrackRun(this.points, {this.startsNewSegment = false});

  final List<ActivityTrackPoint> points;
  final bool startsNewSegment;
}

/// Applies [runs] in order: calls [startSegment] where a run opens a segment
/// (a run with [TrackRun.startsNewSegment], or the first one when
/// [hasSegment] is false) and [addPoint] for every point. Empty runs are
/// skipped. Returns whether a segment is open afterwards.
bool applyTrackRuns(
  Iterable<TrackRun> runs, {
  required bool hasSegment,
  required void Function() startSegment,
  required void Function(ActivityTrackPoint point) addPoint,
}) {
  var open = hasSegment;
  for (final run in runs) {
    if (run.points.isEmpty) {
      continue;
    }
    if (run.startsNewSegment || !open) {
      startSegment();
      open = true;
    }
    run.points.forEach(addPoint);
  }
  return open;
}

/// What a recording's track amounts to, without its points.
///
/// The points themselves stay in the recorder's durable store; a track keeps
/// only what the live UI needs: the stats, the route to draw and the first and
/// last points. Appending costs time proportional to the points added, and
/// memory grows only by the route's coordinates, so a long recording neither
/// slows down nor holds every point in memory.
///
/// A track is immutable: [append] and [startSegment] return a new one.
class RecordedTrack {
  /// An empty track of [activityType], whose speed limit the outlier filter
  /// applies, that captures its distance at each of [lapTimes] (see
  /// [markLap]).
  RecordedTrack({
    ActivityType? activityType,
    ActivityTrackOutlierFilter outlierFilter =
        const ActivityTrackOutlierFilter(),
    Iterable<DateTime> lapTimes = const [],
  }) : this._(
         filter: outlierFilter.start(activityType),
         filtered: _FilteredTrack(
           ActivityStatsAccumulator(
             minimumIntervalSeconds: outlierFilter.minimumIntervalSeconds,
           ),
         )..addLaps(lapTimes),
         pointCount: 0,
         segmentCount: 0,
         firstPoint: null,
         lastPoint: null,
         lastSegmentHasPoints: false,
         chunks: const [],
       );

  RecordedTrack._({
    required TrackOutlierFilterStream filter,
    required _FilteredTrack filtered,
    required this.pointCount,
    required this.segmentCount,
    required this.firstPoint,
    required this.lastPoint,
    required this.lastSegmentHasPoints,
    required List<List<LatLng>> chunks,
  }) : _filter = filter,
       _filtered = filtered,
       route = List.unmodifiable(chunks);

  /// Most coordinates in one [route] polyline. A full chunk is never changed
  /// again, so the map converts and projects only the newest one as the
  /// route grows.
  static const int routeChunkLength = 256;

  final TrackOutlierFilterStream _filter;
  final _FilteredTrack _filtered;

  /// Points recorded, before the outlier filter.
  final int pointCount;

  /// Segments recorded; a new one starts on every resume.
  final int segmentCount;

  final ActivityTrackPoint? firstPoint;
  final ActivityTrackPoint? lastPoint;

  /// Whether the newest segment holds a point yet.
  final bool lastSegmentHasPoints;

  /// The recorded route as polylines, unfiltered, in order. A segment spans
  /// one or more chunks; consecutive chunks of a segment share their joining
  /// point so the line stays unbroken. Every chunk but the last keeps its
  /// identity as the track grows, so callers can cache work per chunk.
  final List<List<LatLng>> route;

  /// The filter output with its held-back head settled, as it is once the
  /// track ends.
  late final _FilteredTrack _settled = () {
    final settled = _filtered.copy();
    _filter.copy().finish(settled);
    return settled;
  }();

  /// The stats of the filtered track.
  late final ActivityRecordingStats stats = _settled.stats.stats;

  /// The bounding box of the filtered track, or `null` without points.
  GpxBounds? get bounds => _settled.bounds;

  /// Whether any filtered point carries a heart-rate reading.
  bool get hasHeartRate => _settled.hasHeartRate;

  /// Whether any filtered point carries a cadence reading.
  bool get hasCadence => _settled.hasCadence;

  /// Whether any filtered point carries a power reading.
  bool get hasPower => _settled.hasPower;

  /// The filtered distance at each lap time, in the order marked: the
  /// distance before the first filtered point at or after that time. A time
  /// no filtered point has reached yet reports the distance so far.
  late final List<double> lapDistancesMeters = _settled.lapDistances;

  /// This track followed by [runs].
  RecordedTrack append(Iterable<TrackRun> runs) {
    final next = _Builder(this);
    applyTrackRuns(
      runs,
      hasSegment: segmentCount > 0,
      startSegment: next.startSegment,
      addPoint: next.addPoint,
    );
    return next.pointCount == pointCount && next.segmentCount == segmentCount
        ? this
        : next.build();
  }

  /// This track with a new, empty segment opened.
  RecordedTrack startSegment() => (_Builder(this)..startSegment()).build();

  /// This track capturing its distance at [at], a lap time later than any
  /// marked before.
  ///
  /// The distance is taken when the first filtered point at or after [at]
  /// arrives, so points recorded before the press but delivered after it
  /// still count towards the lap it closes, and a track rebuilt from the
  /// store with the same lap times gives the same distances. A track whose
  /// filtered points already passed [at] captures its distance now.
  RecordedTrack markLap(DateTime at) =>
      (_Builder(this).._filtered.addLaps([at])).build();
}

/// A mutable copy of a [RecordedTrack] that [RecordedTrack.append] fills.
class _Builder {
  _Builder(RecordedTrack track)
    : _filter = track._filter.copy(),
      _filtered = track._filtered.copy(),
      pointCount = track.pointCount,
      segmentCount = track.segmentCount,
      _firstPoint = track.firstPoint,
      _lastPoint = track.lastPoint,
      _lastSegmentHasPoints = track.lastSegmentHasPoints,
      _chunks = List.of(track.route);

  final TrackOutlierFilterStream _filter;
  final _FilteredTrack _filtered;
  int pointCount;
  int segmentCount;
  ActivityTrackPoint? _firstPoint;
  ActivityTrackPoint? _lastPoint;
  bool _lastSegmentHasPoints;
  final List<List<LatLng>> _chunks;

  void startSegment() {
    _filter.startSegment(_filtered);
    segmentCount += 1;
    _lastSegmentHasPoints = false;
    _chunks.add(AppendOnlyList<LatLng>());
  }

  void addPoint(ActivityTrackPoint point) {
    _filter.addPoint(point, _filtered);
    pointCount += 1;
    _firstPoint ??= point;
    _lastPoint = point;
    _lastSegmentHasPoints = true;
    final coordinate = LatLng(point.latitude, point.longitude);
    final open = _chunks.last as AppendOnlyList<LatLng>;
    if (open.length < RecordedTrack.routeChunkLength) {
      _chunks.last = open.appended([coordinate]);
    } else {
      _chunks.add(AppendOnlyList<LatLng>.of([open.last, coordinate]));
    }
  }

  RecordedTrack build() => RecordedTrack._(
    filter: _filter,
    filtered: _filtered,
    pointCount: pointCount,
    segmentCount: segmentCount,
    firstPoint: _firstPoint,
    lastPoint: _lastPoint,
    lastSegmentHasPoints: _lastSegmentHasPoints,
    chunks: _chunks,
  );
}

/// The outlier filter's output reduced to stats, bounds and the sensor
/// readings present.
class _FilteredTrack implements TrackPointSink {
  _FilteredTrack(this.stats);

  final ActivityStatsAccumulator stats;

  /// Lap times no filtered point has reached yet, oldest first.
  List<DateTime> _pendingLaps = const [];

  /// The distance captured at each lap time reached, in order.
  List<double> _capturedLaps = const [];
  DateTime? _lastTimestamp;
  double? _minLatitude;
  double? _minLongitude;
  double? _maxLatitude;
  double? _maxLongitude;
  bool hasHeartRate = false;
  bool hasCadence = false;
  bool hasPower = false;

  _FilteredTrack copy() => _FilteredTrack(stats.copy())
    .._pendingLaps = _pendingLaps
    .._capturedLaps = _capturedLaps
    .._lastTimestamp = _lastTimestamp
    .._minLatitude = _minLatitude
    .._minLongitude = _minLongitude
    .._maxLatitude = _maxLatitude
    .._maxLongitude = _maxLongitude
    ..hasHeartRate = hasHeartRate
    ..hasCadence = hasCadence
    ..hasPower = hasPower;

  /// The captured lap distances, then the current distance for each lap time
  /// not reached yet.
  List<double> get lapDistances => List.unmodifiable([
    ..._capturedLaps,
    for (final _ in _pendingLaps) stats.distanceMeters,
  ]);

  /// Captures the distance at [times], or holds them until a filtered point
  /// reaches them.
  void addLaps(Iterable<DateTime> times) {
    for (final time in times) {
      final last = _lastTimestamp;
      if (_pendingLaps.isEmpty && last != null && !last.isBefore(time)) {
        _capturedLaps = [..._capturedLaps, stats.distanceMeters];
      } else {
        _pendingLaps = [..._pendingLaps, time];
      }
    }
  }

  GpxBounds? get bounds {
    if (_minLatitude == null) {
      return null;
    }
    return GpxBounds(
      minLatitude: _minLatitude!,
      minLongitude: _minLongitude!,
      maxLatitude: _maxLatitude!,
      maxLongitude: _maxLongitude!,
    );
  }

  @override
  void startSegment() => stats.startSegment();

  @override
  void addPoint(ActivityTrackPoint point) {
    // A point at or after a lap time belongs to the lap that time opens, so
    // the step reaching it does too: capture the distance before it.
    while (_pendingLaps.isNotEmpty &&
        !point.timestamp.isBefore(_pendingLaps.first)) {
      _capturedLaps = [..._capturedLaps, stats.distanceMeters];
      _pendingLaps = _pendingLaps.sublist(1);
    }
    _lastTimestamp = point.timestamp;
    stats.addPoint(point);
    // Same comparisons as [GpxBounds.fromPoints].
    final latitude = point.latitude;
    final longitude = point.longitude;
    if (_minLatitude == null || latitude < _minLatitude!) {
      _minLatitude = latitude;
    }
    if (_minLongitude == null || longitude < _minLongitude!) {
      _minLongitude = longitude;
    }
    if (_maxLatitude == null || latitude > _maxLatitude!) {
      _maxLatitude = latitude;
    }
    if (_maxLongitude == null || longitude > _maxLongitude!) {
      _maxLongitude = longitude;
    }
    hasHeartRate = hasHeartRate || point.heartRateBpm != null;
    hasCadence = hasCadence || point.cadenceRpm != null;
    hasPower = hasPower || point.powerWatts != null;
  }
}
