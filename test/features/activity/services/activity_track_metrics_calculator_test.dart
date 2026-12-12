import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/features/activity/models/activity_track_metrics.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/services/activity_track_metrics_calculator.dart';
import 'package:endurain/features/activity/services/gpx_track_samples.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/server_track_metrics_vectors.dart';

void main() {
  final startedAt = DateTime.utc(2026, 6, 3, 9);

  ActivityTrackMetrics metricsOf(
    ActivityType type,
    List<List<GpxTrackPoint>> segments,
  ) {
    final samples = GpxTrackSamples();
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

  test('averages the cadence of a run in the unit of the sensor', () {
    final metrics = metricsOf(ActivityType.run, [
      [
        for (var i = 0; i < 5; i++)
          GpxTrackPoint(
            latitude: 41 + i * 0.00003,
            longitude: -8,
            cadence: 170,
            time: startedAt.add(Duration(seconds: i)),
          ),
      ],
    ]);

    expect(metrics.averageCadenceRpm, 170);
  });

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
}
