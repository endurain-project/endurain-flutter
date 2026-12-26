import 'package:endurain/features/activity/repositories/start_countdown_settings_repository.dart';
import 'package:endurain/shared/state/safe_notifier.dart';
import 'package:endurain/shared/state/saved_setting.dart';

/// Route-owned state for the start-countdown settings screen.
///
/// The preference is read fresh each time Start is tapped, so this controller
/// only lives as long as the settings screen. Each setting is a
/// [SavedSetting]: a change shows at once, and its setter throws when it
/// could not be saved.
class StartCountdownSettingsController extends SafeNotifier {
  StartCountdownSettingsController({
    required StartCountdownSettingsRepository repository,
  }) : _repository = repository;

  final StartCountdownSettingsRepository _repository;

  late final SavedSetting<bool> _enabled = SavedSetting(
    initial: StartCountdownSettingsRepository.defaultEnabled,
    read: _repository.isEnabled,
    write: _repository.setEnabled,
    onChanged: notify,
  );
  late final SavedSetting<int> _seconds = SavedSetting(
    initial: StartCountdownSettingsRepository.defaultSeconds,
    read: _repository.getSeconds,
    write: _repository.setSeconds,
    onChanged: notify,
  );
  late final SavedSetting<bool> _voiceEnabled = SavedSetting(
    initial: StartCountdownSettingsRepository.defaultVoiceEnabled,
    read: _repository.isVoiceEnabled,
    write: _repository.setVoiceEnabled,
    onChanged: notify,
  );
  bool _isLoaded = false;

  bool get enabled => _enabled.value;
  int get seconds => _seconds.value;
  bool get voiceEnabled => _voiceEnabled.value;
  bool get isLoaded => _isLoaded;

  Future<void> load() async {
    await Future.wait([_enabled.load(), _seconds.load(), _voiceEnabled.load()]);
    _isLoaded = true;
    notify();
  }

  Future<void> setEnabled(bool enabled) => _enabled.save(enabled);

  Future<void> setSeconds(int seconds) =>
      _seconds.save(StartCountdownSettingsRepository.clampSeconds(seconds));

  Future<void> setVoiceEnabled(bool enabled) => _voiceEnabled.save(enabled);
}
