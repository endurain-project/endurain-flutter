import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/features/activity/controllers/split_settings_controller.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/split_interval.dart';
import 'package:endurain/features/activity/models/split_settings.dart';
import 'package:endurain/features/activity/repositories/split_settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_preferences_store.dart';

void main() {
  late SplitSettingsRepository repository;

  setUp(() {
    repository = SplitSettingsRepository(preferences: FakePreferencesStore());
  });

  group('SplitSettingsController', () {
    test('setInterval only updates the targeted type and persists', () async {
      final controller = SplitSettingsController(repository: repository);
      addTearDown(controller.dispose);

      await controller.setInterval(
        ActivityType.ride,
        const SplitInterval(distanceMeters: 8000),
      );

      expect(
        controller.settings.intervalFor(ActivityType.ride).distanceMeters,
        8000,
      );
      expect(
        controller.settings.intervalFor(ActivityType.run).distanceMeters,
        1000,
      );
      final persisted = await repository.getSettings();
      expect(persisted.intervalFor(ActivityType.ride).distanceMeters, 8000);
    });

    test('setInterval persists a value equal to the metric default', () async {
      final controller = SplitSettingsController(repository: repository);
      addTearDown(controller.dispose);

      // 1 km is the metric default for a run; comparing against the resolved
      // default would skip the write and leave an imperial user on the mile
      // they just changed away from.
      await controller.setInterval(
        ActivityType.run,
        const SplitInterval(distanceMeters: 1000),
      );

      final persisted = await repository.getSettings();
      expect(
        persisted
            .intervalFor(
              ActivityType.run,
              measurementSystem: MeasurementSystem.imperial,
            )
            .distanceMeters,
        1000,
      );
    });

    test('load reads the persisted settings and notifies once', () async {
      await repository.setSettings(
        const SplitSettings().withInterval(
          ActivityType.run,
          const SplitInterval(distanceMeters: 2000),
        ),
      );
      final controller = SplitSettingsController(repository: repository);
      addTearDown(controller.dispose);
      var notifications = 0;
      controller.addListener(() => notifications++);

      await controller.load();

      expect(
        controller.settings.intervalFor(ActivityType.run).distanceMeters,
        2000,
      );
      expect(notifications, 1);
    });

    test('load falls back to defaults when the read throws', () async {
      final controller = SplitSettingsController(
        repository: _ThrowingRepository(),
      );
      addTearDown(controller.dispose);

      await controller.load();

      expect(controller.settings.storedIntervalFor(ActivityType.run), isNull);
    });
  });
}

class _ThrowingRepository implements SplitSettingsRepository {
  @override
  Future<SplitSettings> getSettings() async => throw StateError('unavailable');

  @override
  Future<void> setSettings(SplitSettings settings) async {}
}
