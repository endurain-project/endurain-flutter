import 'package:endurain/features/activity/services/health_heart_rate_policy.dart';
import 'package:endurain/shared/state/safe_notifier.dart';
import 'package:endurain/shared/state/saved_setting.dart';

/// Route-owned controller of the switch for heart rate from Apple Health.
class HealthHeartRateSettingsController extends SafeNotifier {
  HealthHeartRateSettingsController({required this._policy});

  final HealthHeartRatePolicy _policy;

  late final SavedSetting<bool> _enabled = SavedSetting(
    initial: false,
    read: _policy.isEnabled,
    write: _policy.setEnabled,
    onChanged: notify,
  );
  bool _isAvailable = false;

  /// Whether this device can use it; false until [load] has finished.
  bool get isAvailable => _isAvailable;

  bool get enabled => _enabled.value;

  Future<void> load() async {
    await _enabled.load();
    _isAvailable = await _policy.isAvailable();
    notify();
  }

  Future<void> setEnabled(bool enabled) => _enabled.save(enabled);
}
