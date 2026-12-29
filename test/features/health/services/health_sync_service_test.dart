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
import 'package:endurain/features/health/models/health_authorization_status.dart';
import 'package:endurain/features/health/models/health_data_kind.dart';
import 'package:endurain/features/health/models/health_history_limit.dart';
import 'package:endurain/features/health/models/health_import_range.dart';
import 'package:endurain/features/health/models/health_route_point.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/models/health_workout.dart';
import 'package:endurain/features/health/models/health_workout_summary.dart';
import 'package:endurain/features/health/repositories/health_import_repository.dart';
import 'package:endurain/features/health/repositories/health_sync_settings_repository.dart';
import 'package:endurain/features/health/services/health_sync_service.dart';
import 'package:endurain/features/health/services/health_workout_file_builder.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/local_activity_listing.dart';
import '../../../helpers/server_track_metrics_vectors.dart';
import '../fakes/fake_health_access_adapter.dart';
import '../fakes/fake_health_import_store.dart';
import '../fakes/fake_health_platform_adapter.dart';

// Fake ActivityUploadQueue that records drain() calls.
class _FakeUploadQueue extends ActivityUploadQueue {
  int drainCount = 0;

  _FakeUploadQueue(LocalActivityRepository repository)
    : super(repository: repository, uploadService: ActivityUploadService());

  @override
  Future<void> drain() async => drainCount++;
}

/// First page of importable workouts, discarding pagination metadata.
Future<List<HealthWorkoutSummary>> _listImportable(
  HealthSyncService service,
) async => (await service.loadAvailable()).items;

void main() {
  const origin = 'https://example.test';
  const profile = ConnectionProfile(
    id: 'profile-1',
    origin: origin,
    kind: ConnectionKind.selfHosted,
  );
  sqfliteFfiInit();
  TestWidgetsFlutterBinding.ensureInitialized();

  final start = DateTime.utc(2025, 6, 1, 9, 0);
  final end = DateTime.utc(2025, 6, 1, 10, 0);

  /// What an automatic import reads.
  final bounds = HealthImportBounds(
    startInclusive: DateTime.utc(2025, 5, 31),
    endExclusive: DateTime.utc(2025, 6, 2),
  );

  HealthWorkout makeWorkout(
    String id, {
    bool hasRoute = true,
    bool routeWithheld = false,
    bool routeMayArrive = false,
    DateTime? endedAt,
  }) => HealthWorkout(
    sourceId: id,
    routeWithheld: routeWithheld,
    routeMayArrive: routeMayArrive,
    type: ActivityType.run,
    startedAt: start,
    endedAt: endedAt ?? end,
    route: hasRoute
        ? [HealthRoutePoint(latitude: 38.0, longitude: -9.0, time: start)]
        : const [],
  );

  /// An outdoor workout without a route that ended 10 minutes before the
  /// service's clock, so automatic imports still hold it back.
  HealthWorkout heldWorkout(String id) => makeWorkout(
    id,
    hasRoute: false,
    routeMayArrive: true,
    endedAt: DateTime.utc(2025, 6, 1, 10, 50),
  );

  late Directory tempDir;
  late LocalActivityRepository localActivities;
  late FakeHealthImportStore importStore;
  late FakeHealthPlatformAdapter adapter;
  late FakeHealthAccessAdapter access;
  late _FakeUploadQueue uploadQueue;
  late HealthSyncService service;
  late FakePreferencesStore healthPrefs;
  late SecureStorageService healthStorage;

  HealthSyncSettingsRepository makeSyncSettings() {
    return HealthSyncSettingsRepository(
      preferences: healthPrefs,
      storage: healthStorage,
    );
  }

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    healthPrefs = FakePreferencesStore();
    healthStorage = SecureStorageService();
    tempDir = await Directory.systemTemp.createTemp('health_sync_test_');
    final activityStore = SqfliteActivityStore(
      databaseFactory: databaseFactoryFfiNoIsolate,
      databasePath: '${tempDir.path}${Platform.pathSeparator}activity.db',
    );
    localActivities = LocalActivityRepository(
      supportDirectoryProvider: () async => tempDir,
      store: activityStore,
    );
    importStore = FakeHealthImportStore();
    adapter = FakeHealthPlatformAdapter(sdkStatus: HealthSdkStatus.available);
    access = FakeHealthAccessAdapter();
    uploadQueue = _FakeUploadQueue(localActivities);

    service = HealthSyncService(
      adapter: adapter,
      access: access,
      importRepository: HealthImportRepository(store: importStore),
      localActivities: localActivities,
      uploadQueue: uploadQueue,
      fileBuilder: const HealthWorkoutFileBuilder(),
      syncSettings: makeSyncSettings(),
      diagnostics: const NoopDiagnosticsRecorder(),
      healthSyncEnabled: true,
      activeConnectionProfile: () async => profile,
      now: () => DateTime.utc(2025, 6, 1, 11, 0),
    );
  });

  tearDown(() async {
    await tempDir.delete(recursive: true);
  });

  // ── I1: Feature flag ───────────────────────────────────────────────────────

  group('feature flag off', () {
    late HealthSyncService disabledService;

    setUp(() {
      disabledService = HealthSyncService(
        adapter: adapter,
        access: access,
        importRepository: HealthImportRepository(store: importStore),
        localActivities: localActivities,
        uploadQueue: uploadQueue,
        fileBuilder: const HealthWorkoutFileBuilder(),
        syncSettings: makeSyncSettings(),
        diagnostics: const NoopDiagnosticsRecorder(),
        healthSyncEnabled: false,
        activeConnectionProfile: () async => profile,
        now: () => DateTime.utc(2025, 6, 1, 11, 0),
      );
    });

    test('status returns unsupported without calling adapter', () async {
      expect(await disabledService.status(), HealthSdkStatus.unsupported);
      expect(adapter.getSdkStatusCallCount, 0);
    });

    test('listImportable returns empty without calling adapter', () async {
      adapter.workouts = [makeWorkout('w1')];
      final result = await _listImportable(disabledService);
      expect(result, isEmpty);
      expect(adapter.readWorkoutsCallCount, 0);
    });

    test('importWorkouts returns zero counts', () async {
      adapter.workouts = [makeWorkout('w1')];
      await _listImportable(disabledService);
      final result = await disabledService.importWorkouts(['w1']);
      expect(result.imported, 0);
      expect(result.failed, 0);
    });
  });

  group('connection', () {
    test('keeps the connection when a read fails transiently', () async {
      final settings = makeSyncSettings();
      await settings.setConnected(profile.id, true);
      adapter.readWorkoutsError = const AppException(
        AppErrorCode.healthReadFailed,
        isTransient: true,
      );

      await expectLater(_listImportable(service), throwsA(isA<AppException>()));

      expect(await settings.isConnected(profile.id), isTrue);
    });
  });

  // ── currentAuthorizationStatus: the import is opted into ─────────────────

  group('currentAuthorizationStatus', () {
    test('is not determined until the import is started', () async {
      expect(
        await service.currentAuthorizationStatus(),
        HealthAuthorizationStatus.notDetermined,
      );
    });

    test('is granted once started while workouts may be read', () async {
      await service.startImporting();

      expect(await makeSyncSettings().isConnected(profile.id), isTrue);
      expect(
        await service.currentAuthorizationStatus(),
        HealthAuthorizationStatus.granted,
      );
    });

    test('is denied when Health Connect refuses reading workouts', () async {
      access.read = reportedReads({HealthDataKind.heartRate});
      await service.startImporting();

      expect(
        await service.currentAuthorizationStatus(),
        HealthAuthorizationStatus.denied,
      );
    });

    test('cannot be started without a signed-in account', () async {
      final guestService = HealthSyncService(
        adapter: adapter,
        access: access,
        importRepository: HealthImportRepository(store: importStore),
        localActivities: localActivities,
        uploadQueue: uploadQueue,
        fileBuilder: const HealthWorkoutFileBuilder(),
        syncSettings: makeSyncSettings(),
        diagnostics: const NoopDiagnosticsRecorder(),
        healthSyncEnabled: true,
        activeConnectionProfile: () async => null,
      );

      await expectLater(
        guestService.startImporting(),
        throwsA(isA<AppException>()),
      );
      expect(
        await guestService.currentAuthorizationStatus(),
        HealthAuthorizationStatus.notDetermined,
      );
    });
  });

  // ── I3: listImportable ────────────────────────────────────────────────────

  group('listImportable', () {
    test('excludes already-imported workouts', () async {
      adapter.workouts = [makeWorkout('w1'), makeWorkout('w2')];
      await service.importIncremental(profile, bounds);
      adapter.workouts = [makeWorkout('w1'), makeWorkout('w2')];

      final result = await _listImportable(service);
      expect(result, isEmpty);
    });

    test('loads a wider range in 30-day chunks', () async {
      adapter.workoutPages = [
        [makeWorkout('recent')],
        [makeWorkout('older')],
      ];

      final first = await service.loadAvailable(
        range: const HealthImportRange.last3Months(),
      );
      final second = await service.loadMoreAvailable();

      expect(adapter.readWindows, hasLength(2));
      expect(
        adapter.readWindows.first.end.difference(
          adapter.readWindows.first.start,
        ),
        lessThanOrEqualTo(const Duration(days: 30)),
      );
      expect(first.items.map((workout) => workout.sourceId), ['recent']);
      expect(second.items.map((workout) => workout.sourceId).toSet(), {
        'recent',
        'older',
      });
      expect(second.hasMore, isTrue);
    });

    test(
      'keeps a missing imported record hidden until explicit restore',
      () async {
        adapter.workouts = [makeWorkout('w1')];
        await importStore.markImported(
          profileId: profile.id,
          sourceId: 'w1',
          localActivityId: 'missing-local',
        );

        final result = await _listImportable(service);

        expect(result, isEmpty);
        expect(
          await importStore.isImported(profileId: profile.id, sourceId: 'w1'),
          isTrue,
        );

        final imported = (await service.listImported()).items.single;
        expect(imported.localActivity, isNull);
        await service.restoreMissingImport(imported);

        final restored = await _listImportable(service);
        expect(restored.map((workout) => workout.sourceId), ['w1']);
      },
    );

    test('lists workouts without a route as importable candidates, but '
        'not the ones whose route is withheld', () async {
      adapter.workouts = [
        makeWorkout('w1', hasRoute: false),
        makeWorkout('w2'),
        makeWorkout('w3', hasRoute: false, routeWithheld: true),
      ];
      final result = await _listImportable(service);
      expect(result, hasLength(3));
      expect(result.where((w) => w.isImportable), hasLength(2));
      expect(result.singleWhere((w) => !w.isImportable).sourceId, 'w3');
    });

    test('exposes route consent denied count from adapter', () async {
      adapter.routeConsentDeniedCountValue = 2;
      adapter.workouts = [makeWorkout('w1', hasRoute: false)];

      await _listImportable(service);

      expect(service.routeConsentDeniedCount, 2);
    });

    test(
      'clearDiscoveryCache drops cached candidates and consent count',
      () async {
        adapter.routeConsentDeniedCountValue = 2;
        adapter.workouts = [makeWorkout('w1', hasRoute: false)];
        await _listImportable(service);
        expect(service.routeConsentDeniedCount, 2);

        await service.clearDiscoveryCache();

        expect(service.routeConsentDeniedCount, 0);
      },
    );

    test('returns empty list when no workouts from adapter', () async {
      adapter.workouts = [];
      expect(await _listImportable(service), isEmpty);
    });

    test('keeps the import on when the read lacks permission', () async {
      final settings = makeSyncSettings();
      await settings.setConnected(profile.id, true);
      adapter.readWorkoutsError = const AppException(
        AppErrorCode.healthPermissionDenied,
      );

      await expectLater(_listImportable(service), throwsA(isA<AppException>()));

      // Only the user stops the import; the access shows as refused instead.
      expect(await settings.isConnected(profile.id), isTrue);
    });

    test('keeps the connection when a read fails for another reason', () async {
      final settings = makeSyncSettings();
      await settings.setConnected(profile.id, true);
      adapter.readWorkoutsError = const AppException(
        AppErrorCode.healthReadFailed,
      );

      await expectLater(_listImportable(service), throwsA(isA<AppException>()));

      expect(await settings.isConnected(profile.id), isTrue);
    });

    test('skips imported workouts inside the read', () async {
      adapter.workouts = [makeWorkout('w1')];
      await service.importIncremental(profile, bounds);
      adapter.workouts = [makeWorkout('w1'), makeWorkout('w2')];

      final result = await _listImportable(service);

      expect(result.map((w) => w.sourceId), ['w2']);
      expect(adapter.excludedSourceIds, ['w1']);
    });

    group('when the platform limits older workouts', () {
      setUp(() {
        adapter
          ..historyLimitedBefore = DateTime.utc(
            2025,
            6,
            1,
            11,
          ).subtract(const Duration(days: 30))
          ..workoutPages = [
            [makeWorkout('recent')],
            [makeWorkout('older')],
            const [],
          ];
      });

      test('keeps paging back while they may still be readable', () async {
        adapter.limitOfOlderReads = HealthHistoryLimit.possible;

        await service.loadAvailable(range: const HealthImportRange.lastYear());
        expect(service.historyLimit, HealthHistoryLimit.none);

        final second = await service.loadMoreAvailable();
        expect(second.items.map((w) => w.sourceId), {'recent', 'older'});
        expect(second.hasMore, isTrue);
        expect(service.historyLimit, HealthHistoryLimit.possible);

        await service.loadMoreAvailable();
        expect(adapter.readWindows, hasLength(3));
      });

      test('stops paging back once nothing older can be read', () async {
        adapter.limitOfOlderReads = HealthHistoryLimit.reached;

        final first = await service.loadAvailable(
          range: const HealthImportRange.lastYear(),
        );
        expect(first.hasMore, isTrue);

        final second = await service.loadMoreAvailable();
        expect(second.hasMore, isFalse);
        expect(service.historyLimit, HealthHistoryLimit.reached);

        await service.loadMoreAvailable();
        expect(adapter.readWindows, hasLength(2));

        await service.loadAvailable(range: const HealthImportRange.lastYear());
        expect(service.historyLimit, HealthHistoryLimit.none);
      });

      test('still tells of missing workouts when access is given between two '
          'pages', () async {
        adapter.limitOfOlderReads = HealthHistoryLimit.possible;
        await service.loadAvailable(range: const HealthImportRange.lastYear());
        await service.loadMoreAvailable();

        adapter.limitOfOlderReads = HealthHistoryLimit.none;
        await service.loadMoreAvailable();

        expect(service.historyLimit, HealthHistoryLimit.possible);
      });
    });
  });

  // ── I4: importWorkouts ────────────────────────────────────────────────────

  group('importWorkouts', () {
    test('persists exactly the selected route-bearing workouts', () async {
      adapter.workouts = [
        makeWorkout('w1'),
        makeWorkout('w2'),
        makeWorkout('w3'),
      ];
      await _listImportable(service);

      final result = await service.importWorkouts(['w1', 'w2']);

      expect(result.imported, 2);
      expect(result.failed, 0);
      expect(
        await importStore.isImported(profileId: profile.id, sourceId: 'w1'),
        isTrue,
      );
      expect(
        await importStore.isImported(profileId: profile.id, sourceId: 'w2'),
        isTrue,
      );
      expect(
        await importStore.isImported(profileId: profile.id, sourceId: 'w3'),
        isFalse,
      );

      final pending = await localActivities.listByUploadStatus({
        LocalActivityUploadStatus.pending,
      });
      expect(pending, hasLength(2));
    });

    test('stores the metrics the server computes from the GPX', () async {
      final vector = ServerTrackMetricsVector.load().singleWhere(
        (vector) => vector.name == 'run standing at a light in the middle',
      );
      final points = vector.segments.single;
      adapter.workouts = [
        HealthWorkout(
          sourceId: 'w1',
          type: ActivityType.run,
          startedAt: points.first.timestamp,
          endedAt: points.last.timestamp,
          route: [
            for (final point in points)
              HealthRoutePoint(
                latitude: point.latitude,
                longitude: point.longitude,
                time: point.timestamp,
                elevation: point.elevationMeters,
              ),
          ],
        ),
      ];
      await _listImportable(service);

      await service.importWorkouts(['w1']);

      final pending = await localActivities.listByUploadStatus({
        LocalActivityUploadStatus.pending,
      });
      vector.expectRecordMatches(pending.single);
    });

    test('derives a stable idempotency key from the source workout', () async {
      adapter.workouts = [makeWorkout('w1')];
      await _listImportable(service);
      await service.importWorkouts(['w1']);

      final pending = await localActivities.listByUploadStatus({
        LocalActivityUploadStatus.pending,
      });
      expect(pending.single.idempotencyKey, startsWith('health_'));
      expect(pending.single.idempotencyKey, isNot(contains('w1')));
      expect(
        pending.single.effectiveIdempotencyKey,
        pending.single.idempotencyKey,
      );
      expect(pending.single.id, pending.single.idempotencyKey);
    });

    test('skips workouts whose route is withheld', () async {
      adapter.workouts = [
        makeWorkout('w1', hasRoute: false, routeWithheld: true),
      ];
      await _listImportable(service);

      final result = await service.importWorkouts(['w1']);
      expect(result.imported, 0);
      expect(result.failed, 0);
      expect(
        await importStore.isImported(profileId: profile.id, sourceId: 'w1'),
        isFalse,
      );
    });

    test('imports a workout without a route as a TCX activity', () async {
      adapter.workouts = [makeWorkout('w1', hasRoute: false)];
      await _listImportable(service);

      final result = await service.importWorkouts(['w1']);

      expect(result.imported, 1);
      final pending = await localActivities.listByUploadStatus({
        LocalActivityUploadStatus.pending,
      });
      expect(pending.single.activityFileName, endsWith('.tcx'));
      expect(pending.single.pointCount, 0);
    });

    test('imports a workout held back from automatic imports', () async {
      adapter.workouts = [heldWorkout('held')];
      await _listImportable(service);

      final result = await service.importWorkouts(['held']);

      expect(result.imported, 1);
      expect(
        await importStore.isImported(profileId: profile.id, sourceId: 'held'),
        isTrue,
      );
    });

    test('counts a selected workout missing from the list as failed', () async {
      adapter.workouts = [makeWorkout('w1')];
      await _listImportable(service);

      final result = await service.importWorkouts(['w1', 'unknown']);

      expect(result.imported, 1);
      expect(result.failed, 1);
    });

    test('does not count a selection imported meanwhile as failed', () async {
      adapter.workouts = [makeWorkout('w1')];
      await _listImportable(service);
      await service.importWorkouts(['w1']);
      await _listImportable(service);

      final result = await service.importWorkouts(['w1']);

      expect(result.imported, 0);
      expect(result.failed, 0);
    });

    test('lists the workouts first when nothing was listed yet', () async {
      adapter.workouts = [makeWorkout('w1'), makeWorkout('w2')];

      final result = await service.importWorkouts(['w1', 'w2']);

      expect(result.imported, 2);
    });

    group('reads the selected workouts again', () {
      setUp(() async {
        adapter.workoutPages = [
          [makeWorkout('recent'), makeWorkout('recent-2')],
          [makeWorkout('older')],
          [makeWorkout('oldest')],
        ];
        await service.loadAvailable(range: const HealthImportRange.lastYear());
        await service.loadMoreAvailable();
        await service.loadMoreAvailable();
      });

      test('only from the pages that listed them', () async {
        final [firstPage, _, lastPage] = adapter.readWindows.toList();
        adapter.readWindows.clear();
        adapter.workoutPages = [
          [makeWorkout('recent'), makeWorkout('recent-2')],
          [makeWorkout('oldest')],
        ];
        adapter.excludedSourceIds.clear();

        final result = await service.importWorkouts(['oldest', 'recent']);

        expect(result, (imported: 2, failed: 0));
        expect(adapter.readWindows, [firstPage, lastPage]);
        // Left out before its heart rate is read.
        expect(adapter.excludedSourceIds, ['recent-2']);
        final pending = await localActivities.listByUploadStatus({
          LocalActivityUploadStatus.pending,
        });
        expect(pending.map((record) => record.pointCount), [1, 1]);
      });

      test('and counts one deleted from Health since as failed', () async {
        adapter.workoutPages = [
          [makeWorkout('recent')],
          [makeWorkout('older')],
        ];

        final result = await service.importWorkouts(['recent', 'recent-2']);

        expect(result, (imported: 1, failed: 1));
      });

      test('and never imports one without the route it was listed '
          'with', () async {
        adapter.workoutPages = [
          [
            makeWorkout('recent', hasRoute: false),
            makeWorkout('recent-2', hasRoute: false, routeWithheld: true),
          ],
        ];

        final result = await service.importWorkouts(['recent', 'recent-2']);

        expect(result, (imported: 0, failed: 2));
        expect(await localActivities.count(), 0);
      });

      test('and imports the route that arrived since it was listed', () async {
        adapter.workouts = [makeWorkout('late', hasRoute: false)];
        adapter.workoutPages = const [];
        await _listImportable(service);
        adapter.workouts = [makeWorkout('late')];

        final result = await service.importWorkouts(['late']);

        expect(result, (imported: 1, failed: 0));
        final pending = await localActivities.listByUploadStatus({
          LocalActivityUploadStatus.pending,
        });
        expect(pending.single.pointCount, 1);
      });

      test('and imports the other pages when one cannot be read', () async {
        adapter
          ..readWorkoutsError = const AppException(
            AppErrorCode.healthReadFailed,
          )
          ..readErrorsBefore = DateTime.utc(2025, 5, 20);

        final result = await service.importWorkouts(['recent', 'older']);

        expect(result, (imported: 1, failed: 1));
        expect(
          await importStore.isImported(
            profileId: profile.id,
            sourceId: 'recent',
          ),
          isTrue,
        );
      });
    });

    test('drain is called after successful imports', () async {
      adapter.workouts = [makeWorkout('w1')];
      await _listImportable(service);
      uploadQueue.drainCount = 0;

      await service.importWorkouts(['w1']);
      await Future<void>.delayed(Duration.zero); // let unawaited drain fire
      expect(uploadQueue.drainCount, 1);
    });

    test(
      'unselected workouts are still importable on next listImportable',
      () async {
        adapter.workouts = [makeWorkout('w1'), makeWorkout('w2')];
        await _listImportable(service);
        await service.importWorkouts(['w1']);

        final candidates = await _listImportable(service);
        expect(candidates.map((w) => w.sourceId), contains('w2'));
        expect(candidates.map((w) => w.sourceId), isNot(contains('w1')));
      },
    );
  });

  // ── I5: importIncremental ─────────────────────────────────────────────────

  group('workouts recorded by the companion watch', () {
    late HealthSyncService watchAwareService;

    setUp(() {
      watchAwareService = HealthSyncService(
        adapter: adapter,
        access: access,
        importRepository: HealthImportRepository(store: importStore),
        localActivities: localActivities,
        uploadQueue: uploadQueue,
        fileBuilder: const HealthWorkoutFileBuilder(),
        syncSettings: makeSyncSettings(),
        diagnostics: const NoopDiagnosticsRecorder(),
        healthSyncEnabled: true,
        activeConnectionProfile: () async => profile,
        isRecordedElsewhere: (sourceId) async => sourceId == 'w1',
        now: () => DateTime.utc(2025, 6, 1, 11, 0),
      );
    });

    test('are not offered for import', () async {
      adapter.workouts = [makeWorkout('w1'), makeWorkout('w2')];

      final result = await _listImportable(watchAwareService);

      expect(result.map((w) => w.sourceId), ['w2']);
    });

    test('are skipped by an automatic import', () async {
      adapter.workouts = [makeWorkout('w1'), makeWorkout('w2')];

      final result = await watchAwareService.importIncremental(profile, bounds);

      expect(result.imported, 1);
      expect(
        await importStore.isImported(profileId: profile.id, sourceId: 'w1'),
        isFalse,
      );
      expect(await localActivities.count(), 1);
    });

    test('are skipped even when selected explicitly', () async {
      adapter.workouts = [makeWorkout('w1'), makeWorkout('w2')];
      await _listImportable(service);

      final result = await watchAwareService.importWorkouts(['w1']);

      expect(result.imported, 0);
      expect(result.failed, 0);
      expect(await localActivities.count(), 0);
    });
  });

  group('importIncremental', () {
    test('reports when the first held workout stops being held', () async {
      adapter.workouts = [
        makeWorkout(
          'later',
          hasRoute: false,
          routeMayArrive: true,
          endedAt: DateTime.utc(2025, 6, 1, 10, 55),
        ),
        heldWorkout('held'),
        makeWorkout('w1'),
      ];

      final result = await service.importIncremental(profile, bounds);

      expect(result.imported, 1);
      expect(result.heldUntil, DateTime.utc(2025, 6, 1, 11, 50));
    });

    test('reports no hold when nothing is held back', () async {
      adapter.workouts = [makeWorkout('w1')];

      final result = await service.importIncremental(profile, bounds);

      expect(result.imported, 1);
      expect(result.heldUntil, isNull);
    });

    test('reads only its bounds, whatever range is listed', () async {
      adapter.workoutPages = [
        [makeWorkout('wide')],
        [makeWorkout('recent')],
      ];
      await service.loadAvailable(range: const HealthImportRange.lastYear());

      final result = await service.importIncremental(profile, bounds);

      expect(result.imported, 1);
      expect(adapter.readWindows, hasLength(2));
      expect(adapter.readWindows.last.start, bounds.startInclusive);
      expect(
        await importStore.isImported(profileId: profile.id, sourceId: 'recent'),
        isTrue,
      );
      expect(
        await importStore.isImported(profileId: profile.id, sourceId: 'wide'),
        isFalse,
      );
    });

    test('imports every workout whose route is not withheld', () async {
      adapter.workouts = [
        makeWorkout('w1'),
        makeWorkout('w2', hasRoute: false),
        makeWorkout('w3', hasRoute: false, routeWithheld: true),
      ];

      final result = await service.importIncremental(profile, bounds);

      expect(result.imported, 2);
      expect(
        await importStore.isImported(profileId: profile.id, sourceId: 'w1'),
        isTrue,
      );
      expect(
        await importStore.isImported(profileId: profile.id, sourceId: 'w2'),
        isTrue,
      );
      expect(
        await importStore.isImported(profileId: profile.id, sourceId: 'w3'),
        isFalse,
      );
    });

    test('imports nothing when there are no workouts', () async {
      adapter.workouts = [];

      final result = await service.importIncremental(profile, bounds);

      expect(result.imported, 0);
      expect(result.failed, 0);
    });
  });

  group('connection ownership and coordination', () {
    test('guest mode cannot discover or import health data', () async {
      final guestService = HealthSyncService(
        adapter: adapter,
        access: access,
        importRepository: HealthImportRepository(store: importStore),
        localActivities: localActivities,
        uploadQueue: uploadQueue,
        fileBuilder: const HealthWorkoutFileBuilder(),
        syncSettings: makeSyncSettings(),
        diagnostics: const NoopDiagnosticsRecorder(),
        healthSyncEnabled: true,
        activeConnectionProfile: () async => null,
      );
      adapter.workouts = [makeWorkout('w1')];

      await expectLater(
        _listImportable(guestService),
        throwsA(
          isA<AppException>().having(
            (error) => error.code,
            'code',
            AppErrorCode.notAuthenticated,
          ),
        ),
      );
      expect(adapter.readWorkoutsCallCount, 0);
    });

    test(
      'the same source workout remains independent across login profiles',
      () async {
        var activeProfile = const ConnectionProfile(
          id: 'profile-a',
          origin: 'https://same.example',
          kind: ConnectionKind.selfHosted,
        );
        final scopedService = HealthSyncService(
          adapter: adapter,
          access: access,
          importRepository: HealthImportRepository(store: importStore),
          localActivities: localActivities,
          uploadQueue: uploadQueue,
          fileBuilder: const HealthWorkoutFileBuilder(),
          syncSettings: makeSyncSettings(),
          diagnostics: const NoopDiagnosticsRecorder(),
          healthSyncEnabled: true,
          activeConnectionProfile: () async => activeProfile,
          now: () => DateTime.utc(2025, 6, 1, 11),
        );
        adapter.workouts = [makeWorkout('w1')];

        await scopedService.importIncremental(activeProfile, bounds);
        activeProfile = const ConnectionProfile(
          id: 'profile-b',
          origin: 'https://same.example',
          kind: ConnectionKind.selfHosted,
        );
        final candidates = await _listImportable(scopedService);

        expect(candidates.map((workout) => workout.sourceId), contains('w1'));
        expect(
          await importStore.isImported(profileId: 'profile-a', sourceId: 'w1'),
          isTrue,
        );
        expect(
          await importStore.isImported(profileId: 'profile-b', sourceId: 'w1'),
          isFalse,
        );
      },
    );

    test('distinct concurrent selections are serialized, not merged', () async {
      adapter.workouts = [makeWorkout('w1'), makeWorkout('w2')];
      await _listImportable(service);

      final results = await Future.wait([
        service.importWorkouts(['w1']),
        service.importWorkouts(['w2']),
      ]);

      expect(results.fold<int>(0, (sum, result) => sum + result.imported), 2);
      expect(
        await importStore.isImported(profileId: profile.id, sourceId: 'w1'),
        isTrue,
      );
      expect(
        await importStore.isImported(profileId: profile.id, sourceId: 'w2'),
        isTrue,
      );
    });

    test('disconnect keeps platform access and clears the import', () async {
      await makeSyncSettings().setConnected(profile.id, true);
      await makeSyncSettings().setAutoSyncEnabled(profile.id, true);
      adapter.workouts = [makeWorkout('w1')];
      await service.importIncremental(profile, bounds);

      await service.disconnect();

      expect(await makeSyncSettings().isConnected(profile.id), isFalse);
      expect(await makeSyncSettings().isAutoSyncEnabled(profile.id), isFalse);
      expect(
        await importStore.isImported(profileId: profile.id, sourceId: 'w1'),
        isFalse,
      );
    });
  });

  group('imported history', () {
    test('joins imported rows to local activity status', () async {
      adapter.workouts = [makeWorkout('w1')];
      await service.importIncremental(profile, bounds);

      final page = await service.listImported();

      expect(page.items, hasLength(1));
      expect(page.items.single.sourceId, 'w1');
      expect(page.items.single.localActivity, isNotNull);
      expect(
        page.items.single.localActivity?.uploadStatus,
        LocalActivityUploadStatus.pending,
      );
    });

    test('restores only after the local activity is missing', () async {
      adapter.workouts = [makeWorkout('w1')];
      await service.importIncremental(profile, bounds);
      final imported = (await service.listImported()).items.single;

      await expectLater(
        service.restoreMissingImport(imported),
        throwsA(
          isA<AppException>().having(
            (error) => error.code,
            'code',
            AppErrorCode.healthImportFailed,
          ),
        ),
      );

      await localActivities.delete(imported.localActivityId);
      await service.restoreMissingImport(imported);
      expect(
        await importStore.isImported(profileId: profile.id, sourceId: 'w1'),
        isFalse,
      );
    });

    test('rejects restore after the active profile changes', () async {
      var activeProfile = const ConnectionProfile(
        id: 'profile-a',
        origin: origin,
        kind: ConnectionKind.selfHosted,
      );
      final scopedService = HealthSyncService(
        adapter: adapter,
        access: access,
        importRepository: HealthImportRepository(store: importStore),
        localActivities: localActivities,
        uploadQueue: uploadQueue,
        fileBuilder: const HealthWorkoutFileBuilder(),
        syncSettings: makeSyncSettings(),
        diagnostics: const NoopDiagnosticsRecorder(),
        healthSyncEnabled: true,
        activeConnectionProfile: () async => activeProfile,
        now: () => DateTime.utc(2025, 6, 1, 11),
      );
      adapter.workouts = [makeWorkout('w1')];
      await scopedService.importIncremental(activeProfile, bounds);
      final imported = (await scopedService.listImported()).items.single;
      await localActivities.delete(imported.localActivityId);

      activeProfile = const ConnectionProfile(
        id: 'profile-b',
        origin: origin,
        kind: ConnectionKind.selfHosted,
      );

      await expectLater(
        scopedService.restoreMissingImport(imported),
        throwsA(
          isA<AppException>().having(
            (error) => error.code,
            'code',
            AppErrorCode.healthImportFailed,
          ),
        ),
      );
      expect(
        await importStore.isImported(profileId: 'profile-a', sourceId: 'w1'),
        isTrue,
      );
    });
  });
}
