import 'package:endurain/features/activity/repositories/health_heart_rate_settings_repository.dart';

/// Decides whether a recording reads heart rate from Apple Health.
///
/// iOS only hands it to an app that runs a workout session, and ends the
/// workout of any other app when one starts. A recording therefore only does
/// it when the user agreed, and when it would add something: a connected
/// Bluetooth sensor already gives the heart rate.
class HealthHeartRatePolicy {
  const HealthHeartRatePolicy({
    required this._settings,
    required this._canReadLive,
    required this._isSensorConnected,
  });

  final HealthHeartRateSettingsRepository _settings;

  /// Whether this device can read live heart rate from Apple Health: an iPhone
  /// with iOS 26 or later, where Endurain may save workouts.
  final Future<bool> Function() _canReadLive;

  /// Whether a Bluetooth heart rate sensor is connected.
  final bool Function() _isSensorConnected;

  /// Whether the choice means anything on this device.
  Future<bool> isAvailable() async {
    try {
      return await _canReadLive();
    } catch (_) {
      // Without an answer from Health there is no heart rate from it either.
      return false;
    }
  }

  /// Whether the next recording could use it, but the user never decided.
  Future<bool> needsChoice() async =>
      !_isSensorConnected() &&
      await _settings.getChoice() == null &&
      await isAvailable();

  /// Whether a recording starting now uses it.
  Future<bool> isUsed() async =>
      !_isSensorConnected() &&
      (await _settings.getChoice() ?? false) &&
      await isAvailable();

  Future<bool> isEnabled() async => await _settings.getChoice() ?? false;

  Future<void> setEnabled(bool enabled) => _settings.setEnabled(enabled);
}
