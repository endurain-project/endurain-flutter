import 'dart:async';
import 'dart:io';

import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/repositories/sqflite_activity_store.dart';
import 'package:endurain/features/activity/services/activity_upload_queue.dart';
import 'package:endurain/features/activity/services/activity_upload_service.dart';
import 'package:endurain/features/health/models/health_import_range.dart';
import 'package:endurain/features/health/models/health_route_point.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/models/health_workout.dart';
import 'package:endurain/features/health/models/health_workout_changes.dart';
import 'package:endurain/features/health/repositories/health_import_repository.dart';
import 'package:endurain/features/health/repositories/health_metric_settings_repository.dart';
import 'package:endurain/features/health/repositories/health_sync_settings_repository.dart';
import 'package:endurain/features/health/services/health_auto_sync_service.dart';
import 'package:endurain/features/health/services/health_background_sync_adapter.dart';
import 'package:endurain/features/health/services/health_metric_import_service.dart';
import 'package:endurain/features/health/services/health_sync_service.dart';
import 'package:endurain/features/health/services/health_workout_file_builder.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/local_activity_listing.dart';
import '../../../helpers/recording_diagnostics.dart';
import '../fakes/fake_health_access_adapter.dart';
import '../fakes/fake_health_import_store.dart';
import '../fakes/fake_health_platform_adapter.dart';

class _FakeUploadQueue extends ActivityUploadQueue {
  _FakeUploadQueue(LocalActivityRepository repository)
    : super(repository: repository, uploadService: ActivityUploadService());

  /// What [drain] waits for; an upload still in flight when set.
  Future<void>? uploading;

  /// Completes when an upload is first asked for.
  final Completer<void> drainRequested = Completer<void>();

  @override
  Future<void> drain() {
    if (!drainRequested.isCompleted) drainRequested.complete();
    return uploading ?? Future.value();
  }
}

/// Records what the service asks of the native background trigger.
class _FakeBackgroundSync implements HealthBackgroundSyncAdapter {
  final List<bool> scheduled = [];

  /// Whether each of [scheduled] was also for daily health data.
  final List<bool> scheduledDailyData = [];
  Error? setScheduledError;

  /// The times of the background rechecks asked for, in order.
  final List<DateTime> rechecks = [];
  Error? scheduleRecheckError;

  @override
  Future<void> setScheduled({
    required bool workouts,
    required bool dailyData,
  }) async {
    if (setScheduledError case final error?) throw error;
    scheduled.add(workouts);
    scheduledDailyData.add(dailyData);
  }

  @override
  Future<void> scheduleRecheck(DateTime at) async {
    if (scheduleRecheckError case final error?) throw error;
    rechecks.add(at);
  }

  @override
  Future<void> listen(Future<bool> Function() run) async {}

  @override
  Future<void> reportFinished({required bool succeeded}) async {}
}

/// Answers the automatic import of daily health data, tested on its own.
class _FakeDailyImport implements HealthMetricImportService {
  /// What [importRecent] tells; `null` while it is off.
  bool? result;
  Object? error;
  int importCount = 0;
  int deleteCount = 0;

  @override
  Future<bool?> importRecent() async {
    importCount++;
    if (error case final error?) {
      Error.throwWithStackTrace(error, StackTrace.current);
    }
    return result;
  }

  @override
  Future<void> deleteLocalData() async => deleteCount++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const origin = 'https://example.test';
  const profile = ConnectionProfile(
    id: 'profile-1',
    origin: origin,
    kind: ConnectionKind.selfHosted,
  );
  final now = DateTime.utc(2025, 6, 1, 11);
  final defaultStart = now.subtract(const Duration(days: 30));
  sqfliteFfiInit();
  TestWidgetsFlutterBinding.ensureInitialized();

  HealthWorkout makeWorkout(
    String id, {
    DateTime? startedAt,
    bool hasRoute = true,
    bool routeWithheld = false,
    bool routeMayArrive = false,
    Duration length = const Duration(hours: 1),
  }) {
    final start = startedAt ?? DateTime.utc(2025, 6, 1, 9);
    return HealthWorkout(
      sourceId: id,
      type: ActivityType.run,
      startedAt: start,
      endedAt: start.add(length),
      routeWithheld: routeWithheld,
      routeMayArrive: routeMayArrive,
      route: hasRoute
          ? [HealthRoutePoint(latitude: 38.0, longitude: -9.0, time: start)]
          : const [],
    );
  }

  /// What the services' clock reads; tests move it to let time pass.
  var clock = now;

  late Directory tempDir;
  late LocalActivityRepository localActivities;
  late FakeHealthImportStore importStore;
  late FakeHealthAccessAdapter access;
  late FakeHealthPlatformAdapter adapter;
  late _FakeUploadQueue uploadQueue;
  late _FakeBackgroundSync background;
  late RecordingDiagnostics diagnostics;
  late HealthSyncSettingsRepository settings;
  late HealthMetricSettingsRepository dailySettings;
  late _FakeDailyImport dailyImport;
  late HealthSyncService syncService;
  late ConnectionProfile? activeProfile;
  late HealthAutoSyncService service;

  HealthSyncService makeSyncService() {
    return HealthSyncService(
      adapter: adapter,
      access: access,
      importRepository: HealthImportRepository(store: importStore),
      localActivities: localActivities,
      uploadQueue: uploadQueue,
      fileBuilder: const HealthWorkoutFileBuilder(),
      syncSettings: settings,
      diagnostics: diagnostics,
      healthSyncEnabled: true,
      activeConnectionProfile: () async => activeProfile,
      now: () => clock,
    );
  }

  HealthAutoSyncService makeService({bool healthSyncEnabled = true}) {
    return HealthAutoSyncService(
      syncService: syncService,
      adapter: adapter,
      background: background,
      settings: settings,
      importRepository: HealthImportRepository(store: importStore),
      dailyImport: dailyImport,
      dailySettings: dailySettings,
      uploadQueue: uploadQueue,
      diagnostics: diagnostics,
      healthSyncEnabled: healthSyncEnabled,
      activeConnectionProfile: () async => activeProfile,
      now: () => clock,
    );
  }

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    clock = now;
    tempDir = await Directory.systemTemp.createTemp('health_auto_sync_test_');
    localActivities = LocalActivityRepository(
      supportDirectoryProvider: () async => tempDir,
      store: SqfliteActivityStore(
        databaseFactory: databaseFactoryFfiNoIsolate,
        databasePath: '${tempDir.path}${Platform.pathSeparator}activity.db',
      ),
    );
    importStore = FakeHealthImportStore();
    adapter = FakeHealthPlatformAdapter(sdkStatus: HealthSdkStatus.available);
    access = FakeHealthAccessAdapter();
    uploadQueue = _FakeUploadQueue(localActivities);
    background = _FakeBackgroundSync();
    diagnostics = RecordingDiagnostics();
    settings = HealthSyncSettingsRepository(
      preferences: FakePreferencesStore(),
      storage: SecureStorageService(),
    );
    dailySettings = HealthMetricSettingsRepository(
      preferences: FakePreferencesStore(),
      storage: SecureStorageService(),
    );
    dailyImport = _FakeDailyImport();
    activeProfile = profile;
    syncService = makeSyncService();
    service = makeService();
  });

  tearDown(() async {
    service.dispose();
    await tempDir.delete(recursive: true);
  });

  /// Automatic import is turned on from an import already started.
  Future<void> enable() async {
    await settings.setConnected(profile.id, true);
    await settings.setAutoSyncEnabled(profile.id, true);
  }

  group('setting', () {
    test('is off by default and when signed out', () async {
      expect(await service.isEnabled(), isFalse);
      await enable();
      expect(await service.isEnabled(), isTrue);

      activeProfile = null;
      expect(await service.isEnabled(), isFalse);
    });

    test('turning it on asks for background access and schedules', () async {
      await service.setEnabled(true);

      expect(await settings.isAutoSyncEnabled(profile.id), isTrue);
      expect(adapter.requestBackgroundReadAccessCallCount, 1);
      expect(background.scheduled, [true]);
    });

    test('a declined background permission keeps the resume import', () async {
      adapter.backgroundReadAccessOnRequest = false;

      await service.setEnabled(true);

      expect(await settings.isAutoSyncEnabled(profile.id), isTrue);
      expect(background.scheduled, [false]);
    });

    test('turning it off cancels the trigger without asking', () async {
      await service.setEnabled(false);

      expect(await settings.isAutoSyncEnabled(profile.id), isFalse);
      expect(adapter.requestBackgroundReadAccessCallCount, 0);
      expect(background.scheduled, [false]);
    });

    test('a failure to schedule is recorded and keeps the setting', () async {
      background.setScheduledError = StateError('no entitlement');

      await service.setEnabled(true);

      expect(await settings.isAutoSyncEnabled(profile.id), isTrue);
      expect(
        diagnostics.single(DiagnosticsEvents.healthBackgroundScheduleFailed),
        containsPair('workouts', true),
      );
    });

    test('needs a signed-in profile', () async {
      activeProfile = null;

      await expectLater(
        service.setEnabled(true),
        throwsA(
          isA<AppException>().having(
            (error) => error.code,
            'code',
            AppErrorCode.notAuthenticated,
          ),
        ),
      );
    });
  });

  group('syncOnResume', () {
    test('does nothing while the setting is off', () async {
      adapter.workouts = [makeWorkout('w1')];

      final result = await service.syncOnResume();

      expect(result, isNull);
      expect(access.grantsCount, 0);
      expect(adapter.readWorkoutsCallCount, 0);
      expect(background.scheduled, [false]);
    });

    test('does nothing when health authorization is unavailable', () async {
      await enable();
      access.read = reportedReads({});
      adapter.workouts = [makeWorkout('w1')];

      final result = await service.syncOnResume();

      expect(result, isNull);
      expect(adapter.readWorkoutsCallCount, 0);
      expect(background.scheduled, [false]);
    });

    test('does nothing with the feature flag off', () async {
      await enable();

      final result = await makeService(healthSyncEnabled: false).syncOnResume();

      expect(result, isNull);
      expect(adapter.readWorkoutsCallCount, 0);
    });

    test('the first pass reads the default range and keeps a token', () async {
      await enable();
      adapter.workouts = [makeWorkout('w1')];

      final result = await service.syncOnResume();

      expect(result, (imported: 1, failed: 0));
      expect(adapter.readWindows.single.start, defaultStart);
      expect(await importStore.lastSyncAt(profile.id), now);
      expect(await settings.workoutChangesToken(profile.id), 'token-1');
      expect(background.scheduled, [true]);
    });

    test('imports a workout without a route, not one whose route is '
        'withheld', () async {
      await enable();
      adapter.workouts = [
        makeWorkout('no-route', hasRoute: false),
        makeWorkout('withheld', hasRoute: false, routeWithheld: true),
      ];

      final result = await service.syncOnResume();

      expect(result, (imported: 1, failed: 0));
      expect(
        await importStore.isImported(
          profileId: profile.id,
          sourceId: 'no-route',
        ),
        isTrue,
      );
      expect(
        await importStore.isImported(
          profileId: profile.id,
          sourceId: 'withheld',
        ),
        isFalse,
      );
    });

    group('a workout whose route may still arrive', () {
      // Ended 30 minutes before [now]: inside the settle period.
      HealthWorkout outdoor({bool hasRoute = false}) => makeWorkout(
        'outdoor',
        startedAt: DateTime.utc(2025, 6, 1, 9, 30),
        hasRoute: hasRoute,
        routeMayArrive: true,
        length: const Duration(hours: 1),
      );

      Future<bool> imported() =>
          importStore.isImported(profileId: profile.id, sourceId: 'outdoor');

      test('is not imported before the settle period and is read again '
          'by the next pass', () async {
        await enable();
        await settings.setWorkoutChangesToken(profile.id, 'token-1');
        final previous = DateTime.utc(2025, 5, 30, 8);
        await importStore.setLastSyncAt(profile.id, previous);
        final changedStart = DateTime.utc(2025, 6, 1, 9, 30);
        adapter.changesByToken = {
          'token-1': HealthWorkoutChanges(
            nextToken: 'token-2',
            earliestStart: changedStart,
          ),
        };
        adapter.workouts = [outdoor()];

        final first = await service.syncOnResume();

        expect(first, (imported: 0, failed: 0));
        expect(await imported(), isFalse);
        expect(await settings.workoutChangesToken(profile.id), 'token-1');
        expect(await importStore.lastSyncAt(profile.id), previous);
        expect(
          diagnostics.details.last['held'],
          1,
          reason: 'the import breadcrumb counts held workouts',
        );

        clock = now.add(const Duration(minutes: 31));
        final second = await service.syncOnResume();

        expect(second, (imported: 1, failed: 0));
        expect(adapter.changesSinceTokens, ['token-1', 'token-1']);
        expect(adapter.readWindows.last.start, changedStart);
        expect(await imported(), isTrue);
        expect(await settings.workoutChangesToken(profile.id), 'token-2');
      });

      test('is imported as TCX once the settle period has passed', () async {
        await enable();
        adapter.workouts = [outdoor()];
        clock = now.add(const Duration(hours: 1));

        final result = await service.syncOnResume();

        expect(result, (imported: 1, failed: 0));
        expect(await imported(), isTrue);
        final pending = await localActivities.listByUploadStatus({
          LocalActivityUploadStatus.pending,
        });
        expect(pending.single.activityFileName, endsWith('.tcx'));
      });

      test('is imported as GPX when its route arrives meanwhile', () async {
        await enable();
        adapter.workouts = [outdoor(hasRoute: true)];

        final result = await service.syncOnResume();

        expect(result, (imported: 1, failed: 0));
        final pending = await localActivities.listByUploadStatus({
          LocalActivityUploadStatus.pending,
        });
        expect(pending.single.activityFileName, endsWith('.gpx'));
      });

      test('is imported at once when HealthKit marks it indoor', () async {
        await enable();
        adapter.workouts = [makeWorkout('indoor', hasRoute: false)];

        final result = await service.syncOnResume();

        expect(result, (imported: 1, failed: 0));
      });

      test('without a changes token keeps the last sync back', () async {
        await enable();
        adapter.workouts = [outdoor()];

        await service.syncOnResume();

        expect(await importStore.lastSyncAt(profile.id), isNull);
        expect(await settings.workoutChangesToken(profile.id), isNull);
      });
    });

    test('without background access it leaves the trigger off', () async {
      await enable();
      adapter.backgroundReadAccess = false;

      await service.syncOnResume();

      expect(background.scheduled, [false]);
    });

    test('reads from the earliest changed workout on', () async {
      await enable();
      await settings.setWorkoutChangesToken(profile.id, 'token-1');
      final changedStart = DateTime.utc(2025, 5, 29, 7);
      adapter.changesByToken = {
        'token-1': HealthWorkoutChanges(
          nextToken: 'token-2',
          earliestStart: changedStart,
        ),
      };
      adapter.workouts = [makeWorkout('w1', startedAt: changedStart)];

      final result = await service.syncOnResume();

      expect(result, (imported: 1, failed: 0));
      expect(adapter.changesSinceTokens, ['token-1']);
      expect(adapter.workoutChangesTokenCallCount, 0);
      expect(adapter.readWindows.single.start, changedStart);
      expect(await settings.workoutChangesToken(profile.id), 'token-2');
    });

    test('reads nothing when nothing changed', () async {
      await enable();
      await settings.setWorkoutChangesToken(profile.id, 'token-1');
      await importStore.setLastSyncAt(profile.id, DateTime.utc(2025, 5, 30));
      adapter.changesByToken = {
        'token-1': const HealthWorkoutChanges(nextToken: 'token-2'),
      };

      final result = await service.syncOnResume();

      expect(result, (imported: 0, failed: 0));
      expect(adapter.readWorkoutsCallCount, 0);
      expect(await importStore.lastSyncAt(profile.id), now);
      expect(await settings.workoutChangesToken(profile.id), 'token-2');
    });

    test(
      'a change older than the default range reads only that range',
      () async {
        await enable();
        await settings.setWorkoutChangesToken(profile.id, 'token-1');
        adapter.changesByToken = {
          'token-1': HealthWorkoutChanges(
            nextToken: 'token-2',
            earliestStart: DateTime.utc(2025, 1, 1),
          ),
        };

        await service.syncOnResume();

        expect(adapter.readWindows.single.start, defaultStart);
      },
    );

    test(
      'an expired token reads 48 hours before the last sync and is replaced',
      () async {
        await enable();
        await settings.setWorkoutChangesToken(profile.id, 'old');
        await importStore.setLastSyncAt(
          profile.id,
          DateTime.utc(2025, 5, 30, 8),
        );
        adapter.changesByToken = {'old': const HealthWorkoutChanges.expired()};
        adapter.changesTokens = ['fresh'];

        await service.syncOnResume();

        expect(adapter.readWindows.single.start, DateTime.utc(2025, 5, 28, 8));
        expect(await settings.workoutChangesToken(profile.id), 'fresh');
      },
    );

    test('an old last sync never reaches past the default range', () async {
      await enable();
      await importStore.setLastSyncAt(profile.id, DateTime.utc(2025, 1, 1));

      await service.syncOnResume();

      expect(adapter.readWindows.single.start, defaultStart);
    });

    test('a failed pass keeps the last sync and the token', () async {
      await enable();
      await settings.setWorkoutChangesToken(profile.id, 'token-1');
      final previous = DateTime.utc(2025, 5, 30, 8);
      await importStore.setLastSyncAt(profile.id, previous);
      adapter.changesByToken = {
        'token-1': HealthWorkoutChanges(
          nextToken: 'token-2',
          earliestStart: DateTime.utc(2025, 5, 31),
        ),
      };
      adapter.readWorkoutsError = const AppException(
        AppErrorCode.healthReadFailed,
      );

      await expectLater(service.syncOnResume(), throwsA(isA<AppException>()));

      expect(await importStore.lastSyncAt(profile.id), previous);
      expect(await settings.workoutChangesToken(profile.id), 'token-1');
    });

    test('leaves the screen list and paging untouched', () async {
      await enable();
      adapter.workoutPages = [
        [makeWorkout('recent')],
        [makeWorkout('older')],
        [makeWorkout('recent')],
      ];
      await syncService.loadAvailable(
        range: const HealthImportRange.last3Months(),
      );
      await syncService.loadMoreAvailable();
      final secondPage = adapter.readWindows[1];

      final result = await service.syncOnResume();
      expect(result?.imported, 1);

      // The older workout, outside the default range, is still importable.
      expect(await syncService.importWorkouts(['older']), (
        imported: 1,
        failed: 0,
      ));

      // Paging continues the screen's range where it left off.
      await syncService.loadMoreAvailable();
      expect(
        adapter.readWindows.last.end,
        secondPage.start.subtract(const Duration(microseconds: 1)),
      );
    });

    test('rejects a profile switch while authorization is in flight', () async {
      await enable();
      final grants = Completer<void>();
      access.grantsGate = grants.future;

      final result = service.syncOnResume();
      while (access.grantsCount == 0) {
        await pumpEventQueue();
      }
      activeProfile = const ConnectionProfile(
        id: 'profile-b',
        origin: origin,
        kind: ConnectionKind.selfHosted,
      );
      grants.complete();

      await expectLater(
        result,
        throwsA(
          isA<AppException>().having(
            (error) => error.code,
            'code',
            AppErrorCode.notAuthenticated,
          ),
        ),
      );
      expect(adapter.readWorkoutsCallCount, 0);
      expect(await settings.workoutChangesToken(profile.id), isNull);
    });
  });

  group('deleteLocalData', () {
    test('forgets every profile and stops the background trigger', () async {
      const otherProfileId = 'profile-2';
      await enable();
      await settings.setConnected(profile.id, true);
      await settings.setWorkoutChangesToken(profile.id, 'token');
      // An earlier account that never imported anything.
      await settings.setAutoSyncEnabled('profile-3', true);
      await settings.setConnected('profile-3', true);
      await settings.setWorkoutChangesToken('profile-3', 'token');
      await settings.setAutoSyncEnabled(otherProfileId, true);
      await importStore.markImported(
        profileId: otherProfileId,
        sourceId: 'workout-1',
        localActivityId: 'local-1',
      );
      // The wipe runs after sign-out.
      activeProfile = null;

      await service.deleteLocalData();

      expect(await settings.isAutoSyncEnabled(profile.id), isFalse);
      expect(await settings.isConnected(profile.id), isFalse);
      expect(await settings.workoutChangesToken(profile.id), isNull);
      expect(await settings.isAutoSyncEnabled(otherProfileId), isFalse);
      expect(await settings.isAutoSyncEnabled('profile-3'), isFalse);
      expect(await settings.isConnected('profile-3'), isFalse);
      expect(await settings.workoutChangesToken('profile-3'), isNull);
      expect(await importStore.listProfileIds(), isEmpty);
      expect(background.scheduled, [false]);
      expect(background.scheduledDailyData, [false]);
      expect(dailyImport.deleteCount, 1);
    });
  });

  group('syncInBackground', () {
    test('imports and waits for the uploads', () async {
      await enable();
      adapter.workouts = [makeWorkout('w1')];
      final upload = Completer<void>();
      uploadQueue.uploading = upload.future;
      var finished = false;

      final run = service.syncInBackground().whenComplete(
        () => finished = true,
      );
      await uploadQueue.drainRequested.future;

      expect(
        await importStore.isImported(profileId: profile.id, sourceId: 'w1'),
        isTrue,
      );
      expect(finished, isFalse);
      upload.complete();
      expect(await run, isTrue);
      expect(background.scheduled, isEmpty);
    });

    test('turns the trigger off when the setting is off', () async {
      final succeeded = await service.syncInBackground();

      expect(succeeded, isTrue);
      expect(adapter.readWorkoutsCallCount, 0);
      expect(background.scheduled, [false]);
    });

    test('turns the trigger off when signed out', () async {
      await enable();
      activeProfile = null;

      expect(await service.syncInBackground(), isTrue);
      expect(background.scheduled, [false]);
    });

    test('reads nothing without background access', () async {
      await enable();
      adapter.backgroundReadAccess = false;
      adapter.workouts = [makeWorkout('w1')];

      expect(await service.syncInBackground(), isTrue);
      expect(adapter.readWorkoutsCallCount, 0);
      expect(background.scheduled, [false]);
    });

    test('records a failed pass and reports it', () async {
      await enable();
      adapter.readWorkoutsError = const AppException(
        AppErrorCode.healthReadFailed,
      );

      final succeeded = await service.syncInBackground();

      expect(succeeded, isFalse);
      expect(
        diagnostics.single(DiagnosticsEvents.healthBackgroundSyncFailed),
        isNotEmpty,
      );
      expect(background.scheduled, isEmpty);
    });
  });

  group('daily health data', () {
    test('has a setting of its own', () async {
      expect(await service.isDailyDataEnabled(), isFalse);

      await service.setDailyDataEnabled(true);

      expect(await service.isDailyDataEnabled(), isTrue);
      expect(await service.isEnabled(), isFalse);
      expect(adapter.requestBackgroundReadAccessCallCount, 1);
      expect(background.scheduled, [false]);
      expect(background.scheduledDailyData, [true]);

      activeProfile = null;
      expect(await service.isDailyDataEnabled(), isFalse);
    });

    test('switching one off leaves the trigger on for the other', () async {
      await enable();
      await service.setDailyDataEnabled(true);

      await service.setEnabled(false);

      expect(background.scheduled, [true, false]);
      expect(background.scheduledDailyData, [true, true]);
    });

    test('is off although the access of the other cannot be read', () async {
      await enable();
      await service.setDailyDataEnabled(true);
      adapter.backgroundReadAccessError = StateError('gone');

      await service.setDailyDataEnabled(false);

      expect(await service.isDailyDataEnabled(), isFalse);
      expect(await service.isEnabled(), isTrue);
      expect(background.scheduledDailyData.last, isFalse);
    });

    test('is switched off without a look at the access', () async {
      await service.setDailyDataEnabled(true);
      adapter.backgroundReadAccessError = StateError('gone');

      await service.setDailyDataEnabled(false);

      expect(background.scheduledDailyData, [true, false]);
      expect(diagnostics.events, isEmpty);
    });

    test('is imported with the workouts switched off', () async {
      dailyImport.result = true;

      expect(await service.syncOnResume(), isNull);
      expect(await service.syncInBackground(), isTrue);

      expect(dailyImport.importCount, 2);
      expect(adapter.readWorkoutsCallCount, 0);
      // The background run leaves the trigger as it was.
      expect(background.scheduled, [false]);
      expect(background.scheduledDailyData, [true]);
    });

    test('is imported when the pass over workouts fails', () async {
      await enable();
      dailyImport.result = true;
      adapter.readWorkoutsError = const AppException(
        AppErrorCode.healthReadFailed,
      );

      await expectLater(service.syncOnResume(), throwsA(isA<AppException>()));

      expect(dailyImport.importCount, 1);
      expect(background.scheduled, [true]);
      expect(background.scheduledDailyData, [true]);
    });

    test('does not keep workouts from being imported when it fails', () async {
      await enable();
      adapter.workouts = [makeWorkout('w1')];
      dailyImport.error = const AppException(
        AppErrorCode.healthDataImportFailed,
      );

      await expectLater(service.syncOnResume(), throwsA(isA<AppException>()));

      expect(
        await importStore.isImported(profileId: profile.id, sourceId: 'w1'),
        isTrue,
      );
      expect(background.scheduledDailyData, [true]);
    });

    test('that did not go through fails the background run', () async {
      dailyImport.result = false;

      expect(await service.syncInBackground(), isFalse);
      expect(background.scheduled, isEmpty);
    });
  });

  group('recheck of held workouts', () {
    // Ended 30 minutes before [now], so held back until 11:30.
    HealthWorkout outdoor(String id, {Duration endedBefore = _halfHour}) =>
        makeWorkout(
          id,
          startedAt: now.subtract(endedBefore + const Duration(hours: 1)),
          hasRoute: false,
          routeMayArrive: true,
        );
    final holdEnd = DateTime.utc(2025, 6, 1, 11, 30);

    test('a pass that holds workouts asks for a background recheck when '
        'the first hold ends', () async {
      await enable();
      adapter.workouts = [
        outdoor('later', endedBefore: const Duration(minutes: 10)),
        outdoor('first'),
      ];

      await service.syncOnResume();

      expect(background.scheduled, [true]);
      expect(background.rechecks, [holdEnd]);
    });

    test('a pass without held workouts asks for no recheck', () async {
      await enable();
      adapter.workouts = [makeWorkout('w1')];

      await service.syncOnResume();

      expect(background.rechecks, isEmpty);
    });

    test('without background access the recheck stays in the app', () async {
      await enable();
      adapter.backgroundReadAccess = false;
      adapter.workouts = [outdoor('held')];

      await service.syncOnResume();

      expect(background.scheduled, [false]);
      expect(background.rechecks, isEmpty);
    });

    test('a background pass that still holds asks again', () async {
      await enable();
      adapter.workouts = [outdoor('held')];

      expect(await service.syncInBackground(), isTrue);

      expect(background.rechecks, [holdEnd]);
    });

    test('a failure to ask is recorded and does not fail the pass', () async {
      await enable();
      adapter.workouts = [outdoor('held')];
      background.scheduleRecheckError = StateError('unavailable');

      final result = await service.syncOnResume();

      expect(result, (imported: 0, failed: 0));
      expect(
        diagnostics.single(DiagnosticsEvents.healthBackgroundScheduleFailed),
        containsPair('recheck', true),
      );
    });

    group('in the foreground', () {
      /// Runs [body] in fake time, after a pass that held [held]; `advance`
      /// moves the services' clock with fake time. The services are built in
      /// fake time, so their queues run on its microtasks.
      void afterHeldPass(
        List<HealthWorkout> held,
        void Function(FakeAsync async, void Function(Duration) advance) body,
      ) {
        fakeAsync((async) {
          service.dispose();
          syncService = makeSyncService();
          service = makeService();
          unawaited(enable());
          async.flushMicrotasks();
          adapter.workouts = held;
          unawaited(service.syncOnResume());
          async.flushMicrotasks();
          expect(adapter.readWorkoutsCallCount, 1);
          body(async, (duration) {
            clock = clock.add(duration);
            async.elapse(duration);
          });
        });
      }

      test('runs a pass when the first hold ends', () {
        afterHeldPass([outdoor('held')], (async, advance) {
          advance(const Duration(minutes: 29, seconds: 59));
          expect(adapter.readWorkoutsCallCount, 1);

          adapter.workouts = [];
          advance(const Duration(seconds: 1));
          expect(adapter.readWorkoutsCallCount, 2);

          advance(const Duration(hours: 2));
          expect(
            adapter.readWorkoutsCallCount,
            2,
            reason: 'a pass without held workouts arms no timer',
          );
        });
      });

      test('a later pass re-arms the timer for its own holds', () {
        afterHeldPass([outdoor('held')], (async, advance) {
          // Ended at 10:10, so held until 11:10.
          adapter.workouts = [
            outdoor('held', endedBefore: const Duration(minutes: 50)),
          ];
          advance(const Duration(minutes: 1));
          unawaited(service.syncOnResume());
          async.flushMicrotasks();
          expect(adapter.readWorkoutsCallCount, 2);

          adapter.workouts = [];
          advance(const Duration(minutes: 9));
          expect(adapter.readWorkoutsCallCount, 3);
          advance(const Duration(hours: 1));
          expect(adapter.readWorkoutsCallCount, 3);
        });
      });

      final stops = <String, void Function(HealthAutoSyncService)>{
        'turning automatic import off': (s) => unawaited(s.setEnabled(false)),
        'a sign-out': (s) => unawaited(s.deleteLocalData()),
        'a pass that finds nobody signed in': (s) {
          activeProfile = null;
          unawaited(s.syncInBackground());
        },
        'dispose': (s) => s.dispose(),
      };
      for (final MapEntry(key: name, value: stop) in stops.entries) {
        test('$name cancels the timer', () {
          afterHeldPass([outdoor('held')], (async, advance) {
            stop(service);
            async.flushMicrotasks();
            advance(const Duration(hours: 2));

            expect(adapter.readWorkoutsCallCount, 1);
          });
        });
      }
    });
  });
}

const Duration _halfHour = Duration(minutes: 30);
