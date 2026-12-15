import 'dart:io';

import 'package:endurain/core/diagnostics/diagnostics_events.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/uploaded_activity_metrics_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/recording_diagnostics.dart';
import '../../../helpers/sqlite_local_activity_repository.dart';

void main() {
  late Directory directory;
  late LocalActivityRepository repository;
  late RecordingDiagnostics diagnostics;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('uploaded_metrics_');
    repository = LocalActivityRepository(
      supportDirectoryProvider: () async => directory,
      store: createTestActivityStore(directory),
    );
    diagnostics = RecordingDiagnostics();
  });

  tearDown(() => directory.delete(recursive: true));

  Future<LocalActivityRecord> store(LocalActivityRecord record) async {
    await repository.upsert(record);
    return record;
  }

  Future<LocalActivityRecord> refresh(
    LocalActivityRecord record,
    Future<Map<String, dynamic>> Function() fetch,
  ) async =>
      (await UploadedActivityMetricsService(
            fetchActivity: (
              activityId, {
              expectedOrigin,
              expectedProfileId,
            }) async => fetch(),
            diagnostics: diagnostics,
          ).refresh(
            record: record,
            serverActivityId: 'server-1',
            repository: repository,
            now: () => DateTime.utc(2026, 6, 3),
          ))
          .record;

  test('stores the values of the server activity', () async {
    final record = await store(_record(ActivityType.ride));

    final refreshed = await refresh(record, () async => _activity());

    for (final result in [refreshed, (await repository.get(record.id))!]) {
      expect(result.distanceMeters, 8421);
      expect(result.elapsedDurationSeconds, 1300);
      expect(result.movingDurationSeconds, 1200.5);
      expect(result.averageSpeedMetersPerSecond, 7.014);
      expect(result.maxSpeedMetersPerSecond, 12.5);
      expect(result.elevationGainMeters, 104);
      expect(result.averageHeartRateBpm, 141);
      expect(result.averagePowerWatts, 230);
      expect(result.averageCadenceRpm, 84);
      expect(result.uploadStatus, LocalActivityUploadStatus.uploaded);
      expect(result.updatedAt, DateTime.utc(2026, 6, 3));
    }
    expect(diagnostics.events, isEmpty);
  });

  test('reads the activity as the profile that uploaded it', () async {
    final record = await store(_record(ActivityType.ride));
    final reads = <List<String?>>[];

    await UploadedActivityMetricsService(
      fetchActivity: (activityId, {expectedOrigin, expectedProfileId}) async {
        reads.add([activityId, expectedOrigin, expectedProfileId]);
        return _activity();
      },
    ).refresh(
      record: record,
      serverActivityId: 'server-1',
      repository: repository,
      now: DateTime.now,
    );

    expect(reads, [
      ['server-1', 'https://example.test', 'profile-1'],
    ]);
  });

  test('hands over the activity it read, with or without metrics', () async {
    final record = await store(_record(ActivityType.ride));
    Future<UploadedActivityRefresh> read(Map<String, dynamic> activity) =>
        UploadedActivityMetricsService(
          fetchActivity: (id, {expectedOrigin, expectedProfileId}) async =>
              activity,
        ).refresh(
          record: record,
          serverActivityId: 'server-1',
          repository: repository,
          now: DateTime.now,
        );

    final complete = _activity();
    final incomplete = {'id': 'server-1', 'activity_type': 'workout'};

    expect((await read(complete)).activity, same(complete));
    final unreadable = await read(incomplete);
    expect(unreadable.record, same(record));
    expect(unreadable.activity, same(incomplete));
  });

  test('clears a value the server activity does not have', () async {
    final record = await store(_record(ActivityType.ride));

    final refreshed = await refresh(
      record,
      () async => _activity()
        ..['elevation_gain'] = null
        ..['average_power'] = null,
    );

    expect(refreshed.elevationGainMeters, isNull);
    expect(refreshed.averagePowerWatts, isNull);
  });

  test('stores the steps per minute the server has for a run', () async {
    final record = await store(_record(ActivityType.run));

    final refreshed = await refresh(
      record,
      () async => _activity()..['average_cad'] = 176,
    );

    expect(refreshed.averageCadenceRpm, 176);
  });

  for (final timerTime in [null, 0]) {
    test('a timer time of $timerTime shows the elapsed time', () async {
      final record = await store(_record(ActivityType.ride));

      final refreshed = await refresh(
        record,
        () async => _activity()..['total_timer_time'] = timerTime,
      );

      expect(refreshed.movingDurationSeconds, 1300.25);
    });
  }

  test('keeps the record when the activity cannot be read', () async {
    final record = await store(_record(ActivityType.ride));

    final refreshed = await refresh(
      record,
      () async => throw const AppException(AppErrorCode.networkUnavailable),
    );

    expect(refreshed, same(record));
    expect((await repository.get(record.id))!.distanceMeters, 8000);
    expect(
      diagnostics.events.single,
      DiagnosticsEvents.activityServerMetricsFailed,
    );
  });

  for (final field in ['distance', 'total_elapsed_time']) {
    test('keeps the record when the activity has no $field', () async {
      final record = await store(_record(ActivityType.ride));

      final refreshed = await refresh(
        record,
        () async => _activity()..remove(field),
      );

      expect(refreshed, same(record));
      expect((await repository.get(record.id))!.distanceMeters, 8000);
      expect(
        diagnostics.events.single,
        DiagnosticsEvents.activityServerMetricsFailed,
      );
    });
  }

  test('does not bring back a record deleted meanwhile', () async {
    final record = await store(_record(ActivityType.ride));

    await refresh(record, () async {
      await repository.delete(record.id);
      return _activity();
    });

    expect(await repository.get(record.id), isNull);
  });
}

Map<String, dynamic> _activity() => {
  'id': 'server-1',
  'distance': 8421,
  'total_elapsed_time': 1300.25,
  'total_timer_time': 1200.5,
  'average_speed': 7.014,
  'max_speed': 12.5,
  'elevation_gain': 104,
  'average_hr': 141,
  'average_power': 230,
  'average_cad': 84,
};

LocalActivityRecord _record(ActivityType activityType) => LocalActivityRecord(
  id: 'activity_1',
  activityType: activityType,
  startedAt: DateTime.utc(2026, 6, 2, 10),
  endedAt: DateTime.utc(2026, 6, 2, 10, 20),
  elapsedDurationSeconds: 1200,
  movingDurationSeconds: 1100,
  distanceMeters: 8000,
  averageSpeedMetersPerSecond: 7.2,
  maxSpeedMetersPerSecond: 12,
  elevationGainMeters: 100,
  averageHeartRateBpm: 140,
  averagePowerWatts: 225,
  averageCadenceRpm: 172,
  pointCount: 1200,
  activityFileName: 'activity_1.gpx',
  uploadStatus: LocalActivityUploadStatus.uploaded,
  createdAt: DateTime.utc(2026, 6, 2, 10, 20),
  updatedAt: DateTime.utc(2026, 6, 2, 10, 21),
  connectionOrigin: 'https://example.test',
  connectionProfileId: 'profile-1',
);
