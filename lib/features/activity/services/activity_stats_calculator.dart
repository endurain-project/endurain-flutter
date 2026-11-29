import 'dart:math' as math;

import 'package:endurain/features/activity/models/activity_recording_stats.dart';
import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/services/activity_track_outlier_filter.dart';
import 'package:endurain/features/activity/services/geo_distance.dart';

/// Derives activity metrics from filtered track points as they arrive.
///
/// The aggregation mirrors the Endurain backend's GPX importer so the numbers
/// shown on the device match the ones the server derives from the same upload:
/// speeds come from geodesic position deltas (the GPX carries no speed field),
/// elevation is smoothed before deltas are summed, and zero heart-rate and
/// power samples are treated as sensor dropouts rather than readings.
///
/// Feed it the output of a [TrackOutlierFilterStream]. Each point costs a
/// constant amount of work and memory, so a long recording does not slow
/// down: sums are kept in the order the backend adds them, and only the last
/// few elevations and speeds are kept for the smoothing windows.
class ActivityStatsAccumulator implements TrackPointSink {
  ActivityStatsAccumulator({double minimumIntervalSeconds = 1})
    : _minimumIntervalSeconds = minimumIntervalSeconds;

  /// Number of consecutive speed samples whose median is compared when finding
  /// the max speed. A single GPS glitch (or two) can no longer set the record.
  /// Keep in sync with the backend's max speed calculation.
  static const int _maxSpeedMedianWindow = 5;

  /// Range of valid elevations; others are treated as missing.
  static const double _minimumElevationMeters = -9999.99;
  static const double _maximumElevationMeters = 9999.99;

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

  int _maxSpeedSampleCount = 0;
  double _maxSpeedSampleMax = 0;
  double _bestMedianSpeed = 0;
  List<double> _recentSpeedSamples = [];

  int? _currentHeartRateBpm;
  double _heartRateSum = 0;
  int _heartRateCount = 0;
  int? _currentPowerWatts;
  double _powerSum = 0;
  int _powerCount = 0;
  int? _currentCadenceRpm;
  double _cadenceSum = 0;
  int _cadenceCount = 0;
  bool _hasCadenceReading = false;

  ElevationGainAccumulator _elevation = ElevationGainAccumulator();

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
        .._maxSpeedSampleCount = _maxSpeedSampleCount
        .._maxSpeedSampleMax = _maxSpeedSampleMax
        .._bestMedianSpeed = _bestMedianSpeed
        .._recentSpeedSamples = List.of(_recentSpeedSamples)
        .._currentHeartRateBpm = _currentHeartRateBpm
        .._heartRateSum = _heartRateSum
        .._heartRateCount = _heartRateCount
        .._currentPowerWatts = _currentPowerWatts
        .._powerSum = _powerSum
        .._powerCount = _powerCount
        .._currentCadenceRpm = _currentCadenceRpm
        .._cadenceSum = _cadenceSum
        .._cadenceCount = _cadenceCount
        .._hasCadenceReading = _hasCadenceReading
        .._elevation = _elevation.copy();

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
      _heartRateSum += bpm;
      _heartRateCount += 1;
    }
    final watts = point.powerWatts;
    if (watts != null && watts != 0) {
      _currentPowerWatts = watts;
      _powerSum += watts;
      _powerCount += 1;
    }
    final rpm = point.cadenceRpm;
    if (rpm != null) {
      _currentCadenceRpm = rpm;
      _hasCadenceReading = _hasCadenceReading || rpm != 0;
    }
    // The GPX importer emits a cadence value for every point, using zero
    // when the extension is absent.
    _cadenceSum += rpm ?? 0;
    _cadenceCount += 1;
    final elevation = point.elevationMeters;
    if (elevation != null &&
        elevation.isFinite &&
        elevation >= _minimumElevationMeters &&
        elevation <= _maximumElevationMeters) {
      _elevation.add(elevation);
    }

    final previous = _previousInSegment;
    if (previous == null) {
      // The GPX importer emits one velocity sample for every timed point;
      // the first point in each segment has no predecessor and is zero.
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
    _addMaxSpeedSample(pairSpeed);
    _currentSpeedMetersPerSecond = pairSpeed;
  }

  /// Tracks the highest speed that holds across a median window; series
  /// shorter than the window use the plain maximum.
  void _addMaxSpeedSample(double speed) {
    _maxSpeedSampleMax = _maxSpeedSampleCount == 0
        ? speed
        : math.max(_maxSpeedSampleMax, speed);
    _maxSpeedSampleCount += 1;
    _recentSpeedSamples.add(speed);
    if (_recentSpeedSamples.length > _maxSpeedMedianWindow) {
      _recentSpeedSamples.removeAt(0);
    }
    if (_recentSpeedSamples.length == _maxSpeedMedianWindow) {
      _bestMedianSpeed = math.max(
        _bestMedianSpeed,
        medianOf(_recentSpeedSamples),
      );
    }
  }

  /// The stats of every point added so far.
  ActivityRecordingStats get stats {
    if (_segmentCount == 0) {
      return const ActivityRecordingStats(
        distanceMeters: 0,
        durationSeconds: 0,
      );
    }
    final hasSpeeds = _speedCount > 0;
    // The live readout prefers the GPS-reported speed of the last point because
    // it reacts faster; summary metrics stay position-derived so that they
    // agree with what the server computes from the uploaded GPX.
    final lastPoint = _lastPoint;
    final currentSpeed = _lastSegmentHasPoints && lastPoint != null
        ? lastPoint.speedMetersPerSecond ?? _currentSpeedMetersPerSecond
        : _currentSpeedMetersPerSecond;
    return ActivityRecordingStats(
      distanceMeters: _distanceMeters,
      durationSeconds: _durationSeconds.round(),
      averageSpeedMetersPerSecond: hasSpeeds ? _speedSum / _speedCount : null,
      currentSpeedMetersPerSecond: currentSpeed,
      maxSpeedMetersPerSecond: !hasSpeeds
          ? null
          : _maxSpeedSampleCount == 0
          ? 0
          : _maxSpeedSampleCount < _maxSpeedMedianWindow
          ? _maxSpeedSampleMax
          : _bestMedianSpeed,
      elevationGainMeters: _elevation.isEmpty ? null : _elevation.gainMeters,
      currentHeartRateBpm: _currentHeartRateBpm,
      averageHeartRateBpm: _backendRoundedMean(_heartRateSum, _heartRateCount),
      currentPowerWatts: _currentPowerWatts,
      averagePowerWatts: _backendRoundedMean(_powerSum, _powerCount),
      currentCadenceRpm: _currentCadenceRpm,
      averageCadenceRpm: _hasCadenceReading
          ? _backendRoundedMean(_cadenceSum, _cadenceCount)
          : null,
    );
  }

  static int? _backendRoundedMean(double sum, int count) {
    if (count == 0) {
      return null;
    }
    final mean = sum / count;
    final lower = mean.floor();
    final fraction = mean - lower;
    if (fraction < 0.5) {
      return lower;
    }
    if (fraction > 0.5) {
      return lower + 1;
    }
    return lower.isEven ? lower : lower + 1;
  }
}

/// Total ascent over an elevation series, fed one sample at a time.
///
/// Both barometric and GPS altitude jitter by a metre or more between
/// samples, so summing raw positive deltas inflates the total on flat ground.
/// A centred median filter removes spikes, a centred moving average removes
/// the residual noise, and only deltas above [_thresholdMeters] are counted.
/// Keep the windows in sync with `compute_elevation_gain_and_loss` on the
/// server; both are verified against the shared fixture in the stats tests.
///
/// A smoothed value is final once its whole window has arrived; only the
/// last few are recomputed for [gainMeters], so the work per sample does not
/// grow with the series.
class ElevationGainAccumulator {
  static const int _medianWindow = 9;
  static const int _averageWindow = 21;
  static const double _thresholdMeters = 0.1;

  static const int _medianHalf = _medianWindow ~/ 2;
  static const int _averageHalf = _averageWindow ~/ 2;

  /// Samples received.
  int _count = 0;

  /// The last [_medianWindow] samples, the most a new median needs.
  List<double> _recentSamples = [];

  /// The last [_averageWindow] final medians; the first one has index
  /// [_finalMedianCount] - length.
  List<double> _recentMedians = [];
  int _finalMedianCount = 0;

  int _finalSmoothedCount = 0;
  double? _lastFinalSmoothed;
  double _finalGain = 0;

  bool get isEmpty => _count == 0;

  ElevationGainAccumulator copy() => ElevationGainAccumulator()
    .._count = _count
    .._recentSamples = List.of(_recentSamples)
    .._recentMedians = List.of(_recentMedians)
    .._finalMedianCount = _finalMedianCount
    .._finalSmoothedCount = _finalSmoothedCount
    .._lastFinalSmoothed = _lastFinalSmoothed
    .._finalGain = _finalGain;

  void add(double elevation) {
    _count += 1;
    _recentSamples.add(elevation);
    if (_recentSamples.length > _medianWindow) {
      _recentSamples.removeAt(0);
    }
    // The median at index i needs samples up to i + half.
    if (_count - 1 - _medianHalf < _finalMedianCount) {
      return;
    }
    _recentMedians.add(_medianAt(_finalMedianCount, _count));
    _finalMedianCount += 1;
    if (_recentMedians.length > _averageWindow) {
      _recentMedians.removeAt(0);
    }
    // The smoothed value at index i needs medians up to i + half.
    if (_finalMedianCount - 1 - _averageHalf < _finalSmoothedCount) {
      return;
    }
    final smoothed = _meanOf(
      _finalSmoothedCount,
      _finalMedianCount,
      (index) => _recentMedians[index - _firstStoredMedianIndex],
    );
    _finalGain = _gainAfter(_finalGain, _lastFinalSmoothed, smoothed);
    _lastFinalSmoothed = smoothed;
    _finalSmoothedCount += 1;
  }

  /// The ascent over every sample so far, with the windows at the end of the
  /// series clamped as they are for a complete series.
  double get gainMeters {
    if (_count < 2) {
      return 0;
    }
    final firstMedian = _firstStoredMedianIndex;
    final medians = [
      ..._recentMedians,
      for (var i = _finalMedianCount; i < _count; i += 1) _medianAt(i, _count),
    ];
    var gain = _finalGain;
    var previous = _lastFinalSmoothed;
    for (var i = _finalSmoothedCount; i < _count; i += 1) {
      final smoothed = _meanOf(
        i,
        _count,
        (index) => medians[index - firstMedian],
      );
      gain = _gainAfter(gain, previous, smoothed);
      previous = smoothed;
    }
    return gain;
  }

  int get _firstStoredMedianIndex => _finalMedianCount - _recentMedians.length;

  /// The median of the window centred on sample [index] of a series of
  /// [length] samples.
  double _medianAt(int index, int length) {
    final firstStored = _count - _recentSamples.length;
    final start = math.max(0, index - _medianHalf);
    final end = math.min(length, index + _medianHalf + 1);
    return medianOf(
      _recentSamples.sublist(start - firstStored, end - firstStored),
    );
  }

  /// The mean of the medians in the window centred on [index] of a series of
  /// [length] medians, summed in index order.
  static double _meanOf(
    int index,
    int length,
    double Function(int index) medianAt,
  ) {
    final start = math.max(0, index - _averageHalf);
    final end = math.min(length, index + _averageHalf + 1);
    var total = medianAt(start);
    for (var i = start + 1; i < end; i += 1) {
      total += medianAt(i);
    }
    return total / (end - start);
  }

  static double _gainAfter(double gain, double? previous, double current) {
    if (previous == null) {
      return gain;
    }
    final delta = current - previous;
    return delta > _thresholdMeters ? gain + delta : gain;
  }
}

/// The median of [values], which must not be empty.
double medianOf(List<double> values) {
  final sorted = [...values]..sort();
  final middle = sorted.length ~/ 2;
  if (sorted.length.isOdd) {
    return sorted[middle];
  }
  return (sorted[middle - 1] + sorted[middle]) / 2;
}
