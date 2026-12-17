import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/split_interval.dart';
import 'package:endurain/features/activity/models/split_settings.dart';
import 'package:endurain/features/activity/repositories/audio_announcement_settings_repository.dart';
import 'package:endurain/features/activity/repositories/split_settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_preferences_store.dart';

void main() {
  late FakePreferencesStore preferences;
  late SplitSettingsRepository repository;

  setUp(() {
    preferences = FakePreferencesStore();
    repository = SplitSettingsRepository(preferences: preferences);
  });

  group('SplitSettingsRepository', () {
    test('returns defaults when nothing is stored anywhere', () async {
      final settings = await repository.getSettings();

      expect(settings.storedIntervalFor(ActivityType.run), isNull);
    });

    test('round-trips a customized value', () async {
      await repository.setSettings(
        const SplitSettings().withInterval(
          ActivityType.run,
          const SplitInterval(unit: SplitIntervalUnit.time, timeSeconds: 600),
        ),
      );

      final loaded = await repository.getSettings();

      expect(loaded.intervalFor(ActivityType.run).timeSeconds, 600);
      expect(loaded.intervalFor(ActivityType.run).unit, SplitIntervalUnit.time);
    });

    test(
      'takes the intervals from the old announcement settings once',
      () async {
        await preferences.write(
          key: AudioAnnouncementSettingsRepository.settingsKey,
          value:
              '{"masterEnabled":true,"intervals":{'
              '"run":{"enabled":true,"unit":"time","distanceMeters":1000,'
              '"timeSeconds":900}}}',
        );

        final migrated = await repository.getSettings();
        expect(migrated.intervalFor(ActivityType.run).timeSeconds, 900);
        expect(
          migrated.intervalFor(ActivityType.run).unit,
          SplitIntervalUnit.time,
        );

        // Saved, so a later change to the old value is not read again.
        await preferences.write(
          key: AudioAnnouncementSettingsRepository.settingsKey,
          value: '{"intervals":{"run":{"timeSeconds":120}}}',
        );
        final again = await repository.getSettings();
        expect(again.intervalFor(ActivityType.run).timeSeconds, 900);
      },
    );

    test('malformed old settings give the defaults', () async {
      await preferences.write(
        key: AudioAnnouncementSettingsRepository.settingsKey,
        value: '{broken',
      );

      final settings = await repository.getSettings();

      expect(settings.storedIntervalFor(ActivityType.run), isNull);
    });
  });
}
