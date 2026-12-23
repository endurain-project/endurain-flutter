import 'dart:math' as math;

import 'package:endurain/features/activity/models/activity_recording_stats.dart';
import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/services/activity_track_outlier_filter.dart';
import 'package:endurain/features/activity/services/geo_distance.dart';

/// Derives the live metrics of a recording from filtered track points as they
/// arrive.
///
/// The stored activity takes its metrics from
/// `ActivityTrackMetricsCalculator`, which matches the server but needs the
/// whole track.
///
/// Speeds come from geodesic position deltas.
///
/// Feed it the output of a [TrackOutlierFilterStream]. Each point costs a
/// constant amount of work and memory, so a long recording does not slow
/// down.
class ActivityStatsAccumulator implements TrackPointSink {
  ActivityStatsAccumulator({double minimumIntervalSeconds = 1})
    : _minimumIntervalSeconds = minimumIntervalSeconds;

  /// Moving time the current speed is taken over: long enough to even out the
  /// position noise of single fixes, short enough to follow a change of pace.
  static const double _currentSpeedWindowSeconds = 10;

  final double _minimumIntervalSeconds;

  int _segmentCount = 0;
  ActivityTrackPoint? _previousInSegment;

  double _distanceMeters = 0;
  double _durationSeconds = 0;
  double _speedSum = 0;
  int _speedCount = 0;
  double? _currentSpeedMetersPerSecond;

  /// The distance and moving time at the current segment's newest points,
  /// oldest first: those within the current speed's window and the one before
  /// it.
  List<({double meters, double seconds})> _recentProgress = [];

  /// An independent accumulator holding the same points.
  ActivityStatsAccumulator copy() =>
      ActivityStatsAccumulator(minimumIntervalSeconds: _minimumIntervalSeconds)
        .._segmentCount = _segmentCount
        .._previousInSegment = _previousInSegment
        .._distanceMeters = _distanceMeters
        .._durationSeconds = _durationSeconds
        .._speedSum = _speedSum
        .._speedCount = _speedCount
        .._currentSpeedMetersPerSecond = _currentSpeedMetersPerSecond
        .._recentProgress = List.of(_recentProgress);

  @override
  void startSegment() {
    _segmentCount += 1;
    _previousInSegment = null;
  }

  @override
  void addPoint(ActivityTrackPoint point) {
    final previous = _previousInSegment;
    if (previous == null) {
      // The first point in each segment has no predecessor: its speed is zero,
      // and there is no current speed until the next one.
      _speedCount += 1;
      _currentSpeedMetersPerSecond = null;
      _recentProgress = [(meters: _distanceMeters, seconds: _durationSeconds)];
    } else {
      _addPair(previous, point);
    }
    _previousInSegment = point;
  }

  void _addPair(ActivityTrackPoint previous, ActivityTrackPoint current) {
    final pairDistanceMeters = geoDistanceMeters(
      previous.latitude,
      previous.longitude,
      current.latitude,
      current.longitude,
    );
    _distanceMeters += pairDistanceMeters;

    final pairSeconds =
        current.timestamp.difference(previous.timestamp).inMicroseconds /
        Duration.microsecondsPerSecond;
    _speedCount += 1;
    if (pairSeconds <= 0) {
      return;
    }
    _durationSeconds += pairSeconds;
    // Same floor the outlier filter applies, so two fixes a fraction of a
    // second apart cannot report a speed the filter judged plausible.
    final pairSpeed =
        pairDistanceMeters / math.max(pairSeconds, _minimumIntervalSeconds);
    _speedSum += pairSpeed;
    _recentProgress.add((meters: _distanceMeters, seconds: _durationSeconds));
    _currentSpeedMetersPerSecond = _recentSpeed();
  }

  /// The distance covered over the last [_currentSpeedWindowSeconds] of the
  /// segment, or over all of it while it is shorter, per second.
  ///
  /// Taken from the positions like the distance shown beside it: the speed a
  /// fix reports is a single noisy reading that can be far off the pace run.
  double _recentSpeed() {
    final end = _recentProgress.last;
    final startSeconds = end.seconds - _currentSpeedWindowSeconds;
    while (_recentProgress[1].seconds <= startSeconds) {
      _recentProgress.removeAt(0);
    }
    var start = _recentProgress.first;
    if (start.seconds < startSeconds) {
      // The window opens between two points: count only the part of that step
      // inside it, so a long gap does not weigh on the speed after it.
      final next = _recentProgress[1];
      final share =
          (startSeconds - start.seconds) / (next.seconds - start.seconds);
      start = (
        meters: start.meters + (next.meters - start.meters) * share,
        seconds: startSeconds,
      );
    }
    return (end.meters - start.meters) /
        math.max(end.seconds - start.seconds, _minimumIntervalSeconds);
  }

  /// The distance between the points added so far, in metres.
  double get distanceMeters => _distanceMeters;

  /// The stats of every point added so far.
  ActivityRecordingStats get stats {
    if (_segmentCount == 0) {
      return const ActivityRecordingStats(
        distanceMeters: 0,
        durationSeconds: 0,
      );
    }
    return ActivityRecordingStats(
      distanceMeters: _distanceMeters,
      durationSeconds: _durationSeconds.round(),
      averageSpeedMetersPerSecond: _speedCount > 0
          ? _speedSum / _speedCount
          : null,
      currentSpeedMetersPerSecond: _currentSpeedMetersPerSecond,
    );
  }
}
