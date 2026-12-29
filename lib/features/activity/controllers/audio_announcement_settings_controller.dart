import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/audio_announcement_config.dart';
import 'package:endurain/features/activity/models/audio_announcement_settings.dart';
import 'package:endurain/features/activity/repositories/audio_announcement_settings_repository.dart';
import 'package:endurain/features/activity/services/audio_announcement_preview_adapter.dart';
import 'package:endurain/shared/state/safe_notifier.dart';
import 'package:endurain/shared/state/saved_setting.dart';

/// App-lifetime controller for the audio-announcement preferences.
///
/// Mirrors `MeasurementSystemController`: owned by the composition root so the
/// settings screen and the active-recording wiring (which reads the settings
/// for the selected activity type at recording start) always observe the same
/// value.
class AudioAnnouncementSettingsController extends SafeNotifier {
  AudioAnnouncementSettingsController({
    required AudioAnnouncementSettingsRepository repository,
    AudioAnnouncementPreviewAdapter previewAdapter =
        const UnsupportedAudioAnnouncementPreviewAdapter(),
  }) : _repository = repository,
       _previewAdapter = previewAdapter;

  final AudioAnnouncementSettingsRepository _repository;
  final AudioAnnouncementPreviewAdapter _previewAdapter;

  late final SavedSetting<AudioAnnouncementSettings> _settings = SavedSetting(
    initial: AudioAnnouncementSettings.defaults(),
    read: _repository.getSettings,
    write: _repository.setSettings,
    onChanged: notify,
  );

  AudioAnnouncementSettings get settings => _settings.value;

  /// Loads the persisted preference. On any read error the app falls back to
  /// [AudioAnnouncementSettings.defaults].
  Future<void> load() async {
    await _settings.load();
    notify();
  }

  Future<void> setMasterEnabled(bool enabled) async {
    if (settings.masterEnabled == enabled) {
      return;
    }
    await _settings.save(settings.copyWith(masterEnabled: enabled));
  }

  Future<void> setDuckOtherAudio(bool duck) async {
    if (settings.duckOtherAudio == duck) {
      return;
    }
    await _settings.save(settings.copyWith(duckOtherAudio: duck));
  }

  Future<void> setEnabledFor(ActivityType type, bool enabled) async {
    if (settings.enabledFor(type) == enabled) {
      return;
    }
    await _settings.save(settings.withEnabled(type, enabled));
  }

  /// Speaks one sample announcement built from [config].
  ///
  /// Returns `false` when the platform rejected the request, which is the only
  /// signal the user gets that announcements will not be audible: every native
  /// speech failure is otherwise swallowed so it can never fail a recording.
  Future<bool> speakPreview(AudioAnnouncementConfig config) async {
    try {
      await _previewAdapter.speakPreview(config);
      return true;
    } catch (_) {
      return false;
    }
  }
}
