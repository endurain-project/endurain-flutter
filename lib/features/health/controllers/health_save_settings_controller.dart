import 'package:endurain/features/health/repositories/health_save_settings_repository.dart';
import 'package:endurain/features/health/services/health_save_queue.dart';
import 'package:endurain/features/health/services/health_workout_save_adapter.dart';
import 'package:endurain/shared/state/safe_notifier.dart';

/// Route-owned controller of the Save to Health settings screen.
class HealthSaveSettingsController extends SafeNotifier {
  HealthSaveSettingsController({
    required HealthSaveSettingsRepository settings,
    required HealthWorkoutSaveAdapter adapter,
    required HealthSaveQueue queue,
  }) : _settings = settings,
       _adapter = adapter,
       _queue = queue;

  final HealthSaveSettingsRepository _settings;
  final HealthWorkoutSaveAdapter _adapter;
  final HealthSaveQueue _queue;

  bool _enabled = true;
  bool _hasAccess = false;
  bool _isLoaded = false;
  bool _isRequesting = false;

  bool get enabled => _enabled;

  /// Whether the app may save workouts to Health.
  bool get hasAccess => _hasAccess;
  bool get isLoaded => _isLoaded;

  /// Whether an access request is showing.
  bool get isRequesting => _isRequesting;

  Future<void> load() async {
    try {
      _enabled = await _settings.isEnabled();
    } catch (_) {
      // Keep the default on a read failure.
    }
    _hasAccess = await _adapter.hasWriteAccess();
    _isLoaded = true;
    notify();
  }

  /// Turns saving on, asking for access when it is missing, or off, dropping
  /// the saves still pending.
  Future<void> setEnabled(bool enabled) async {
    if (_enabled == enabled) return;
    final previous = _enabled;
    _enabled = enabled;
    notify();
    try {
      await _settings.setEnabled(enabled);
    } catch (_) {
      if (_enabled == enabled) {
        _enabled = previous;
        notify();
      }
      return;
    }
    if (!enabled) {
      await _queue.drain();
    } else if (!_hasAccess) {
      await allowAccess();
    }
  }

  /// Asks for access to save workouts, then saves what is pending.
  Future<void> allowAccess() async {
    if (_isRequesting) return;
    _isRequesting = true;
    notify();
    try {
      await _settings.setAccessRequested();
    } catch (_) {
      // Asking still goes ahead; the flag only stops the automatic prompt.
    }
    _hasAccess = await _adapter.requestWriteAccess();
    _isRequesting = false;
    notify();
    await _queue.drain();
  }
}
