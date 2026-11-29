// The batch stats and outlier filter the app used before it accumulated
// them point by point, kept as an oracle: the incremental versions in lib/
// must give exactly these results for any track.
import 'dart:math' as math;

import 'package:endurain/features/activity/models/activity_recording_stats.dart';
import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/services/geo_distance.dart';
import 'package:latlong2/latlong.dart';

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
class ReferenceOutlierFilter {
  const ReferenceOutlierFilter({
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

  /// Fastest speed (m/s) considered plausible for [type], with headroom above
  /// elite performance (running ~12.5 m/s, cycling downhill ~28 m/s).
  static double maxSpeedMetersPerSecond(ActivityType? type) {
    return switch (type) {
      ActivityType.run => 12.5,
      ActivityType.walk => 5,
      ActivityType.hike => 6,
      ActivityType.ride => 28,
      ActivityType.other || null => 90,
    };
  }

  /// Returns [segments] without implausible fixes. Segments are filtered
  /// independently, and one is split where the track relocated. A segment that
  /// ends up empty is kept so segment counts match.
  List<List<ActivityTrackPoint>> filter(
    List<List<ActivityTrackPoint>> segments,
    ActivityType? type,
  ) {
    final cap = maxSpeedMetersPerSecond(type);
    return [
      for (final segment in segments)
        for (final points in _filterPoints(segment, cap)) points,
    ];
  }

  List<List<ActivityTrackPoint>> _filterPoints(
    List<ActivityTrackPoint> points,
    double cap,
  ) {
    if (points.length < 2) {
      return [points];
    }
    var start = 0;
    // A bad first fix has no predecessor to be compared with, so judge it
    // against the two fixes after it: it is bad if it is the only one that
    // breaks the speed limit.
    while (points.length - start >= 3 &&
        _exceeds(points[start], points[start + 1], cap) &&
        !_exceeds(points[start + 1], points[start + 2], cap)) {
      start += 1;
    }

    final filtered = <List<ActivityTrackPoint>>[];
    var kept = <ActivityTrackPoint>[points[start]];
    var drops = 0;
    for (var index = start + 1; index < points.length; index += 1) {
      final candidate = points[index];
      final exceeds = _exceeds(kept.last, candidate, cap);
      if (drops < maxConsecutiveDrops && exceeds) {
        drops += 1;
        continue;
      }
      if (exceeds) {
        filtered.add(kept);
        kept = [candidate];
      } else {
        kept.add(candidate);
      }
      drops = 0;
    }
    filtered.add(kept);
    return filtered;
  }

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

/// Derives activity metrics from recorded track points.
///
/// The aggregation mirrors the Endurain backend's GPX importer so the numbers
/// shown on the device match the ones the server derives from the same upload:
/// speeds come from geodesic position deltas (the GPX carries no speed field),
/// elevation is smoothed before deltas are summed, and zero heart-rate and
/// power samples are treated as sensor dropouts rather than readings.
class ReferenceStatsCalculator {
  ReferenceStatsCalculator({
    Distance? distance,
    ReferenceOutlierFilter outlierFilter = const ReferenceOutlierFilter(),
  }) : _distance = distance ?? geodesicDistance,
       _outlierFilter = outlierFilter;

  final Distance _distance;
  final ReferenceOutlierFilter _outlierFilter;

  /// Number of consecutive speed samples whose median is compared when finding
  /// the max speed. A single GPS glitch (or two) can no longer set the record.
  /// Keep in sync with the backend's max speed calculation.
  static const int _maxSpeedMedianWindow = 5;

  /// Windows and threshold used by the backend's elevation smoothing pipeline.
  /// Keep in sync with `compute_elevation_gain_and_loss` on the server; both
  /// are verified against the shared fixture in `activity_stats_calculator_test`.
  static const int _elevationMedianWindow = 9;
  static const int _elevationAverageWindow = 21;
  static const double _elevationThresholdMeters = 0.1;
  static const double _minimumElevationMeters = -9999.99;
  static const double _maximumElevationMeters = 9999.99;

  /// Calculates stats from [rawSegments], computing distance only within each
  /// segment so that gaps between pause-and-resume boundaries are not counted.
  ///
  /// Fixes that imply a speed [activityType] cannot reach are discarded first,
  /// the same way they are before the GPX is uploaded.
  ///
  /// Passing an empty list returns zero stats.
  ActivityRecordingStats calculate(
    List<List<ActivityTrackPoint>> rawSegments, {
    ActivityType? activityType,
  }) {
    final segments = _outlierFilter.filter(rawSegments, activityType);
    if (segments.isEmpty) {
      return const ActivityRecordingStats(
        distanceMeters: 0,
        durationSeconds: 0,
      );
    }

    var distanceMeters = 0.0;
    var durationSeconds = 0.0;
    double? elevationGainMeters;
    double? currentSpeedMetersPerSecond;
    int? currentHeartRateBpm;
    int? currentPowerWatts;
    int? currentCadenceRpm;
    var hasCadenceReading = false;
    final speeds = <double>[];
    // Measured interval speeds only; the per-segment zero placeholders in
    // [speeds] would otherwise pull down the median window used for max speed.
    final maxSpeedSamples = <double>[];
    final heartRates = <int>[];
    final powers = <int>[];
    final cadences = <int>[];
    final elevations = <double>[];

    for (final segment in segments) {
      final points = segment;

      for (final point in points) {
        // A zero reading means the sensor dropped out, not a real measurement.
        final bpm = point.heartRateBpm;
        if (bpm != null && bpm != 0) {
          currentHeartRateBpm = bpm;
          heartRates.add(bpm);
        }
        final watts = point.powerWatts;
        if (watts != null && watts != 0) {
          currentPowerWatts = watts;
          powers.add(watts);
        }
        final rpm = point.cadenceRpm;
        if (rpm != null) {
          currentCadenceRpm = rpm;
          hasCadenceReading = hasCadenceReading || rpm != 0;
        }
        // The GPX importer emits a cadence value for every point, using zero
        // when the extension is absent.
        cadences.add(rpm ?? 0);
        final elevation = point.elevationMeters;
        if (elevation != null &&
            elevation.isFinite &&
            elevation >= _minimumElevationMeters &&
            elevation <= _maximumElevationMeters) {
          elevations.add(elevation);
        }
      }

      if (points.isNotEmpty) {
        // The GPX importer emits one velocity sample for every timed point;
        // the first point in each segment has no predecessor and is zero.
        speeds.add(0);
      }
      for (var index = 1; index < points.length; index += 1) {
        final previous = points[index - 1];
        final current = points[index];
        final pairDistanceMeters = geoDistanceMeters(
          previous.latitude,
          previous.longitude,
          current.latitude,
          current.longitude,
          distance: _distance,
        );
        distanceMeters += pairDistanceMeters;

        final pairSeconds =
            current.timestamp.difference(previous.timestamp).inMicroseconds /
            Duration.microsecondsPerSecond;
        if (pairSeconds > 0) {
          durationSeconds += pairSeconds;
          // Same floor the outlier filter applies, so two fixes a fraction of a
          // second apart cannot report a speed the filter judged plausible.
          final pairSpeed =
              pairDistanceMeters /
              math.max(pairSeconds, _outlierFilter.minimumIntervalSeconds);
          speeds.add(pairSpeed);
          maxSpeedSamples.add(pairSpeed);
          currentSpeedMetersPerSecond = pairSpeed;
        } else {
          speeds.add(0);
        }
      }
    }

    if (elevations.isNotEmpty) {
      elevationGainMeters = _elevationGainMeters(elevations);
    }

    // The live readout prefers the GPS-reported speed of the last point because
    // it reacts faster; summary metrics stay position-derived so that they
    // agree with what the server computes from the uploaded GPX.
    final lastSegment = segments.last;
    if (lastSegment.isNotEmpty) {
      currentSpeedMetersPerSecond =
          lastSegment.last.speedMetersPerSecond ?? currentSpeedMetersPerSecond;
    }

    return ActivityRecordingStats(
      distanceMeters: distanceMeters,
      durationSeconds: durationSeconds.round(),
      averageSpeedMetersPerSecond: speeds.isEmpty ? null : _mean(speeds),
      currentSpeedMetersPerSecond: currentSpeedMetersPerSecond,
      maxSpeedMetersPerSecond: speeds.isEmpty
          ? null
          : (maxSpeedSamples.isEmpty ? 0 : _maxSpeed(maxSpeedSamples)),
      elevationGainMeters: elevationGainMeters,
      currentHeartRateBpm: currentHeartRateBpm,
      averageHeartRateBpm: _backendRoundedMean(heartRates),
      currentPowerWatts: currentPowerWatts,
      averagePowerWatts: _backendRoundedMean(powers),
      currentCadenceRpm: currentCadenceRpm,
      averageCadenceRpm: hasCadenceReading
          ? _backendRoundedMean(cadences)
          : null,
    );
  }

  /// Highest speed that holds across a median-window window.
  ///
  /// Series shorter than the window use the plain maximum.
  static double _maxSpeed(List<double> speeds) {
    if (speeds.length < _maxSpeedMedianWindow) {
      return speeds.reduce(math.max);
    }
    var best = 0.0;
    for (
      var start = 0;
      start + _maxSpeedMedianWindow <= speeds.length;
      start += 1
    ) {
      best = math.max(
        best,
        _median(speeds.sublist(start, start + _maxSpeedMedianWindow)),
      );
    }
    return best;
  }

  /// Total ascent over an elevation series.
  ///
  /// Both barometric and GPS altitude jitter by a metre or more between
  /// samples, so summing raw positive deltas inflates the total on flat ground.
  /// A median filter removes spikes, a moving average removes the residual
  /// noise, and only deltas above [_elevationThresholdMeters] are counted.
  static double _elevationGainMeters(List<double> elevations) {
    if (elevations.length < 2) {
      return 0;
    }
    final smoothed = _movingAverage(
      _medianFilter(elevations, _elevationMedianWindow),
      _elevationAverageWindow,
    );
    var gain = 0.0;
    for (var index = 1; index < smoothed.length; index += 1) {
      final delta = smoothed[index] - smoothed[index - 1];
      if (delta > _elevationThresholdMeters) {
        gain += delta;
      }
    }
    return gain;
  }

  static List<double> _medianFilter(List<double> values, int window) {
    if (window < 2) {
      return values;
    }
    return [
      for (var index = 0; index < values.length; index += 1)
        _median(_window(values, index, window)),
    ];
  }

  static List<double> _movingAverage(List<double> values, int window) {
    if (window < 2) {
      return values;
    }
    return [
      for (var index = 0; index < values.length; index += 1)
        _mean(_window(values, index, window)),
    ];
  }

  /// The [window]-wide slice centred on [index], clamped at the series bounds.
  static List<double> _window(List<double> values, int index, int window) {
    final half = window ~/ 2;
    return values.sublist(
      math.max(0, index - half),
      math.min(values.length, index + half + 1),
    );
  }

  static double _median(List<double> values) {
    final sorted = [...values]..sort();
    final middle = sorted.length ~/ 2;
    if (sorted.length.isOdd) {
      return sorted[middle];
    }
    return (sorted[middle - 1] + sorted[middle]) / 2;
  }

  static double _mean(Iterable<double> values) {
    return values.reduce((total, value) => total + value) / values.length;
  }

  static int? _backendRoundedMean(List<int> values) {
    if (values.isEmpty) {
      return null;
    }
    final mean = _mean(values.map((value) => value.toDouble()));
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
