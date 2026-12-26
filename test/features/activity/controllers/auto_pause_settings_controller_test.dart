import 'package:endurain/core/services/app_preferences_store.dart';
import 'package:endurain/features/activity/controllers/auto_pause_settings_controller.dart';
import 'package:endurain/features/activity/repositories/auto_pause_settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/setting_save_failure.dart';

class _ThrowingPreferencesBackend implements AppPreferencesBackend {
  @override
  Future<void> delete(String key) => Future.error(StateError('unavailable'));

  @override
  Future<String?> read(String key) => Future.error(StateError('unavailable'));

  @override
  Future<void> write(String key, String value) =>
      Future.error(StateError('unavailable'));

  @override
  Future<void> deleteWhere(bool Function(String key) test) =>
      Future.error(StateError('unavailable'));
}

void main() {
  late FakePreferencesStore preferences;
  late AutoPauseSettingsRepository repository;

  var saves = 0;

  AutoPauseSettingsController buildController() => AutoPauseSettingsController(
    repository: repository,
    onSaved: () async => saves++,
  );

  setUp(() {
    saves = 0;
    preferences = FakePreferencesStore();
    repository = AutoPauseSettingsRepository(preferences: preferences);
  });

  group('AutoPauseSettingsController', () {
    test('starts unloaded with the safe defaults', () {
      final controller = buildController();
      addTearDown(controller.dispose);

      expect(controller.enabled, isTrue);
      expect(
        controller.delaySeconds,
        AutoPauseSettingsRepository.defaultDelaySeconds,
      );
    });

    test('load reads the persisted preferences and notifies', () async {
      await repository.setEnabled(false);
      await repository.setDelaySeconds(30);
      final controller = buildController();
      addTearDown(controller.dispose);
      var notified = false;
      controller.addListener(() => notified = true);

      await controller.load();

      expect(controller.enabled, isFalse);
      expect(controller.delaySeconds, 30);
      expect(notified, isTrue);
    });

    test('setEnabled updates state immediately and persists', () async {
      final controller = buildController();
      addTearDown(controller.dispose);

      await controller.setEnabled(false);

      expect(controller.enabled, isFalse);
      expect(await repository.isEnabled(), isFalse);
      expect(saves, 1);
    });

    test('setEnabled rolls back and throws when persistence fails', () async {
      final controller = AutoPauseSettingsController(
        repository: AutoPauseSettingsRepository(
          preferences: AppPreferencesStore(
            backend: _ThrowingPreferencesBackend(),
          ),
        ),
        onSaved: () async => saves++,
      );
      addTearDown(controller.dispose);

      await expectLater(controller.setEnabled(false), throwsSettingSaveFailed);

      expect(controller.enabled, isTrue);
      expect(saves, 0);
    });

    test('setDelaySeconds reports the saved setting', () async {
      final controller = buildController();
      addTearDown(controller.dispose);

      await controller.setDelaySeconds(30);

      expect(saves, 1);
    });

    test(
      'setDelaySeconds clamps out-of-range values before persisting',
      () async {
        final controller = buildController();
        addTearDown(controller.dispose);

        await controller.setDelaySeconds(500);

        expect(
          controller.delaySeconds,
          AutoPauseSettingsRepository.maxDelaySeconds,
        );
        expect(
          await repository.getDelaySeconds(),
          AutoPauseSettingsRepository.maxDelaySeconds,
        );
      },
    );

    test(
      'setDelaySeconds rolls back and throws when persistence fails',
      () async {
        final controller = AutoPauseSettingsController(
          repository: AutoPauseSettingsRepository(
            preferences: AppPreferencesStore(
              backend: _ThrowingPreferencesBackend(),
            ),
          ),
          onSaved: () async => saves++,
        );
        addTearDown(controller.dispose);

        await expectLater(
          controller.setDelaySeconds(30),
          throwsSettingSaveFailed,
        );

        expect(
          controller.delaySeconds,
          AutoPauseSettingsRepository.defaultDelaySeconds,
        );
        expect(saves, 0);
      },
    );

    test('two quick saves that fail go back to the stored delay', () async {
      final controller = buildController();
      addTearDown(controller.dispose);
      await controller.load();
      preferences.failWrites = true;

      await Future.wait([
        controller.setDelaySeconds(30),
        expectLater(controller.setDelaySeconds(60), throwsSettingSaveFailed),
      ]);

      expect(
        controller.delaySeconds,
        AutoPauseSettingsRepository.defaultDelaySeconds,
      );
      expect(saves, 0);
    });
  });
}
