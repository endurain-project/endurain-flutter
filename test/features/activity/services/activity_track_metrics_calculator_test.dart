import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/core/utils/tcx_document_builder.dart';
import 'package:endurain/features/activity/models/activity_track_metrics.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/services/activity_track_metrics_calculator.dart';
import 'package:endurain/features/activity/services/track_samples.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/server_track_metrics_vectors.dart';

void main() {
  final startedAt = DateTime.utc(2026, 6, 3, 9);

  ActivityTrackMetrics metricsOf(
    ActivityType type,
    List<List<GpxTrackPoint>> segments,
  ) {
    final samples = TrackSamples();
    for (final segment in segments) {
      samples.startSegment();
      segment.forEach(samples.addPoint);
    }
    return const ActivityTrackMetricsCalculator().calculate(samples, type);
  }

  group('matches the server for', () {
    for (final vector in ServerTrackMetricsVector.load()) {
      test(vector.name, () {
        vector.expectMatches(
          metricsOf(vector.activityType, [
            for (final segment in vector.segments)
              [
                for (final point in segment)
                  GpxTrackPoint(
                    latitude: point.latitude,
                    longitude: point.longitude,
                    elevationMeters: point.elevationMeters,
                    time: point.timestamp,
                    heartRate: point.heartRateBpm,
                    powerWatts: point.powerWatts,
                    cadence: point.cadenceRpm,
                  ),
              ],
          ]),
        );
      });
    }
  });

  for (final (type, expected) in [
    (ActivityType.run, 170),
    (ActivityType.walk, 170),
    (ActivityType.hike, 170),
    (ActivityType.ride, 85),
  ]) {
    test('averages the cadence of a ${type.name} as the server stores it', () {
      final metrics = metricsOf(type, [
        [
          for (var i = 0; i < 5; i++)
            GpxTrackPoint(
              latitude: 41 + i * 0.00003,
              longitude: -8,
              cadence: 85,
              time: startedAt.add(Duration(seconds: i)),
            ),
        ],
      ]);

      expect(metrics.averageCadenceRpm, expected);
    });
  }

  test('a single fix has no distance, time or speed', () {
    final metrics = metricsOf(ActivityType.run, [
      [
        GpxTrackPoint(
          latitude: 41,
          longitude: -8,
          elevationMeters: 12,
          time: startedAt,
        ),
      ],
    ]);

    expect(metrics.distanceMeters, 0);
    expect(metrics.movingDurationSeconds, 0);
    expect(metrics.averageSpeedMetersPerSecond, isNull);
    expect(metrics.maxSpeedMetersPerSecond, isNull);
    expect(metrics.elevationGainMeters, 0);
  });

  test('an empty track has no distance, time, speed or elevation', () {
    final metrics = metricsOf(ActivityType.run, [[]]);

    expect(metrics.distanceMeters, 0);
    expect(metrics.movingDurationSeconds, 0);
    expect(metrics.averageSpeedMetersPerSecond, isNull);
    expect(metrics.maxSpeedMetersPerSecond, isNull);
    expect(metrics.elevationGainMeters, isNull);
  });

  group('calculateWithoutRoute', () {
    ActivityTrackMetrics withoutRoute({
      required double movingSeconds,
      double? distanceMeters,
      List<TcxTrackPoint>? points,
    }) {
      final samples = TrackSamples()..startSegment();
      for (final point
          in points ??
              [
                TcxTrackPoint(time: startedAt, heartRate: 100),
                TcxTrackPoint(
                  time: startedAt.add(const Duration(seconds: 10)),
                  heartRate: 120,
                ),
                TcxTrackPoint(time: startedAt.add(const Duration(seconds: 20))),
              ]) {
        samples.addTimedPoint(point);
      }
      return const ActivityTrackMetricsCalculator().calculateWithoutRoute(
        samples,
        ActivityType.other,
        movingSeconds: movingSeconds,
        distanceMeters: distanceMeters,
      );
    }

    test('takes the distance and moving time of the file', () {
      final metrics = withoutRoute(movingSeconds: 16, distanceMeters: 40.5);

      expect(metrics.distanceMeters, 40);
      expect(metrics.elapsedSeconds, 20);
      expect(metrics.movingDurationSeconds, 16);
      // The server rounds the distance it shows, not the one it divides.
      expect(metrics.averageSpeedMetersPerSecond, 40.5 / 16);
      expect(metrics.maxSpeedMetersPerSecond, isNull);
      expect(metrics.elevationGainMeters, isNull);
      expect(metrics.averagePowerWatts, isNull);
      expect(metrics.averageCadenceRpm, isNull);
    });

    test('holds the time and distance as the file writes them', () {
      // The file holds one decimal, and the server reads those.
      final time = withoutRoute(movingSeconds: 1799.96, distanceMeters: 100);
      expect(time.movingDurationSeconds, 1800);
      expect(time.averageSpeedMetersPerSecond, 100 / 1800);

      final distance = withoutRoute(
        movingSeconds: 1000,
        distanceMeters: 5013.46,
      );
      expect(distance.distanceMeters, 5014);
      expect(distance.averageSpeedMetersPerSecond, 5013.5 / 1000);
    });

    test('a moving time the file holds as zero falls back to elapsed', () {
      final metrics = withoutRoute(movingSeconds: 0.04, distanceMeters: 10);

      expect(metrics.movingDurationSeconds, 20);
    });

    test('without a distance has no speed', () {
      final metrics = withoutRoute(movingSeconds: 16);

      expect(metrics.distanceMeters, 0);
      expect(metrics.movingDurationSeconds, 16);
      expect(metrics.averageSpeedMetersPerSecond, isNull);
    });

    test('a distance that rounds to nothing still has a speed', () {
      final metrics = withoutRoute(movingSeconds: 16, distanceMeters: 0.4);

      expect(metrics.distanceMeters, 0);
      expect(metrics.averageSpeedMetersPerSecond, 0.4 / 16);
    });

    test('moving time of zero falls back to the elapsed time', () {
      final metrics = withoutRoute(movingSeconds: 0, distanceMeters: 100);

      expect(metrics.movingDurationSeconds, 20);
      expect(metrics.averageSpeedMetersPerSecond, 5);
    });

    test('averages the heart rate of the timed points', () {
      final metrics = withoutRoute(movingSeconds: 20);

      // 100 for 10 s, then 120 for 10 s.
      expect(metrics.averageHeartRateBpm, 110);
    });

    test('a single point has no elapsed time', () {
      final metrics = withoutRoute(
        movingSeconds: 0,
        points: [TcxTrackPoint(time: startedAt, heartRate: 90)],
      );

      expect(metrics.elapsedSeconds, 0);
      expect(metrics.movingDurationSeconds, 0);
      expect(metrics.averageHeartRateBpm, 90);
    });

    test('a distance without any time has no speed', () {
      final metrics = withoutRoute(
        movingSeconds: 0,
        distanceMeters: 500,
        points: [TcxTrackPoint(time: startedAt)],
      );

      expect(metrics.distanceMeters, 500);
      expect(metrics.movingDurationSeconds, 0);
      expect(metrics.averageSpeedMetersPerSecond, isNull);
    });
  });
}
