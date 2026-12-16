import 'dart:io';

import 'package:endurain/core/models/activity_file_format.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/core/utils/retry_backoff.dart';
import 'package:endurain/core/utils/tcx_document_builder.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/health/repositories/health_save_settings_repository.dart';
import 'package:endurain/features/health/repositories/sqflite_health_save_store.dart';
import 'package:endurain/features/health/services/health_save_queue.dart';
import 'package:endurain/features/health/services/health_workout_save_adapter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/fake_health_workout_save_adapter.dart';
import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/sqlite_local_activity_repository.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  final start = DateTime.utc(2026, 6, 3, 9);
  var now = DateTime.utc(2026, 6, 3, 10);
  late Directory directory;
  late LocalActivityRepository activities;
  late SqfliteHealthSaveStore store;
  late HealthSaveSettingsRepository settings;
  late FakeHealthWorkoutSaveAdapter adapter;
  late int settledCount;
  late int requests;
  late bool grantOnRequest;
  late bool writable;

  setUp(() async {
    now = DateTime.utc(2026, 6, 3, 10);
    directory = await Directory.systemTemp.createTemp('health_save_queue');
    activities = createTestLocalActivityRepository(directory);
    store = SqfliteHealthSaveStore(
      databaseFactory: databaseFactoryFfiNoIsolate,
      databasePath: inMemoryDatabasePath,
    );
    settings = HealthSaveSettingsRepository(
      preferences: FakePreferencesStore(),
    );
    adapter = FakeHealthWorkoutSaveAdapter();
    settledCount = 0;
    requests = 0;
    grantOnRequest = false;
    writable = false;
  });

  tearDown(() async {
    await store.close();
    if (directory.existsSync()) await directory.delete(recursive: true);
  });

  HealthSaveQueue queue({int maxAttempts = 3}) => HealthSaveQueue(
    store: store,
    settings: settings,
    adapter: adapter,
    // Like HealthAccessService.requestAccess, which remembers the request.
    requestAccess: () async {
      requests++;
      await settings.setAccessRequested();
      writable = grantOnRequest;
    },
    canSave: () async => writable,
    localActivities: activities,
    backoff: RetryBackoff(random: () => 0),
    maxAttempts: maxAttempts,
    onSavesSettled: () async => settledCount++,
    now: () => now,
  );

  Future<LocalActivityRecord> storeRecording(String id) async {
    final fileName = await activities.writeActivityFile(
      id: id,
      format: ActivityFileFormat.gpx,
      contents: buildGpxDocument(
        name: id,
        type: 'run',
        segments: [
          [
            GpxTrackPoint(
              latitude: 41,
              longitude: -8,
              time: start,
              heartRate: 130,
            ),
            GpxTrackPoint(
              latitude: 41.001,
              longitude: -8,
              time: start.add(const Duration(minutes: 1)),
              heartRate: 132,
            ),
          ],
        ],
      ),
    );
    final record = LocalActivityRecord(
      id: id,
      activityType: ActivityType.run,
      startedAt: start,
      endedAt: start.add(const Duration(minutes: 1)),
      elapsedDurationSeconds: 60,
      distanceMeters: 111,
      pointCount: 2,
      activityFileName: fileName,
      uploadStatus: LocalActivityUploadStatus.pending,
      createdAt: start,
      updatedAt: start,
    );
    await activities.upsert(record);
    return record;
  }

  Future<LocalActivityRecord> storeTcxRecording(String id) async {
    final fileName = await activities.writeActivityFile(
      id: id,
      format: ActivityFileFormat.tcx,
      contents: buildTcxDocument(
        sport: TcxSport.other,
        startedAt: start,
        totalTimeSeconds: 60,
        distanceMeters: 0,
        tracks: [
          [
            TcxTrackPoint(time: start, heartRate: 130),
            TcxTrackPoint(
              time: start.add(const Duration(minutes: 1)),
              heartRate: 132,
            ),
          ],
          [
            TcxTrackPoint(
              time: start.add(const Duration(minutes: 3)),
              heartRate: 140,
            ),
          ],
        ],
      ),
    );
    final record = LocalActivityRecord(
      id: id,
      activityType: ActivityType.run,
      startedAt: start,
      endedAt: start.add(const Duration(minutes: 3)),
      elapsedDurationSeconds: 120,
      distanceMeters: 0,
      pointCount: 3,
      activityFileName: fileName,
      uploadStatus: LocalActivityUploadStatus.pending,
      createdAt: start,
      updatedAt: start,
    );
    await activities.upsert(record);
    return record;
  }

  Future<List<String>> pendingIds() async => [
    for (final save in await store.list()) save.activityId,
  ];

  group('enqueue', () {
    test('adds a recording while saving is on', () async {
      await queue().enqueue(await storeRecording('a'));

      expect(await pendingIds(), ['a']);
      expect(await queue().isPending('a'), isTrue);
    });

    test('adds nothing while saving is off', () async {
      await settings.setEnabled(false);

      await queue().enqueue(await storeRecording('a'));

      expect(await pendingIds(), isEmpty);
    });

    test('adds nothing where there is no Health store', () async {
      final unsupported = HealthSaveQueue(
        store: store,
        settings: settings,
        adapter: const UnsupportedHealthWorkoutSaveAdapter(),
        requestAccess: () async {},
        canSave: () async => false,
        localActivities: activities,
      );

      await unsupported.enqueue(await storeRecording('a'));

      expect(await pendingIds(), isEmpty);
    });
  });

  group('drain', () {
    test('saves pending recordings with their heart rate', () async {
      writable = true;
      await queue().enqueue(await storeRecording('a'));

      await queue().drain();

      final saved = adapter.saved.single;
      expect(saved.id, 'a');
      expect(saved.activityType, 'run');
      expect(saved.route, hasLength(2));
      expect([for (final s in saved.heartRate) s.bpm], [130, 132]);
      expect(await pendingIds(), isEmpty);
      expect(settledCount, 1);
    });

    test('saves a TCX recording with its heart rate and pauses', () async {
      writable = true;
      await queue().enqueue(await storeTcxRecording('a'));

      await queue().drain();

      final saved = adapter.saved.single;
      expect(saved.route, isEmpty);
      expect(saved.distanceMeters, isNull);
      expect([for (final s in saved.heartRate) s.bpm], [130, 132, 140]);
      expect(
        [for (final pause in saved.pauses) (pause.start, pause.end)],
        [
          (
            start.add(const Duration(minutes: 1)),
            start.add(const Duration(minutes: 3)),
          ),
        ],
      );
      expect(await pendingIds(), isEmpty);
    });

    test('leaves out heart rate Health has already', () async {
      writable = true;
      adapter.healthHasHeartRate = true;
      await queue().enqueue(await storeRecording('a'));

      await queue().drain();

      expect(adapter.saved.single.heartRate, isEmpty);
      expect(adapter.heartRateRange, (
        start,
        start.add(const Duration(minutes: 1)),
      ));
    });

    test('leaves out heart rate when Health cannot be read', () async {
      writable = true;
      adapter.heartRateReadFails = true;
      await queue().enqueue(await storeRecording('a'));

      await queue().drain();

      expect(adapter.saved.single.heartRate, isEmpty);
    });

    test('never asks for access and keeps saves never asked for', () async {
      await queue().enqueue(await storeRecording('a'));

      await queue().drain();

      expect(requests, 0);
      expect(adapter.saved, isEmpty);
      expect(await pendingIds(), ['a']);
    });

    test('drops saves once access was asked for and refused', () async {
      await queue().enqueue(await storeRecording('a'));
      await settings.setAccessRequested();

      await queue().drain();

      expect(adapter.saved, isEmpty);
      expect(await pendingIds(), isEmpty);
      expect(settledCount, 1);
    });

    test('drops saves when saving was turned off', () async {
      writable = true;
      await queue().enqueue(await storeRecording('a'));
      await settings.setEnabled(false);

      await queue().drain();

      expect(adapter.saved, isEmpty);
      expect(await pendingIds(), isEmpty);
    });

    test('drops a save whose recording was deleted', () async {
      writable = true;
      await queue().enqueue(await storeRecording('a'));
      await activities.deleteAll();

      await queue().drain();

      expect(adapter.saved, isEmpty);
      expect(await pendingIds(), isEmpty);
    });

    test('retries a failed save later, then gives up', () async {
      writable = true;
      adapter.saveError = const AppException(AppErrorCode.healthSaveFailed);
      await queue().enqueue(await storeRecording('a'));

      await queue().drain();
      var pending = (await store.list()).single;
      expect(pending.attemptCount, 1);
      expect(pending.nextAttemptAt, now.add(const Duration(minutes: 1)));
      expect(settledCount, 0);

      await queue().drain();
      expect(adapter.attempts, 1, reason: 'waits for the backoff');

      now = now.add(const Duration(minutes: 1));
      await queue().drain();
      pending = (await store.list()).single;
      expect(pending.attemptCount, 2);

      now = now.add(const Duration(minutes: 2));
      await queue().drain();
      expect(adapter.attempts, 3);
      expect(await pendingIds(), isEmpty);
      expect(settledCount, 1);
    });

    test('drops a save Health refuses', () async {
      writable = true;
      adapter.saveError = const AppException(
        AppErrorCode.healthPermissionDenied,
      );
      await queue().enqueue(await storeRecording('a'));

      await queue().drain();

      expect(await pendingIds(), isEmpty);
    });
  });

  group('saveAfterRecording', () {
    test('asks for access once, then saves', () async {
      grantOnRequest = true;
      await queue().enqueue(await storeRecording('a'));

      await queue().saveAfterRecording();

      expect(requests, 1);
      expect(await settings.isAccessRequested(), isTrue);
      expect(adapter.saved.single.id, 'a');

      await queue().enqueue(await storeRecording('b'));
      await queue().saveAfterRecording();
      expect(requests, 1);
      expect(adapter.saved.last.id, 'b');
    });

    test('does not ask again after a refusal', () async {
      await queue().enqueue(await storeRecording('a'));

      await queue().saveAfterRecording();
      await queue().enqueue(await storeRecording('b'));
      await queue().saveAfterRecording();

      expect(requests, 1);
      expect(await pendingIds(), isEmpty);
    });

    test('does not ask while nothing is pending', () async {
      await queue().saveAfterRecording();

      expect(requests, 0);
      expect(await settings.isAccessRequested(), isFalse);
    });
  });

  test('clear drops every pending save', () async {
    await queue().enqueue(await storeRecording('a'));

    await queue().clear();

    expect(await pendingIds(), isEmpty);
  });
}
