import 'dart:async';

import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/features/health/controllers/daily_health_data_controller.dart';
import 'package:endurain/features/health/models/health_metric_entry.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_range.dart';
import 'package:endurain/features/health/models/health_metric_record.dart';
import 'package:endurain/features/health/models/health_metric_span.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/repositories/health_metric_repository.dart';
import 'package:endurain/features/health/repositories/health_metric_settings_repository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/recording_diagnostics.dart';
import '../fakes/fake_health_access_service.dart';
import '../fakes/fake_health_auto_sync_service.dart';
import '../fakes/fake_health_metric_adapter.dart';
import '../fakes/fake_health_metric_import_service.dart';
import '../fakes/fake_health_metric_store.dart';

void main() {
  const profile = ConnectionProfile(
    id: 'profile-1',
    origin: 'https://health.example.test:8443',
    kind: ConnectionKind.selfHosted,
  );
  const allKinds = {
    HealthMetricKind.steps,
    HealthMetricKind.sleep,
    HealthMetricKind.weight,
  };

  late FakeHealthMetricImportService service;
  late FakeHealthMetricStore store;
  late FakeHealthMetricAdapter phone;
  late FakeHealthAccessService access;
  late FakeHealthAutoSyncService autoSync;
  late HealthMetricSettingsRepository settings;
  late HealthSdkStatus sdkStatus;
  late Object? sdkError;
  late ConnectionProfile? activeProfile;
  late DailyHealthDataController controller;

  HealthMetricRecord steps(int daysAgo) {
    final day = service.today.addDays(-daysAgo);
    return HealthMetricRecord(
      kind: HealthMetricKind.steps,
      day: day,
      originApp: 'com.apple.health',
      originName: 'Apple Health',
      value: 1000,
      payload: {'date': '$day', 'steps': 1000},
    );
  }

  List<HealthMetricEntry> entries(int count) => [
    for (var ago = 0; ago < count; ago++)
      HealthMetricEntry.of(steps(ago), updatedAt: DateTime.now()),
  ];

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    service = FakeHealthMetricImportService();
    store = FakeHealthMetricStore();
    phone = FakeHealthMetricAdapter();
    access = FakeHealthAccessService();
    autoSync = FakeHealthAutoSyncService();
    settings = HealthMetricSettingsRepository(
      preferences: FakePreferencesStore(),
      storage: SecureStorageService(),
    );
    sdkStatus = HealthSdkStatus.available;
    sdkError = null;
    activeProfile = profile;
    controller = DailyHealthDataController(
      service: service,
      settings: settings,
      repository: HealthMetricRepository(store: store),
      adapter: phone,
      access: access,
      autoSync: autoSync,
      sdkStatus: () async {
        if (sdkError case final error?) {
          Error.throwWithStackTrace(error, StackTrace.current);
        }
        return sdkStatus;
      },
      activeConnectionProfile: () async => activeProfile,
      diagnostics: RecordingDiagnostics(),
    );
  });

  tearDown(() => controller.dispose());

  group('load', () {
    test('reads the choices, what is new and what was imported', () async {
      await settings.setRange(profile.id, HealthMetricRange.last90Days);
      autoSync.dailyDataEnabled = true;
      service.available = [steps(0), steps(1)];
      store.known = entries(3);

      await controller.load();

      expect(controller.isLoading, isFalse);
      expect(controller.platform, HealthSdkStatus.available);
      expect(controller.serverName, 'health.example.test:8443');
      expect(controller.storeName, 'Apple Health');
      expect(controller.kinds, allKinds);
      expect(controller.range, HealthMetricRange.last90Days);
      expect(controller.autoImport, isTrue);
      expect(controller.preview?.records, hasLength(2));
      expect(controller.imported, hasLength(3));
      expect(controller.hasMoreImported, isFalse);
    });

    test('reads no health data before the setup', () async {
      service.set(isSetUp: false);
      await controller.load();
      expect(service.previewedKinds, isEmpty);
      expect(controller.preview, isNull);
    });

    test('is unsupported when signed out', () async {
      activeProfile = null;
      service.set(isSetUp: false);
      await controller.load();
      expect(controller.platform, HealthSdkStatus.unsupported);
    });

    test('tells why it failed, and works the next time', () async {
      sdkError = StateError('gone');
      await controller.load();
      expect(controller.loadError?.code, AppErrorCode.healthDataImportFailed);
      expect(service.previewedKinds, isEmpty);

      sdkError = null;
      await controller.load();
      expect(controller.loadError, isNull);
      expect(controller.preview, isNotNull);
    });
  });

  group('what is available', () {
    test('goes back window by window', () async {
      await settings.setRange(profile.id, HealthMetricRange.last90Days);
      service.available = [steps(0), steps(40)];
      await controller.load();
      expect(controller.preview?.records, hasLength(1));

      await controller.loadMoreAvailable();
      expect(controller.preview?.records, hasLength(2));
      await controller.loadMoreAvailable();
      expect(controller.preview?.isComplete, isTrue);

      final reads = service.previewedKinds.length;
      await controller.loadMoreAvailable();
      expect(service.previewedKinds, hasLength(reads));
    });

    test('is of the last choice, not of the read that ends last', () async {
      await controller.load();
      final slow = Completer<void>();
      service.beforePreview = () => slow.future;
      final first = controller.setKind(HealthMetricKind.sleep, isOn: false);
      await pumpEventQueue();
      service.beforePreview = null;
      service.available = [steps(0)];

      await controller.setRange(HealthMetricRange.lastYear);
      expect(controller.preview?.records, hasLength(1));
      service.available = [];
      slow.complete();
      await first;

      expect(controller.preview?.records, hasLength(1));
      expect(controller.isLoadingPreview, isFalse);
    });

    test('keeps what is listed when a read fails', () async {
      service.available = [steps(0)];
      await controller.load();
      service.previewError = const AppException(AppErrorCode.healthReadFailed);

      await controller.loadAvailable();

      expect(controller.previewError?.code, AppErrorCode.healthReadFailed);
      expect(controller.preview?.records, hasLength(1));
    });

    test('is not what another choice found', () async {
      service.available = [steps(0)];
      await controller.load();
      service.previewError = const AppException(AppErrorCode.healthReadFailed);

      await controller.setRange(HealthMetricRange.lastYear);

      expect(controller.preview, isNull);
      expect(controller.previewError?.code, AppErrorCode.healthReadFailed);
    });

    test('tells apart that earlier days could not be read', () async {
      await settings.setRange(profile.id, HealthMetricRange.last90Days);
      service.available = [steps(0), steps(40)];
      await controller.load();
      service.previewError = const AppException(AppErrorCode.healthReadFailed);

      await controller.loadMoreAvailable();
      expect(controller.moreError?.code, AppErrorCode.healthReadFailed);
      expect(controller.previewError, isNull);
      expect(controller.preview?.records, hasLength(1));

      service.previewError = null;
      await controller.loadMoreAvailable();
      expect(controller.moreError, isNull);
      expect(controller.preview?.records, hasLength(2));
    });

    test('is nothing with everything switched off', () async {
      await controller.load();
      for (final kind in allKinds) {
        await controller.setKind(kind, isOn: false);
      }
      expect(controller.kinds, isEmpty);
      expect(controller.preview, isNull);
      expect(await settings.kinds(profile.id), isEmpty);
    });
  });

  group('what was imported', () {
    test('comes in pages, and stays as far as it was read', () async {
      store.known = entries(100);
      await controller.load();
      expect(controller.imported, hasLength(40));
      expect(controller.hasMoreImported, isTrue);

      await controller.loadMoreImported();
      expect(controller.imported, hasLength(80));
      await controller.loadImported();
      expect(controller.imported, hasLength(80));
      await controller.loadMoreImported();
      expect(controller.imported, hasLength(100));
      expect(controller.hasMoreImported, isFalse);
    });

    test('knows of refused values beyond the page', () async {
      store.known = entries(100);
      await controller.load();
      expect(controller.hasRefused, isFalse);

      store.known.last = HealthMetricEntry.of(
        steps(99),
        updatedAt: DateTime.now(),
        error: AppErrorCode.healthDataRefused,
      );
      await controller.loadImported();
      expect(controller.hasRefused, isTrue);
    });

    test('knows of refused values although the page cannot be read', () async {
      store
        ..known = [
          HealthMetricEntry.of(
            steps(0),
            updatedAt: DateTime.now(),
            error: AppErrorCode.healthDataRefused,
          ),
        ]
        ..listError = StateError('disk');

      await controller.load();

      expect(controller.importedError, isNotNull);
      expect(controller.hasRefused, isTrue);
    });

    test('tells a failure', () async {
      store.error = StateError('disk');
      await controller.load();
      expect(controller.importedError?.code, AppErrorCode.healthImportFailed);
    });
  });

  group('an import', () {
    test('locks the choices and reads the lists again when it ends', () async {
      service.available = [steps(0)];
      await controller.load();
      await controller.startImport();
      expect(service.importCount, 1);
      expect(controller.canChange, isFalse);
      await controller.setRange(HealthMetricRange.lastYear);
      expect(controller.range, HealthMetricRange.last30Days);

      service.available = [];
      store.known = entries(1);
      service.finish(at: DateTime.now());
      await pumpEventQueue();

      expect(controller.canChange, isTrue);
      expect(controller.preview?.records, isEmpty);
      expect(controller.imported, hasLength(1));
    });

    test('is stopping until it ends', () async {
      await controller.load();
      await controller.startImport();
      controller.stopImport();
      expect(service.cancelCount, 1);
      expect(controller.isStopping, isTrue);
      service.finish();
      expect(controller.isStopping, isFalse);
    });

    test('sends a refused value again', () async {
      final entry = entries(1).single;
      await controller.retry(entry);
      expect(service.retried, [entry.key]);
    });
  });

  group('access', () {
    test('the first request sets the import up', () async {
      service.set(isSetUp: false);
      await controller.load();
      service.available = [steps(0)];

      await controller.requestAccess();

      expect(service.setUpCount, 1);
      expect(controller.status.isSetUp, isTrue);
      expect(controller.preview?.records, hasLength(1));
    });

    test('a request that fails tells so', () async {
      service
        ..set(isSetUp: false)
        ..setUpError = const AppException(AppErrorCode.healthUnavailable);
      await controller.load();

      await controller.requestAccess();

      expect(controller.actionError?.code, AppErrorCode.healthUnavailable);
      expect(controller.status.isSetUp, isFalse);
    });

    test('iOS never names what is not allowed', () async {
      await controller.load();
      expect(controller.notAllowed, isEmpty);
    });

    test('Android names it until it is allowed', () async {
      phone.accessNow = (
        readable: {HealthMetricKind.steps},
        needsRequest: true,
      );
      await controller.load();
      expect(controller.notAllowed, {
        HealthMetricKind.sleep,
        HealthMetricKind.weight,
      });

      // Health Connect no longer shows its question.
      await controller.requestAccess();
      expect(controller.accessDeclined, isTrue);

      // Allowed in Health Connect itself.
      phone.accessNow = (readable: allKinds, needsRequest: false);
      final reads = service.previewedKinds.length;
      await controller.recheckAccess();
      expect(controller.notAllowed, isEmpty);
      expect(service.previewedKinds, hasLength(reads + 1));
    });

    test('is not looked at again with nothing missing', () async {
      service.available = [steps(0)];
      await controller.load();
      final reads = service.previewedKinds.length;
      await controller.recheckAccess();
      expect(service.previewedKinds, hasLength(reads));
    });

    test('Health Connect installed meanwhile opens the import', () async {
      sdkStatus = HealthSdkStatus.needsProviderInstall;
      service.set(isSetUp: false);
      await controller.load();
      await controller.installHealthConnect();
      expect(access.installCount, 1);

      sdkStatus = HealthSdkStatus.available;
      await controller.recheckAccess();
      expect(controller.platform, HealthSdkStatus.available);
    });

    test('to past data is asked for, then allowed in Health Connect', () async {
      service.limit = HealthMetricLimit.readableHistory;
      await controller.load();
      final reads = service.previewedKinds.length;

      await controller.requestHistoryAccess();
      expect(controller.historyDeclined, isTrue);
      expect(service.previewedKinds, hasLength(reads));

      access.historyAccessOnRequest = true;
      await controller.requestHistoryAccess();
      expect(controller.historyDeclined, isFalse);
      expect(service.previewedKinds, hasLength(reads + 1));
    });
  });

  test('the automatic import is switched on, or tells why not', () async {
    await controller.load();
    await controller.setAutoImport(true);
    expect(autoSync.dailyDataEnabled, isTrue);
    expect(controller.autoImport, isTrue);

    autoSync.setDailyDataError = const AppException(
      AppErrorCode.notAuthenticated,
    );
    await controller.setAutoImport(false);
    expect(controller.autoImport, isTrue);
    expect(controller.actionError?.code, AppErrorCode.notAuthenticated);
  });

  test('the switch shows what was kept when a later step fails', () async {
    autoSync
      ..dailyDataEnabled = true
      ..savesBeforeError = true
      ..setDailyDataError = StateError('gone');
    await controller.load();

    await controller.setAutoImport(false);

    expect(controller.autoImport, isFalse);
    expect(controller.actionError, isNotNull);
  });
}
