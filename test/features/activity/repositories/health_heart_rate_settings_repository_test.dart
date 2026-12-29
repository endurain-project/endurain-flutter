import 'package:endurain/core/services/app_preferences_store.dart';
import 'package:endurain/features/activity/repositories/health_heart_rate_settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_preferences_store.dart';

class _UnreadablePreferences extends AppPreferencesStore {
  @override
  Future<String?> read({required String key}) =>
      throw StateError('Preferences are unavailable');
}

void main() {
  group('HealthHeartRateSettingsRepository', () {
    test('has no choice until one is made', () async {
      final repository = HealthHeartRateSettingsRepository(
        preferences: FakePreferencesStore(),
      );

      expect(await repository.getChoice(), isNull);
      for (final choice in [true, false]) {
        await repository.setEnabled(choice);
        expect(await repository.getChoice(), choice);
      }
    });

    test('an unreadable choice counts as no, so nothing is asked', () async {
      final repository = HealthHeartRateSettingsRepository(
        preferences: _UnreadablePreferences(),
      );

      expect(await repository.getChoice(), isFalse);
    });
  });
}
