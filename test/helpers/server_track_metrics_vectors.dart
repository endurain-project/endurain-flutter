import 'dart:convert';
import 'dart:io';

import 'package:endurain/features/activity/models/activity_track_metrics.dart';
import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:flutter_test/flutter_test.dart';

/// A track of test/fixtures/server_track_metrics_vectors.json and the metrics
/// the server computes for it.
class ServerTrackMetricsVector {
  ServerTrackMetricsVector._(Map<String, dynamic> json, DateTime startedAt)
    : name = json['name'] as String,
      activityType = ActivityType.fromApiValue(json['activityType'] as String),
      segments = [
        for (final segment in json['segments'] as List<dynamic>)
          [
            for (final point
                in (segment as List<dynamic>).cast<List<dynamic>>())
              ActivityTrackPoint(
                timestamp: startedAt.add(
                  Duration(milliseconds: point[0] as int),
                ),
                latitude: (point[1] as num).toDouble(),
                longitude: (point[2] as num).toDouble(),
                elevationMeters: (point[3] as num?)?.toDouble(),
                heartRateBpm: point.elementAtOrNull(4) as int?,
                powerWatts: point.elementAtOrNull(5) as int?,
                cadenceRpm: point.elementAtOrNull(6) as int?,
              ),
          ],
      ],
      _expected = json['expect'] as Map<String, dynamic>;

  static List<ServerTrackMetricsVector> load() {
    final json = jsonDecode(
      File('test/fixtures/server_track_metrics_vectors.json')
          .readAsStringSync(),
    ) as Map<String, dynamic>;
    final startedAt = DateTime.parse(json['startedAt'] as String);
    return [
      for (final vector in json['cases'] as List<dynamic>)
        ServerTrackMetricsVector._(vector as Map<String, dynamic>, startedAt),
    ];
  }

  final String name;
  final ActivityType activityType;
  final List<List<ActivityTrackPoint>> segments;
  final Map<String, dynamic> _expected;

  /// Expects [metrics] to be the server's: the whole numbers exactly, the
  /// others within what the two distance formulas can differ by.
  void expectMatches(ActivityTrackMetrics metrics) {
    Matcher near(String key, double tolerance) {
      final value = _expected[key] as num?;
      return value == null ? isNull : closeTo(value, tolerance);
    }

    expect(metrics.distanceMeters, _expected['distanceMeters']);
    expect(metrics.elevationGainMeters, _expected['elevationGainMeters']);
    expect(metrics.averageHeartRateBpm, _expected['averageHeartRateBpm']);
    expect(metrics.averagePowerWatts, _expected['averagePowerWatts']);
    expect(metrics.averageCadenceRpm, _expected['averageCadenceRpm']);
    expect(metrics.elapsedSeconds, near('elapsedSeconds', 1e-5));
    expect(metrics.movingDurationSeconds, near('movingDurationSeconds', 1e-5));
    expect(
      metrics.averageSpeedMetersPerSecond,
      near('averageSpeedMetersPerSecond', 1e-4),
    );
    expect(
      metrics.maxSpeedMetersPerSecond,
      near('maxSpeedMetersPerSecond', 1e-4),
    );
  }

  /// Expects the metrics stored in [record] to be the server's.
  void expectRecordMatches(LocalActivityRecord record) => expectMatches(
    ActivityTrackMetrics(
      distanceMeters: record.distanceMeters,
      elapsedSeconds: record.elapsedDurationSeconds.toDouble(),
      movingDurationSeconds: record.movingDurationSeconds!,
      averageSpeedMetersPerSecond: record.averageSpeedMetersPerSecond,
      maxSpeedMetersPerSecond: record.maxSpeedMetersPerSecond,
      elevationGainMeters: record.elevationGainMeters,
      averageHeartRateBpm: record.averageHeartRateBpm,
      averagePowerWatts: record.averagePowerWatts,
      averageCadenceRpm: record.averageCadenceRpm,
    ),
  );
}
