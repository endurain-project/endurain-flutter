import 'package:endurain/features/activity/models/activity_recording_stats.dart';
import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/recorded_track_builders.dart';

void main() {
  group('ActivityStatsAccumulator', () {
    // Convenience: wrap flat points in one segment (single-segment tests).
    List<List<ActivityTrackPoint>> oneSegment(List<ActivityTrackPoint> pts) => [
      pts,
    ];

    test('returns zero stats for an empty segment list', () {
      final stats = _statsOf([]);

      expect(stats.distanceMeters, 0);
      expect(stats.durationSeconds, 0);
      expect(stats.averageSpeedMetersPerSecond, isNull);
      expect(stats.currentSpeedMetersPerSecond, isNull);
    });

    test('returns zero stats for a single-point segment', () {
      final stats = _statsOf(oneSegment([_point(latitude: 0, longitude: 0)]));

      expect(stats.distanceMeters, 0);
      expect(stats.durationSeconds, 0);
      expect(stats.averageSpeedMetersPerSecond, 0);
      expect(stats.currentSpeedMetersPerSecond, isNull);
    });

    test('handles duplicate points within a segment', () {
      final stats = _statsOf(
        oneSegment([
          _point(latitude: 41, longitude: -8, seconds: 0),
          _point(latitude: 41, longitude: -8, seconds: 60),
        ]),
      );

      expect(stats.distanceMeters, 0);
      expect(stats.durationSeconds, 60);
      expect(stats.averageSpeedMetersPerSecond, 0);
      expect(stats.currentSpeedMetersPerSecond, 0);
    });

    test('calculates distance, duration and speed for multiple points', () {
      final stats = _statsOf(
        oneSegment([
          _point(latitude: 0, longitude: 0, seconds: 0),
          _point(latitude: 0, longitude: 0.001, seconds: 60),
          _point(latitude: 0, longitude: 0.002, seconds: 120, speed: 2.5),
        ]),
      );

      expect(stats.distanceMeters, closeTo(222.6, 0.1));
      expect(stats.durationSeconds, 120);
      expect(stats.averageSpeedMetersPerSecond, closeTo(1.24, 0.01));
      expect(stats.currentSpeedMetersPerSecond, 2.5);
    });

    test('ignores non-monotonic timestamp pairs for duration', () {
      final stats = _statsOf(
        oneSegment([
          _point(latitude: 0, longitude: 0, seconds: 60),
          _point(latitude: 0, longitude: 0.001, seconds: 30),
          _point(latitude: 0, longitude: 0.002, seconds: 90),
        ]),
      );

      expect(stats.distanceMeters, closeTo(222.6, 0.1));
      expect(stats.durationSeconds, 60);
      // The segment's first point and the backwards pair both contribute zero
      // velocity samples, matching the uploaded GPX calculation.
      expect(stats.averageSpeedMetersPerSecond, closeTo(0.62, 0.01));
    });

    // -------------------------------------------------------------------------
    // Multi-segment regression: distance between segments must NOT be counted.
    // -------------------------------------------------------------------------

    test('does not count the gap between two segments as distance', () {
      // Segment 1: walk ~111m east over 60s.
      // Segment 2: resume 5° away (teleportation during pause), walk ~111m east.
      final seg1 = [
        _point(latitude: 0, longitude: 0, seconds: 0),
        _point(latitude: 0, longitude: 0.001, seconds: 60),
      ];
      final seg2 = [
        // 5° longitude jump that should NOT be counted.
        _point(latitude: 0, longitude: 5, seconds: 120),
        _point(latitude: 0, longitude: 5.001, seconds: 180),
      ];

      final stats = _statsOf([seg1, seg2]);

      // Only ~222m total (two 111m legs), NOT ~555km (including the 5° gap).
      expect(stats.distanceMeters, closeTo(222, 1));
      expect(stats.durationSeconds, 120);
      expect(stats.averageSpeedMetersPerSecond, closeTo(0.93, 0.01));
    });

    test('accumulates distance from multiple segments correctly', () {
      final seg1 = [
        _point(latitude: 0, longitude: 0, seconds: 0),
        _point(latitude: 0, longitude: 0.001, seconds: 30),
      ];
      final seg2 = [
        _point(latitude: 0, longitude: 10, seconds: 60),
        _point(latitude: 0, longitude: 10.001, seconds: 90),
      ];

      final single = _statsOf([
        [
          _point(latitude: 0, longitude: 0, seconds: 0),
          _point(latitude: 0, longitude: 0.001, seconds: 30),
        ],
      ]);

      final stats = _statsOf([seg1, seg2]);

      // Distance should be double that of a single-segment walk of the same length.
      expect(stats.distanceMeters, closeTo(single.distanceMeters * 2, 1));
    });

    // -------------------------------------------------------------------------
    // Heart rate and other sensors.
    // -------------------------------------------------------------------------

    test('reports null heart rate when no point carries a reading', () {
      final stats = _statsOf(
        oneSegment([
          _point(latitude: 0, longitude: 0, seconds: 0),
          _point(latitude: 0, longitude: 0.001, seconds: 60),
        ]),
      );

      expect(stats.currentHeartRateBpm, isNull);
    });

    test('tracks the latest heart rate across segments', () {
      final seg1 = [
        _point(latitude: 0, longitude: 0, seconds: 0, heartRate: 100),
        _point(latitude: 0, longitude: 0.001, seconds: 60, heartRate: 120),
      ];
      final seg2 = [
        _point(latitude: 0, longitude: 5, seconds: 120, heartRate: 140),
        _point(latitude: 0, longitude: 5.001, seconds: 180, heartRate: 160),
      ];

      final stats = _statsOf([seg1, seg2]);

      expect(stats.currentHeartRateBpm, 160);
    });

    test('treats zero heart rate and power as sensor dropouts', () {
      final stats = _statsOf(
        oneSegment([
          _point(
            latitude: 0,
            longitude: 0,
            seconds: 0,
            heartRate: 140,
            power: 200,
            cadence: 90,
          ),
          _point(
            latitude: 0,
            longitude: 0.001,
            seconds: 60,
            heartRate: 0,
            power: 0,
            cadence: 0,
          ),
        ]),
      );

      // Cadence keeps its zeros: coasting is a genuine measurement.
      expect(stats.currentHeartRateBpm, 140);
      expect(stats.currentPowerWatts, 200);
      expect(stats.currentCadenceRpm, 0);
    });

    test('reports null power and cadence when no point carries them', () {
      final stats = _statsOf(
        oneSegment([
          _point(latitude: 0, longitude: 0, seconds: 0),
          _point(latitude: 0, longitude: 0.001, seconds: 60),
        ]),
      );

      expect(stats.currentPowerWatts, isNull);

      expect(stats.currentCadenceRpm, isNull);
    });

    test('tracks the latest power and cadence', () {
      final stats = _statsOf(
        oneSegment([
          _point(
            latitude: 0,
            longitude: 0,
            seconds: 0,
            power: 200,
            cadence: 80,
          ),
          _point(latitude: 0, longitude: 0.001, seconds: 60),
          _point(
            latitude: 0,
            longitude: 0.002,
            seconds: 120,
            power: 300,
            cadence: 90,
          ),
        ]),
      );

      expect(stats.currentPowerWatts, 300);
      expect(stats.currentCadenceRpm, 90);
    });
  });
}

ActivityTrackPoint _point({
  required double latitude,
  required double longitude,
  int seconds = 0,
  double? speed,
  int? heartRate,
  int? power,
  int? cadence,
}) {
  return ActivityTrackPoint(
    latitude: latitude,
    longitude: longitude,
    timestamp: DateTime.utc(2026).add(Duration(seconds: seconds)),
    speedMetersPerSecond: speed,
    heartRateBpm: heartRate,
    powerWatts: power,
    cadenceRpm: cadence,
  );
}

/// The stats of a track holding [segments], as the app computes them.
ActivityRecordingStats _statsOf(
  List<List<ActivityTrackPoint>> segments, {
  ActivityType? activityType,
}) => trackOf(segments, activityType: activityType).stats;
