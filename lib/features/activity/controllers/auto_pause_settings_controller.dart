import 'package:endurain/features/activity/repositories/auto_pause_settings_repository.dart';
import 'package:endurain/shared/state/safe_notifier.dart';
import 'package:endurain/shared/state/saved_setting.dart';

/// Route-owned controller for the auto-pause settings screen.
///
/// Auto-pause only affects the *next* recording (the active config is
/// snapshotted onto the session at start), so unlike the app-lifetime
/// `MeasurementSystemController`-style controllers, this one only needs to
/// exist for the lifetime of the settings screen.
class AutoPauseSettingsController extends SafeNotifier {
  AutoPauseSettingsController({
    required AutoPauseSettingsRepository repository,
    required Future<void> Function() onSaved,
  }) : _repository = repository,
       _onSaved = onSaved;

  final AutoPauseSettingsRepository _repository;

  /// Runs after a setting is saved, so the watch apps get the new choice.
  final Future<void> Function() _onSaved;

  late final SavedSetting<bool> _enabled = SavedSetting(
    initial: AutoPauseSettingsRepository.defaultEnabled,
    read: _repository.isEnabled,
    write: _repository.setEnabled,
    onChanged: notify,
  );
  late final SavedSetting<int> _delaySeconds = SavedSetting(
    initial: AutoPauseSettingsRepository.defaultDelaySeconds,
    read: _repository.getDelaySeconds,
    write: _repository.setDelaySeconds,
    onChanged: notify,
  );
  bool _isLoaded = false;

  bool get enabled => _enabled.value;
  int get delaySeconds => _delaySeconds.value;
  bool get isLoaded => _isLoaded;

  Future<void> load() async {
    await Future.wait([_enabled.load(), _delaySeconds.load()]);
    _isLoaded = true;
    notify();
  }

  Future<void> setEnabled(bool enabled) async {
    if (await _enabled.save(enabled)) {
      await _onSaved();
    }
  }

  Future<void> setDelaySeconds(int seconds) async {
    final clamped = AutoPauseSettingsRepository.clampDelaySeconds(seconds);
    if (await _delaySeconds.save(clamped)) {
      await _onSaved();
    }
  }
}
