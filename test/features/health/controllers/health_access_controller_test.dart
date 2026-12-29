import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/health/controllers/health_access_controller.dart';
import 'package:endurain/features/health/models/health_access.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/repositories/health_save_settings_repository.dart';
import 'package:endurain/features/health/repositories/sqflite_health_save_store.dart';
import 'package:endurain/features/health/services/health_save_queue.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/fake_health_workout_save_adapter.dart';
import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/setting_save_failure.dart';
import '../fakes/fake_health_access_adapter.dart';
import '../fakes/fake_health_access_service.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  const missing = HealthAccess(
    sdkStatus: HealthSdkStatus.available,
    needsRequest: true,
  );
  const allowed = HealthAccess(
    sdkStatus: HealthSdkStatus.available,
    write: allWrites,
  );

  late FakePreferencesStore preferences;
  late SqfliteHealthSaveStore store;
  late HealthSaveSettingsRepository settings;
  late FakeHealthAccessService service;
  late HealthAccessController controller;

  setUp(() {
    store = SqfliteHealthSaveStore(
      databaseFactory: databaseFactoryFfiNoIsolate,
      databasePath: inMemoryDatabasePath,
    );
    preferences = FakePreferencesStore();
    settings = HealthSaveSettingsRepository(preferences: preferences);
    service = FakeHealthAccessService(access: missing);
    controller = HealthAccessController(
      service: service,
      saveSettings: settings,
      saveQueue: HealthSaveQueue(
        store: store,
        settings: settings,
        adapter: FakeHealthWorkoutSaveAdapter(),
        requestAccess: () async {},
        canSave: () async => false,
        isAppOnScreen: () => true,
        localActivities: LocalActivityRepository(
          supportDirectoryProvider: () async => throw UnimplementedError(),
        ),
      ),
    );
  });

  tearDown(() async {
    controller.dispose();
    await store.close();
  });

  test('loads the save switch and the access', () async {
    expect(controller.access, isNull);

    await controller.load();

    expect(controller.saveEnabled, isTrue);
    expect(controller.access, same(missing));
  });

  test('turning saving off drops the pending saves', () async {
    await controller.load();
    await store.add('a');

    await controller.setSaveEnabled(false);

    expect(controller.saveEnabled, isFalse);
    expect(await settings.isEnabled(), isFalse);
    expect(await store.list(), isEmpty);
    expect(service.requestCount, 0);
  });

  test('keeps the pending saves when turning saving off fails', () async {
    await controller.load();
    await store.add('a');
    preferences.failWrites = true;

    // Two quick taps: neither is stored, so saving is still on.
    final off = controller.setSaveEnabled(false);
    final on = controller.setSaveEnabled(true);
    await Future.wait([off, on]);

    expect(controller.saveEnabled, isTrue);
    expect(await store.list(), hasLength(1));

    await expectLater(
      controller.setSaveEnabled(false),
      throwsSettingSaveFailed,
    );

    expect(controller.saveEnabled, isTrue);
    expect(await store.list(), hasLength(1));
  });

  test('does not ask for access when turning saving on fails', () async {
    await settings.setEnabled(false);
    await controller.load();
    preferences.failWrites = true;

    await expectLater(controller.setSaveEnabled(true), throwsSettingSaveFailed);

    expect(controller.saveEnabled, isFalse);
    expect(service.requestCount, 0);
  });

  test('turning saving on asks for access it can still ask for', () async {
    await settings.setEnabled(false);
    await controller.load();
    service.accessAfterRequest = allowed;

    await controller.setSaveEnabled(true);

    expect(service.requestCount, 1);
    expect(controller.access, same(allowed));
  });

  test('turning saving on does not ask when no request would show', () async {
    service.access = const HealthAccess(sdkStatus: HealthSdkStatus.available);
    await settings.setEnabled(false);
    await controller.load();

    await controller.setSaveEnabled(true);

    expect(service.requestCount, 0);
    expect(controller.saveEnabled, isTrue);
  });

  test('requesting access reloads what was allowed', () async {
    await controller.load();
    service.accessAfterRequest = allowed;

    await controller.requestAccess();

    expect(service.requestCount, 1);
    expect(controller.access, same(allowed));
    expect(controller.isRequesting, isFalse);
    expect(controller.error, isNull);
  });

  test('says when only the platform settings can allow access', () async {
    await controller.load();
    service.settingsNeeded = true;

    expect(await controller.requestAccess(), isTrue);
  });

  test('a failed request shows its error and the current access', () async {
    await controller.load();
    service.nextError = const AppException(AppErrorCode.healthUnavailable);

    await controller.requestAccess();

    expect(controller.error?.code, AppErrorCode.healthUnavailable);
    expect(controller.access, same(missing));
    expect(controller.isRequesting, isFalse);
  });

  test('installing Health Connect loads the access again', () async {
    service.access = const HealthAccess(
      sdkStatus: HealthSdkStatus.needsProviderInstall,
    );
    await controller.load();
    service.access = allowed;

    await controller.installHealthConnect();

    expect(service.installCount, 1);
    expect(controller.access, same(allowed));
  });
}
