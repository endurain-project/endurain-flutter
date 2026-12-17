import 'package:endurain/core/services/app_preferences_store.dart';
import 'package:endurain/features/activity/models/split_settings.dart';
import 'package:endurain/features/activity/repositories/audio_announcement_settings_repository.dart';

/// Persists [SplitSettings] in [AppPreferencesStore].
///
/// The split length used to be stored with the audio-announcement settings.
/// The first read with nothing stored here takes the intervals from that
/// value and saves them, so a user keeps the length they had chosen.
class SplitSettingsRepository {
  const SplitSettingsRepository({required AppPreferencesStore preferences})
    : _preferences = preferences;

  static const String _settingsKey = 'split_settings_v1';

  final AppPreferencesStore _preferences;

  Future<SplitSettings> getSettings() async {
    final stored = await _preferences.read(key: _settingsKey);
    if (stored != null) {
      return SplitSettings.fromJsonString(stored);
    }
    final migrated = SplitSettings.fromJsonString(
      await _preferences.read(
        key: AudioAnnouncementSettingsRepository.settingsKey,
      ),
    );
    await setSettings(migrated);
    return migrated;
  }

  Future<void> setSettings(SplitSettings settings) {
    return _preferences.write(
      key: _settingsKey,
      value: settings.toJsonString(),
    );
  }
}
