import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/health/controllers/health_save_settings_controller.dart';
import 'package:endurain/features/health/repositories/health_save_settings_repository.dart';
import 'package:endurain/features/health/repositories/sqflite_health_save_store.dart';
import 'package:endurain/features/health/services/health_save_queue.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/fake_health_workout_save_adapter.dart';
import '../../../helpers/fake_preferences_store.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late SqfliteHealthSaveStore store;
  late HealthSaveSettingsRepository settings;
  late FakeHealthWorkoutSaveAdapter adapter;
  late HealthSaveSettingsController controller;

  setUp(() {
    store = SqfliteHealthSaveStore(
      databaseFactory: databaseFactoryFfiNoIsolate,
      databasePath: inMemoryDatabasePath,
    );
    settings = HealthSaveSettingsRepository(
      preferences: FakePreferencesStore(),
    );
    adapter = FakeHealthWorkoutSaveAdapter();
    controller = HealthSaveSettingsController(
      settings: settings,
      adapter: adapter,
      queue: HealthSaveQueue(
        store: store,
        settings: settings,
        adapter: adapter,
        localActivities: LocalActivityRepository(
          supportDirectoryProvider: () async => throw UnimplementedError(),
        ),
      ),
    );
  });

  tearDown(() => store.close());

  test('loads the switch and whether access is missing', () async {
    await controller.load();

    expect(controller.isLoaded, isTrue);
    expect(controller.enabled, isTrue);
    expect(controller.hasAccess, isFalse);
  });

  test('turning saving off drops the pending saves', () async {
    await controller.load();
    await store.add('a');

    await controller.setEnabled(false);

    expect(controller.enabled, isFalse);
    expect(await settings.isEnabled(), isFalse);
    expect(await store.list(), isEmpty);
    expect(adapter.requests, 0);
  });

  test('turning saving on asks for missing access', () async {
    await settings.setEnabled(false);
    await controller.load();
    adapter.grantOnRequest = true;

    await controller.setEnabled(true);

    expect(adapter.requests, 1);
    expect(controller.hasAccess, isTrue);
    expect(await settings.isAccessRequested(), isTrue);
  });

  test('allowing access shows whether it was granted', () async {
    await controller.load();

    await controller.allowAccess();

    expect(adapter.requests, 1);
    expect(controller.hasAccess, isFalse);
    expect(controller.isRequesting, isFalse);
  });
}
