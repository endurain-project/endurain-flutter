import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/services/geo_distance.dart';

/// Receives a track in order: a segment is opened with [startSegment] and
/// filled with [addPoint].
abstract interface class TrackPointSink {
  void startSegment();

  void addPoint(ActivityTrackPoint point);
}

/// Removes GPS fixes that imply a speed the activity cannot reach.
///
/// Every recorder (Dart, Android, iOS) only rejects jumps above ~90 m/s, so a
/// fix that is a few tens of metres off still reaches the track. Because speed
/// is derived from position deltas, one such fix, especially the first fix after
/// a pause or one closely following its predecessor, becomes the activity's
/// max speed and a spike in the pace chart.
///
/// The filter runs where all recorders converge: when building the GPX for
/// upload and when computing the on-device stats, so both show the same data.
/// It works on a stream of points (see [TrackOutlierFilterStream]) so neither
/// needs the whole track in memory.
class ActivityTrackOutlierFilter {
  const ActivityTrackOutlierFilter({
    this.minimumIntervalSeconds = 1,
    this.maxConsecutiveDrops = 3,
  });

  /// Time deltas shorter than this are treated as this long, so a pair of
  /// fixes a fraction of a second apart cannot inflate the speed.
  final double minimumIntervalSeconds;

  /// After this many rejected fixes in a row the next one is accepted, so a
  /// genuine relocation (tunnel, signal loss) cannot erase the rest of a track.
  /// If it still breaks the speed limit it starts a new segment, so the jump
  /// is never counted as distance or speed.
  final int maxConsecutiveDrops;

  /// Fastest speed (m/s) considered plausible for [type]: the limits the
  /// server cleans an uploaded file with.
  static double maxSpeedMetersPerSecond(ActivityType? type) {
    return switch (type) {
      ActivityType.run ||
      ActivityType.trailRun ||
      ActivityType.trackRun ||
      ActivityType.walk ||
      ActivityType.hike ||
      ActivityType.snowShoeing => 12,
      ActivityType.ride ||
      ActivityType.gravelRide ||
      ActivityType.mtbRide ||
      ActivityType.commutingRide ||
      ActivityType.ebikeRide ||
      ActivityType.ebikeMountainRide => 35,
      ActivityType.openWaterSwimming => 6,
      ActivityType.rowing ||
      ActivityType.kayaking ||
      ActivityType.standUpPaddling => 10,
      ActivityType.sailing ||
      ActivityType.surf ||
      ActivityType.windsurf ||
      ActivityType.alpineSki ||
      ActivityType.nordicSki ||
      ActivityType.snowboard ||
      ActivityType.iceSkate ||
      ActivityType.inlineSkating ||
      ActivityType.other ||
      null => 50,
    };
  }

  /// A filter for a track of [type] that has received nothing yet.
  TrackOutlierFilterStream start(ActivityType? type) =>
      TrackOutlierFilterStream._(this, maxSpeedMetersPerSecond(type));

  bool _exceeds(ActivityTrackPoint from, ActivityTrackPoint to, double cap) {
    final seconds =
        to.timestamp.difference(from.timestamp).inMicroseconds /
        Duration.microsecondsPerSecond;
    if (seconds <= 0) {
      return false;
    }
    final meters = geoDistanceMeters(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );
    final effectiveSeconds = seconds < minimumIntervalSeconds
        ? minimumIntervalSeconds
        : seconds;
    return meters / effectiveSeconds > cap;
  }
}

/// [ActivityTrackOutlierFilter] applied to one track as it arrives.
///
/// Each input segment is filtered on its own and becomes one or more output
/// segments: one is split where the track relocated, and an empty input
/// segment still opens an (empty) output segment so segment counts match.
///
/// A bad first fix of a segment has no predecessor to be compared with, so it
/// is judged against the two fixes after it: it is dropped if it is the only
/// one that breaks the speed limit. Until those fixes arrive the head of the
/// segment is held back; [finish] (or the next [startSegment]) settles it.
class TrackOutlierFilterStream {
  TrackOutlierFilterStream._(this._config, this._cap);

  final ActivityTrackOutlierFilter _config;
  final double _cap;

  bool _inSegment = false;

  /// The unsettled head of the current segment.
  List<ActivityTrackPoint> _head = [];
  bool _headSettled = false;
  ActivityTrackPoint? _lastKept;
  int _drops = 0;

  /// An independent filter in the same state, so a caller can [finish] it
  /// for a provisional result while this one keeps receiving points.
  TrackOutlierFilterStream copy() => TrackOutlierFilterStream._(_config, _cap)
    .._inSegment = _inSegment
    .._head = List.of(_head)
    .._headSettled = _headSettled
    .._lastKept = _lastKept
    .._drops = _drops;

  /// Ends the current segment and opens the next one in [sink].
  void startSegment(TrackPointSink sink) {
    _settleHead(sink);
    sink.startSegment();
    _inSegment = true;
    _head = [];
    _headSettled = false;
    _lastKept = null;
    _drops = 0;
  }

  /// Adds the next fix of the current segment, opening one when none is.
  void addPoint(ActivityTrackPoint point, TrackPointSink sink) {
    if (!_inSegment) {
      startSegment(sink);
    }
    if (_headSettled) {
      _accept(point, sink);
      return;
    }
    _head.add(point);
    _resolveHead(sink);
  }

  /// Ends the track: passes the fixes still held back to [sink].
  void finish(TrackPointSink sink) => _settleHead(sink);

  void _resolveHead(TrackPointSink sink) {
    while (true) {
      if (_head.length >= 2 && !_exceeds(_head[0], _head[1])) {
        break;
      }
      if (_head.length < 3) {
        return;
      }
      if (_exceeds(_head[1], _head[2])) {
        break;
      }
      _head.removeAt(0);
    }
    _settleHead(sink);
  }

  void _settleHead(TrackPointSink sink) {
    if (_headSettled || _head.isEmpty) {
      return;
    }
    _headSettled = true;
    final head = _head;
    _head = [];
    _lastKept = head.first;
    sink.addPoint(head.first);
    for (final point in head.skip(1)) {
      _accept(point, sink);
    }
  }

  void _accept(ActivityTrackPoint candidate, TrackPointSink sink) {
    final exceeds = _exceeds(_lastKept!, candidate);
    if (_drops < _config.maxConsecutiveDrops && exceeds) {
      _drops += 1;
      return;
    }
    if (exceeds) {
      sink.startSegment();
    }
    sink.addPoint(candidate);
    _lastKept = candidate;
    _drops = 0;
  }

  bool _exceeds(ActivityTrackPoint from, ActivityTrackPoint to) =>
      _config._exceeds(from, to, _cap);
}
