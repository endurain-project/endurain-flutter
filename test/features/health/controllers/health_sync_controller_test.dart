import 'dart:async';

import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health/controllers/health_sync_controller.dart';
import 'package:endurain/features/health/models/health_authorization_status.dart';
import 'package:endurain/features/health/models/health_history_limit.dart';
import 'package:endurain/features/health/models/health_import_range.dart';
import 'package:endurain/features/health/models/health_imported_workout.dart';
import 'package:endurain/features/health/models/health_route_point.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/models/health_sync_state.dart';
import 'package:endurain/features/health/models/health_workout.dart';
import 'package:endurain/features/health/models/health_workout_type.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_health_access_service.dart';
import '../fakes/fake_health_auto_sync_service.dart';
import '../fakes/fake_health_sync_service.dart';

void main() {
  final start = DateTime.utc(2025, 6, 1, 9, 0);
  final end = DateTime.utc(2025, 6, 1, 10, 0);

  HealthWorkout makeWorkout(
    String id, {
    bool hasRoute = true,
    bool routeWithheld = false,
  }) => HealthWorkout(
    sourceId: id,
    routeWithheld: routeWithheld,
    type: HealthWorkoutType.run,
    startedAt: start,
    endedAt: end,
    route: hasRoute
        ? [HealthRoutePoint(latitude: 38.0, longitude: -9.0, time: start)]
        : const [],
  );

  late FakeHealthSyncService service;
  late FakeHealthAccessService access;
  late HealthSyncController controller;

  setUp(() {
    service = FakeHealthSyncService(
      sdkStatus: HealthSdkStatus.available,
      authStatus: HealthAuthorizationStatus.notDetermined,
    );
    access = FakeHealthAccessService();
    controller = HealthSyncController(
      service: service,
      access: access,
      autoSync: FakeHealthAutoSyncService(),
      diagnostics: const NoopDiagnosticsRecorder(),
    );
  });

  tearDown(() => controller.dispose());

  group('HealthSyncController', () {
    test('dispose clears the route-scoped service discovery cache', () {
      final localService = FakeHealthSyncService();
      final localController = HealthSyncController(
        service: localService,
        access: FakeHealthAccessService(),
        autoSync: FakeHealthAutoSyncService(),
        diagnostics: const NoopDiagnosticsRecorder(),
      );

      localController.dispose();

      expect(localService.clearDiscoveryCacheCallCount, 1);
    });

    // ── loadStatus ──────────────────────────────────────────────────────────

    group('loadStatus', () {
      test('updates sdkStatus and authStatus on success', () async {
        service.authStatus = HealthAuthorizationStatus.granted;
        await controller.loadStatus();

        expect(controller.state.sdkStatus, HealthSdkStatus.available);
        expect(controller.state.authStatus, HealthAuthorizationStatus.granted);
        expect(controller.state.error, isNull);
      });

      test('stores error on failure', () async {
        service.nextError = const AppException(AppErrorCode.healthReadFailed);
        await controller.loadStatus();

        expect(controller.state.error, isNotNull);
        expect(controller.state.error!.code, AppErrorCode.healthReadFailed);
      });

      test('does not query authStatus when sdk is unsupported', () async {
        service.sdkStatus = HealthSdkStatus.unsupported;
        await controller.loadStatus();

        expect(controller.state.sdkStatus, HealthSdkStatus.unsupported);
        expect(
          controller.state.authStatus,
          HealthAuthorizationStatus.notDetermined,
        );
      });

      test('auto-loads importable workouts when access is granted', () async {
        service.authStatus = HealthAuthorizationStatus.granted;
        service.workouts = [makeWorkout('w1')];

        await controller.loadStatus();

        expect(service.listImportableCallCount, 1);
        expect(controller.state.importableWorkouts, hasLength(1));
      });

      test('does not load workouts when access is not granted', () async {
        service.authStatus = HealthAuthorizationStatus.denied;

        await controller.loadStatus();

        expect(service.listImportableCallCount, 0);
        expect(controller.state.importableWorkouts, isEmpty);
      });
    });

    group('range and views', () {
      test('changing range reloads available workouts', () async {
        service.authStatus = HealthAuthorizationStatus.granted;
        service.workouts = [makeWorkout('w1')];

        await controller.setRange(const HealthImportRange.last3Months());

        expect(
          controller.state.selectedRange.preset,
          HealthImportRangePreset.last3Months,
        );
        expect(service.lastRange?.preset, HealthImportRangePreset.last3Months);
        expect(service.loadAvailableCallCount, 1);
      });

      test('loadMoreAvailable appends the service page state', () async {
        service.authStatus = HealthAuthorizationStatus.granted;
        service.workouts = [makeWorkout('w1')];
        service.availableHasMore = true;
        await controller.loadImportableWorkouts();
        service.workouts = [makeWorkout('w1'), makeWorkout('w2')];

        await controller.loadMoreAvailable();

        expect(service.loadMoreAvailableCallCount, 1);
        expect(
          controller.state.importableWorkouts.map(
            (workout) => workout.sourceId,
          ),
          ['w1', 'w2'],
        );
        expect(controller.state.availableHasMore, isFalse);
      });

      test('selecting Imported loads its first page lazily', () async {
        service.importedWorkouts = [
          HealthImportedWorkout(
            sourceId: 'w1',
            localActivityId: 'local-1',
            importedAt: DateTime.utc(2026, 7, 1),
          ),
        ];

        await controller.selectView(HealthSyncView.imported);

        expect(controller.state.selectedView, HealthSyncView.imported);
        expect(service.listImportedCallCount, 1);
        expect(controller.state.importedWorkouts, hasLength(1));
      });

      test('restoring a missing import returns to Available', () async {
        final imported = HealthImportedWorkout(
          sourceId: 'w1',
          localActivityId: 'local-1',
          importedAt: DateTime.utc(2026, 7, 1),
        );
        service.importedWorkouts = [imported];
        service.workouts = [makeWorkout('w1')];
        await controller.selectView(HealthSyncView.imported);

        await controller.restoreMissingImport(imported);

        expect(service.restoreMissingImportCallCount, 1);
        expect(controller.state.selectedView, HealthSyncView.available);
        expect(controller.state.importableWorkouts, hasLength(1));
      });

      test('queue completion refreshes loaded imported statuses', () async {
        final uploadCompleted = StreamController<void>();
        addTearDown(uploadCompleted.close);
        controller.dispose();
        controller = HealthSyncController(
          service: service,
          access: FakeHealthAccessService(),
          autoSync: FakeHealthAutoSyncService(),
          diagnostics: const NoopDiagnosticsRecorder(),
          uploadCompletedSignal: uploadCompleted.stream,
        );
        service.importedWorkouts = [
          HealthImportedWorkout(
            sourceId: 'w1',
            localActivityId: 'local-1',
            importedAt: DateTime.utc(2026, 7, 1),
          ),
        ];
        await controller.selectView(HealthSyncView.imported);
        final callsBefore = service.listImportedCallCount;

        uploadCompleted.add(null);
        await pumpEventQueue();

        expect(service.listImportedCallCount, callsBefore + 1);
      });
    });

    // ── startImporting ──────────────────────────────────────────────────────

    group('startImporting', () {
      test('asks for access, turns the import on and lists workouts', () async {
        service.workouts = [makeWorkout('w1')];

        await controller.startImporting();

        expect(access.requestCount, 1);
        expect(service.startImportingCallCount, 1);
        expect(controller.state.authStatus, HealthAuthorizationStatus.granted);
        expect(controller.state.importableWorkouts, hasLength(1));
        expect(controller.state.error, isNull);
      });

      test('says so when Health Connect refuses reading workouts', () async {
        service.authAfterStart = HealthAuthorizationStatus.denied;

        await controller.startImporting();

        expect(controller.state.authStatus, HealthAuthorizationStatus.denied);
        expect(
          controller.state.error!.code,
          AppErrorCode.healthPermissionDenied,
        );
      });

      test('does not turn the import on when the request fails', () async {
        access.nextError = const AppException(AppErrorCode.healthUnavailable);

        await controller.startImporting();

        expect(service.startImportingCallCount, 0);
        expect(controller.state.error!.code, AppErrorCode.healthUnavailable);
        expect(controller.state.isCheckingStatus, isFalse);
      });
    });

    // ── loadImportableWorkouts ──────────────────────────────────────────────

    group('loadImportableWorkouts', () {
      test('populates importableWorkouts and clears selection', () async {
        service.workouts = [makeWorkout('w1'), makeWorkout('w2')];
        await controller.loadImportableWorkouts();

        expect(controller.state.importableWorkouts, hasLength(2));
        expect(controller.state.selectedSourceIds, isEmpty);
        expect(controller.state.isLoadingWorkouts, isFalse);
      });

      test('copies route-consent guidance count from service', () async {
        service.routeConsentDeniedCountValue = 3;
        service.workouts = [makeWorkout('w1', hasRoute: false)];

        await controller.loadImportableWorkouts();

        expect(controller.state.routeConsentDeniedCount, 3);
      });

      group('with older workouts that may be missing', () {
        setUp(() async {
          service
            ..historyLimitValue = HealthHistoryLimit.possible
            ..workouts = [makeWorkout('recent')];
          await controller.loadImportableWorkouts();
          // What the next read returns with access to past data.
          service
            ..historyLimitValue = HealthHistoryLimit.none
            ..workouts = [makeWorkout('recent'), makeWorkout('old')];
        });

        test('lists them once access to past data is given', () async {
          expect(controller.state.historyLimit, HealthHistoryLimit.possible);
          access.historyAccessOnRequest = true;

          await controller.requestHistoryAccess();

          expect(controller.state.importableWorkouts, hasLength(2));
          expect(controller.state.historyLimit, HealthHistoryLimit.none);
          expect(controller.state.historyAccessDeclined, isFalse);
        });

        test('keeps the list and remembers that access was declined', () async {
          await controller.requestHistoryAccess();

          expect(controller.state.importableWorkouts, hasLength(1));
          expect(controller.state.historyAccessDeclined, isTrue);
          expect(controller.state.isRequestingHistoryAccess, isFalse);
          expect(controller.state.error, isNull);
        });

        test('shows why access could not be asked for', () async {
          access.nextError = const AppException(AppErrorCode.healthUnavailable);

          await controller.requestHistoryAccess();

          expect(controller.state.error?.code, AppErrorCode.healthUnavailable);
          expect(controller.state.isRequestingHistoryAccess, isFalse);
          expect(controller.state.historyAccessDeclined, isFalse);
        });

        test('leaves the list alone while Health Connect is asking', () async {
          access
            ..historyAccess = true
            ..duringHistoryRequest = () async {
              expect(controller.state.isRequestingHistoryAccess, isTrue);
              await controller.refreshHistoryAccess();
              expect(controller.state.importableWorkouts, hasLength(1));
            };

          await controller.requestHistoryAccess();
        });

        test('lists them after access was given in Health Connect', () async {
          access.historyAccess = true;

          await controller.refreshHistoryAccess();

          expect(controller.state.importableWorkouts, hasLength(2));
        });

        test('keeps the selection on return without access', () async {
          controller.toggleSelection('recent');

          await controller.refreshHistoryAccess();

          expect(controller.state.selectedSourceIds, {'recent'});
          expect(controller.state.importableWorkouts, hasLength(1));
        });

        test('shows an error when the access cannot be checked', () async {
          access.nextError = const AppException(AppErrorCode.healthReadFailed);

          await controller.refreshHistoryAccess();

          expect(controller.state.error?.code, AppErrorCode.healthReadFailed);
          expect(controller.state.importableWorkouts, hasLength(1));
        });
      });

      test('shows loading flag then clears it', () async {
        final states = <bool>[];
        controller.addListener(
          () => states.add(controller.state.isLoadingWorkouts),
        );

        service.workouts = [makeWorkout('w1')];
        await controller.loadImportableWorkouts();

        expect(states, contains(true));
        expect(controller.state.isLoadingWorkouts, isFalse);
      });

      test('stores error and clears loading flag on failure', () async {
        service.nextError = const AppException(AppErrorCode.healthReadFailed);
        await controller.loadImportableWorkouts();

        expect(controller.state.isLoadingWorkouts, isFalse);
        expect(controller.state.error!.code, AppErrorCode.healthReadFailed);
      });

      test('returns to authorization when the read lacks permission', () async {
        service.authStatus = HealthAuthorizationStatus.granted;
        await controller.loadStatus();
        service.nextError = const AppException(
          AppErrorCode.healthPermissionDenied,
        );

        await controller.loadImportableWorkouts();

        expect(
          controller.state.authStatus,
          HealthAuthorizationStatus.notDetermined,
        );
      });

      test(
        'keeps authorization when a read fails for another reason',
        () async {
          service.authStatus = HealthAuthorizationStatus.granted;
          await controller.loadStatus();
          service.nextError = const AppException(AppErrorCode.healthReadFailed);

          await controller.loadImportableWorkouts();

          expect(
            controller.state.authStatus,
            HealthAuthorizationStatus.granted,
          );
          expect(controller.state.error!.code, AppErrorCode.healthReadFailed);
        },
      );
    });

    // ── Selection ───────────────────────────────────────────────────────────

    group('toggleSelection', () {
      test('adds a route-bearing workout to the selection', () async {
        service.workouts = [makeWorkout('w1')];
        await controller.loadImportableWorkouts();

        controller.toggleSelection('w1');
        expect(controller.state.selectedSourceIds, contains('w1'));
      });

      test('removes a workout that is already selected', () async {
        service.workouts = [makeWorkout('w1')];
        await controller.loadImportableWorkouts();

        controller.toggleSelection('w1');
        controller.toggleSelection('w1');
        expect(controller.state.selectedSourceIds, isNot(contains('w1')));
      });

      test('selects a workout without a route', () async {
        service.workouts = [makeWorkout('w1', hasRoute: false)];
        await controller.loadImportableWorkouts();

        controller.toggleSelection('w1');
        expect(controller.state.selectedSourceIds, {'w1'});
      });

      test('ignores workouts whose route is withheld', () async {
        service.workouts = [
          makeWorkout('w1', hasRoute: false, routeWithheld: true),
        ];
        await controller.loadImportableWorkouts();

        controller.toggleSelection('w1');
        expect(controller.state.selectedSourceIds, isEmpty);
      });
    });

    group('selectAll / clearSelection', () {
      test('selectAll selects the importable workouts', () async {
        service.workouts = [
          makeWorkout('w1'),
          makeWorkout('w2', hasRoute: false),
          makeWorkout('w3', hasRoute: false, routeWithheld: true),
        ];
        await controller.loadImportableWorkouts();

        controller.selectAll();
        expect(controller.state.selectedSourceIds, {'w1', 'w2'});
      });

      test('clearSelection empties the selection', () async {
        service.workouts = [makeWorkout('w1'), makeWorkout('w2')];
        await controller.loadImportableWorkouts();

        controller.selectAll();
        controller.clearSelection();
        expect(controller.state.selectedSourceIds, isEmpty);
      });
    });

    // ── importSelected ──────────────────────────────────────────────────────

    group('importSelected', () {
      test('imports selected workouts and refreshes candidates', () async {
        service.workouts = [makeWorkout('w1'), makeWorkout('w2')];
        await controller.loadImportableWorkouts();
        controller.toggleSelection('w1');

        await controller.importSelected();

        expect(controller.state.importedCount, 1);
        expect(controller.state.isImporting, isFalse);
        expect(controller.state.selectedSourceIds, isEmpty);
        // w2 should still be in the list
        expect(
          controller.state.importableWorkouts.map((w) => w.sourceId),
          contains('w2'),
        );
      });

      test('no-op when nothing is selected', () async {
        await controller.importSelected();
        expect(service.importWorkoutsCallCount, 0);
      });

      test(
        'stores error on failure without losing isImporting=false',
        () async {
          service.workouts = [makeWorkout('w1')];
          await controller.loadImportableWorkouts();
          controller.toggleSelection('w1');
          service.nextError = const AppException(
            AppErrorCode.healthImportFailed,
          );

          await controller.importSelected();

          expect(controller.state.isImporting, isFalse);
          expect(controller.state.error!.code, AppErrorCode.healthImportFailed);
        },
      );
    });
  });
}
