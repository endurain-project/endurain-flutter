import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_track_metrics.dart';
import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/stored_activity_file.dart';
import 'package:endurain/features/activity/services/local_activity_summary_builder.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/recorded_track_builders.dart';

void main() {
  group('LocalActivitySummaryBuilder', () {
    const builder = LocalActivitySummaryBuilder();

    test('builds coordinate-free summary values for populated recordings', () {
      final state = ActivityRecordingState(
        status: ActivityRecordingStatus.completed,
        activityType: ActivityType.run,
        startedAt: DateTime.utc(2026, 6, 2, 10),
        endedAt: DateTime.utc(2026, 6, 2, 10, 2),
        elapsedDurationSeconds: 120,
        track: trackOfPoints([
          _point(latitude: 0, longitude: 0, seconds: 0),
          _point(latitude: 0, longitude: 0.001, seconds: 60),
          _point(latitude: 0, longitude: 0.002, seconds: 120),
        ], activityType: ActivityType.run),
      );

      final record = builder.build(
        state: state,
        id: 'activity_1',
        file: const StoredActivityFile(
          fileName: 'activity_1.gpx',
          metrics: ActivityTrackMetrics(
            distanceMeters: 223,
            elapsedSeconds: 150.9,
            movingDurationSeconds: 110.5,
            averageSpeedMetersPerSecond: 2.01,
            maxSpeedMetersPerSecond: 3.5,
            elevationGainMeters: 12,
            averageHeartRateBpm: 151,
            averagePowerWatts: 240,
            averageCadenceRpm: 172,
          ),
        ),
        createdAt: DateTime.utc(2026, 6, 2, 10, 3),
      );

      expect(record.id, 'activity_1');
      expect(record.activityType, ActivityType.run);
      expect(record.elapsedDurationSeconds, 150);
      expect(record.activityFileName, 'activity_1.gpx');
      expect(record.movingDurationSeconds, 110.5);
      expect(record.distanceMeters, 223);
      expect(record.averageSpeedMetersPerSecond, 2.01);
      expect(record.maxSpeedMetersPerSecond, 3.5);
      expect(record.elevationGainMeters, 12);
      expect(record.averageHeartRateBpm, 151);
      expect(record.averagePowerWatts, 240);
      expect(record.averageCadenceRpm, 172);
      expect(record.pointCount, 3);
      expect(record.uploadStatus, LocalActivityUploadStatus.pending);
      expect(record.toJson().containsKey('points'), isFalse);
    });

    test(
      'falls back to point timestamps when recording timestamps are absent',
      () {
        final state = ActivityRecordingState(
          status: ActivityRecordingStatus.completed,
          activityType: ActivityType.walk,
          track: trackOfPoints([
            _point(latitude: 0, longitude: 0, seconds: 10),
            _point(latitude: 0, longitude: 0, seconds: 70),
          ], activityType: ActivityType.walk),
        );

        final record = builder.build(
          state: state,
          id: 'activity_2',
          file: _gpx('activity_2.gpx'),
          createdAt: DateTime.utc(2026, 6, 2, 10),
        );

        expect(record.startedAt, DateTime.utc(2026, 1, 1, 0, 0, 10));
        expect(record.endedAt, DateTime.utc(2026, 1, 1, 0, 1, 10));
      },
    );

    test('rejects non-completed recording states', () {
      final state = ActivityRecordingState(
        status: ActivityRecordingStatus.recording,
        activityType: ActivityType.run,
      );

      expect(
        () => builder.build(
          state: state,
          id: 'activity_4',
          file: _gpx('activity_4.gpx'),
          createdAt: DateTime.utc(2026, 6, 2, 10),
        ),
        throwsA(
          isA<AppException>().having(
            (exception) => exception.code,
            'code',
            AppErrorCode.activityLocalRecordInvalid,
          ),
        ),
      );
    });
  });
}

StoredActivityFile _gpx(String fileName) => StoredActivityFile(
  fileName: fileName,
  metrics: const ActivityTrackMetrics(
    distanceMeters: 0,
    elapsedSeconds: 0,
    movingDurationSeconds: 0,
    averageSpeedMetersPerSecond: null,
    maxSpeedMetersPerSecond: null,
    elevationGainMeters: null,
    averageHeartRateBpm: null,
    averagePowerWatts: null,
    averageCadenceRpm: null,
  ),
);

ActivityTrackPoint _point({
  required double latitude,
  required double longitude,
  int seconds = 0,
}) {
  return ActivityTrackPoint(
    latitude: latitude,
    longitude: longitude,
    timestamp: DateTime.utc(2026).add(Duration(seconds: seconds)),
  );
}
