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

  /// Fastest speed (m/s) considered plausible for [type].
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
      _ => 50,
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

/// Derives the live metrics from recorded track points: speeds come from
/// geodesic position deltas, and zero heart-rate and power samples are treated
/// as sensor dropouts rather than readings.
class ReferenceStatsCalculator {
  ReferenceStatsCalculator({
    Distance? distance,
    ReferenceOutlierFilter outlierFilter = const ReferenceOutlierFilter(),
  }) : _distance = distance ?? geodesicDistance,
       _outlierFilter = outlierFilter;

  final Distance _distance;
  final ReferenceOutlierFilter _outlierFilter;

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
    double? currentSpeedMetersPerSecond;
    int? currentHeartRateBpm;
    int? currentPowerWatts;
    int? currentCadenceRpm;
    final speeds = <double>[];

    for (final segment in segments) {
      final points = segment;

      for (final point in points) {
        // A zero reading means the sensor dropped out, not a real measurement.
        final bpm = point.heartRateBpm;
        if (bpm != null && bpm != 0) {
          currentHeartRateBpm = bpm;
        }
        final watts = point.powerWatts;
        if (watts != null && watts != 0) {
          currentPowerWatts = watts;
        }
        currentCadenceRpm = point.cadenceRpm ?? currentCadenceRpm;
      }

      if (points.isNotEmpty) {
        // The first point in each segment has no predecessor: its speed is
        // zero.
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
          currentSpeedMetersPerSecond = pairSpeed;
        } else {
          speeds.add(0);
        }
      }
    }

    // The live readout prefers the GPS-reported speed of the last point because
    // it reacts faster.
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
      currentHeartRateBpm: currentHeartRateBpm,
      currentPowerWatts: currentPowerWatts,
      currentCadenceRpm: currentCadenceRpm,
    );
  }

  static double _mean(Iterable<double> values) {
    return values.reduce((total, value) => total + value) / values.length;
  }
}
