import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health/models/health_access.dart';
import 'package:endurain/features/health/repositories/health_save_settings_repository.dart';
import 'package:endurain/features/health/services/health_access_service.dart';
import 'package:endurain/features/health/services/health_save_queue.dart';
import 'package:endurain/shared/state/safe_notifier.dart';

/// Route-owned controller of the Health access screen and the Health row of
/// the device access screen: the save switch and the app's access to Apple
/// Health or Health Connect.
class HealthAccessController extends SafeNotifier {
  HealthAccessController({
    required HealthAccessService service,
    required HealthSaveSettingsRepository saveSettings,
    required HealthSaveQueue saveQueue,
  }) : _service = service,
       _saveSettings = saveSettings,
       _saveQueue = saveQueue;

  final HealthAccessService _service;
  final HealthSaveSettingsRepository _saveSettings;
  final HealthSaveQueue _saveQueue;

  HealthAccess? _access;
  bool _saveEnabled = true;
  bool _isRequesting = false;
  AppException? _error;

  /// What the app may do, or null before the first [load].
  HealthAccess? get access => _access;

  /// Whether recordings are saved to Health.
  bool get saveEnabled => _saveEnabled;

  /// Whether the access request is showing.
  bool get isRequesting => _isRequesting;
  AppException? get error => _error;

  Future<void> load() async {
    _error = null;
    notify();
    try {
      _saveEnabled = await _saveSettings.isEnabled();
    } catch (_) {
      // Keep the default on a read failure.
    }
    await _reloadAccess();
    notify();
  }

  /// Turns saving on, asking for access when a request can still ask for it,
  /// or off, dropping the saves still pending.
  Future<void> setSaveEnabled(bool enabled) async {
    if (_saveEnabled == enabled) return;
    final previous = _saveEnabled;
    _saveEnabled = enabled;
    notify();
    try {
      await _saveSettings.setEnabled(enabled);
    } catch (_) {
      if (_saveEnabled == enabled) {
        _saveEnabled = previous;
        notify();
      }
      return;
    }
    final access = _access;
    if (!enabled) {
      await _saveQueue.drain();
    } else if (access != null && !access.canSave && access.needsRequest) {
      await requestAccess();
    }
  }

  /// Asks for everything the app uses, then saves the recordings waiting for
  /// access.
  Future<void> requestAccess() async {
    if (_isRequesting) return;
    _isRequesting = true;
    _error = null;
    notify();
    try {
      await _saveSettings.setAccessRequested();
    } catch (_) {
      // Asking still goes ahead; the flag only stops the automatic prompt.
    }
    try {
      await _service.requestAccess();
    } catch (error) {
      _error = _asAppException(error);
    }
    await _reloadAccess();
    _isRequesting = false;
    notify();
    await _saveQueue.drain();
  }

  /// Opens the store page of Health Connect, then loads the access again.
  Future<void> installHealthConnect() async {
    try {
      await _service.installHealthConnect();
    } catch (error) {
      _error = _asAppException(error);
      notify();
      return;
    }
    await load();
  }

  Future<void> _reloadAccess() async {
    try {
      _access = await _service.load();
    } catch (error) {
      _error = _asAppException(error);
    }
  }

  AppException _asAppException(Object error) => error is AppException
      ? error
      : AppException(AppErrorCode.healthUnavailable, cause: error);
}
