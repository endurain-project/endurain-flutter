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

    test(
      'has no current speed again from the first point of a new segment',
      () {
        final stats = _statsOf([
          [
            _point(latitude: 0, longitude: 0, seconds: 0),
            _point(latitude: 0, longitude: 0.001, seconds: 60),
          ],
          [_point(latitude: 0, longitude: 0.001, seconds: 120)],
        ]);

        expect(stats.currentSpeedMetersPerSecond, isNull);
      },
    );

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
          _point(latitude: 0, longitude: 0.002, seconds: 120),
        ]),
      );

      expect(stats.distanceMeters, closeTo(222.6, 0.1));
      expect(stats.durationSeconds, 120);
      expect(stats.averageSpeedMetersPerSecond, closeTo(1.24, 0.01));
      expect(stats.currentSpeedMetersPerSecond, closeTo(1.86, 0.01));
    });

    // -------------------------------------------------------------------------
    // Current speed: the distance covered over the last ten seconds.
    // -------------------------------------------------------------------------

    test('takes the current speed from the distance covered, not from the '
        'speed a fix reports', () {
      // 6:00 min/km, while every fix reports 8:04 min/km.
      const pace = 1000 / 360;
      final stats = _statsOf(
        oneSegment([
          for (var i = 0; i <= 73; i++)
            _pointAt(i * pace, i, speed: 1000 / 484),
        ]),
      );

      expect(stats.currentSpeedMetersPerSecond, closeTo(pace, 0.001));
    });

    test('evens out the position noise of single fixes', () {
      // 3 m/s, with every other fix 1 m ahead: steps of 4 m and 2 m.
      final stats = _statsOf(
        oneSegment([
          for (var i = 0; i <= 31; i++)
            _pointAt(i * 3.0 + (i.isOdd ? 1 : 0), i),
        ]),
      );

      expect(stats.currentSpeedMetersPerSecond, closeTo(3, 0.001));
    });

    test('follows a change of speed within ten seconds', () {
      // 2 m/s for 30 seconds, then 4 m/s.
      List<ActivityTrackPoint> until(int end) => [
        for (var i = 0; i <= end; i++)
          _pointAt(i <= 30 ? i * 2.0 : 60 + (i - 30) * 4.0, i),
      ];

      expect(
        _statsOf(oneSegment(until(35))).currentSpeedMetersPerSecond,
        closeTo(3, 0.001),
      );
      expect(
        _statsOf(oneSegment(until(40))).currentSpeedMetersPerSecond,
        closeTo(4, 0.001),
      );
    });

    test('counts only the last ten seconds of a gap between fixes', () {
      // Standing still for 25 seconds stores no fix; then 3 m/s again.
      final stats = _statsOf(
        oneSegment([
          for (var i = 0; i <= 20; i++) _pointAt(i * 3.0, i),
          for (var i = 0; i <= 10; i++) _pointAt(60 + i * 3.0, 45 + i),
        ]),
      );

      expect(stats.currentSpeedMetersPerSecond, closeTo(3, 0.001));
    });

    test('starts the current speed afresh after a pause', () {
      final stats = _statsOf([
        [for (var i = 0; i <= 20; i++) _pointAt(i * 2.0, i)],
        [for (var i = 0; i <= 3; i++) _pointAt(40 + i * 4.0, 60 + i)],
      ]);

      expect(stats.currentSpeedMetersPerSecond, closeTo(4, 0.001));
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
  });
}

ActivityTrackPoint _point({
  required double latitude,
  required double longitude,
  int seconds = 0,
  double? speed,
}) {
  return ActivityTrackPoint(
    latitude: latitude,
    longitude: longitude,
    timestamp: DateTime.utc(2026).add(Duration(seconds: seconds)),
    speedMetersPerSecond: speed,
  );
}

/// A point [metersEast] of the origin along the equator.
ActivityTrackPoint _pointAt(double metersEast, int seconds, {double? speed}) =>
    _point(
      latitude: 0,
      longitude: metersEast / 111319.49,
      seconds: seconds,
      speed: speed,
    );

/// The stats of a track holding [segments], as the app computes them.
ActivityRecordingStats _statsOf(
  List<List<ActivityTrackPoint>> segments, {
  ActivityType? activityType,
}) => trackOf(segments, activityType: activityType).stats;
