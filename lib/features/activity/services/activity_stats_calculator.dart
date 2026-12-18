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
/// Speeds come from geodesic position deltas, and zero heart-rate and power
/// samples are treated as sensor dropouts rather than readings.
///
/// Feed it the output of a [TrackOutlierFilterStream]. Each point costs a
/// constant amount of work and memory, so a long recording does not slow
/// down.
class ActivityStatsAccumulator implements TrackPointSink {
  ActivityStatsAccumulator({double minimumIntervalSeconds = 1})
    : _minimumIntervalSeconds = minimumIntervalSeconds;

  final double _minimumIntervalSeconds;

  int _segmentCount = 0;
  ActivityTrackPoint? _previousInSegment;
  ActivityTrackPoint? _lastPoint;
  bool _lastSegmentHasPoints = false;

  double _distanceMeters = 0;
  double _durationSeconds = 0;
  double _speedSum = 0;
  int _speedCount = 0;
  double? _currentSpeedMetersPerSecond;

  int? _currentHeartRateBpm;
  int? _currentPowerWatts;
  int? _currentCadenceRpm;

  /// An independent accumulator holding the same points.
  ActivityStatsAccumulator copy() =>
      ActivityStatsAccumulator(minimumIntervalSeconds: _minimumIntervalSeconds)
        .._segmentCount = _segmentCount
        .._previousInSegment = _previousInSegment
        .._lastPoint = _lastPoint
        .._lastSegmentHasPoints = _lastSegmentHasPoints
        .._distanceMeters = _distanceMeters
        .._durationSeconds = _durationSeconds
        .._speedSum = _speedSum
        .._speedCount = _speedCount
        .._currentSpeedMetersPerSecond = _currentSpeedMetersPerSecond
        .._currentHeartRateBpm = _currentHeartRateBpm
        .._currentPowerWatts = _currentPowerWatts
        .._currentCadenceRpm = _currentCadenceRpm;

  @override
  void startSegment() {
    _segmentCount += 1;
    _previousInSegment = null;
    _lastSegmentHasPoints = false;
  }

  @override
  void addPoint(ActivityTrackPoint point) {
    // A zero reading means the sensor dropped out, not a real measurement.
    final bpm = point.heartRateBpm;
    if (bpm != null && bpm != 0) {
      _currentHeartRateBpm = bpm;
    }
    final watts = point.powerWatts;
    if (watts != null && watts != 0) {
      _currentPowerWatts = watts;
    }
    _currentCadenceRpm = point.cadenceRpm ?? _currentCadenceRpm;

    final previous = _previousInSegment;
    if (previous == null) {
      // The first point in each segment has no predecessor: its speed is zero.
      _speedCount += 1;
    } else {
      _addPair(previous, point);
    }
    _previousInSegment = point;
    _lastPoint = point;
    _lastSegmentHasPoints = true;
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
    _currentSpeedMetersPerSecond = pairSpeed;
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
    // The live readout prefers the GPS-reported speed of the last point because
    // it reacts faster.
    final lastPoint = _lastPoint;
    final currentSpeed = _lastSegmentHasPoints && lastPoint != null
        ? lastPoint.speedMetersPerSecond ?? _currentSpeedMetersPerSecond
        : _currentSpeedMetersPerSecond;
    return ActivityRecordingStats(
      distanceMeters: _distanceMeters,
      durationSeconds: _durationSeconds.round(),
      averageSpeedMetersPerSecond: _speedCount > 0
          ? _speedSum / _speedCount
          : null,
      currentSpeedMetersPerSecond: currentSpeed,
      currentHeartRateBpm: _currentHeartRateBpm,
      currentPowerWatts: _currentPowerWatts,
      currentCadenceRpm: _currentCadenceRpm,
    );
  }
}
