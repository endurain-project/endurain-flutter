import 'package:endurain/features/activity/models/recording_screen_view.dart';
import 'package:endurain/features/activity/repositories/recording_screen_settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_preferences_store.dart';

void main() {
  late FakePreferencesStore preferences;
  late RecordingScreenSettingsRepository repository;

  setUp(() {
    preferences = FakePreferencesStore();
    repository = RecordingScreenSettingsRepository(preferences: preferences);
  });

  group('RecordingScreenSettingsRepository', () {
    test('defaults to the stats view', () async {
      expect(await repository.getView(), RecordingScreenView.stats);
    });

    test('round-trips each view', () async {
      for (final view in RecordingScreenView.values) {
        await repository.setView(view);
        expect(await repository.getView(), view);
      }
    });

    test('a malformed value gives the stats view', () async {
      await preferences.write(
        key: RecordingScreenSettingsRepository.viewKey,
        value: 'sideways',
      );

      expect(await repository.getView(), RecordingScreenView.stats);
    });
  });

  test('the toggle switches between the two views', () {
    expect(RecordingScreenView.stats.other, RecordingScreenView.map);
    expect(RecordingScreenView.map.other, RecordingScreenView.stats);
  });
}
