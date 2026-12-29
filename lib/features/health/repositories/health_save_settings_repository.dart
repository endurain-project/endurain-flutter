import 'package:endurain/core/services/app_preferences_store.dart';

/// The settings of saving recordings to Apple Health or Health Connect.
///
/// Device-wide rather than per profile: the workouts go to this device's
/// Health store whoever is signed in, guests included.
class HealthSaveSettingsRepository {
  const HealthSaveSettingsRepository({required AppPreferencesStore preferences})
    : _preferences = preferences;

  static const String _keyEnabled = 'health_save_enabled';
  static const String _keyAccessRequested = 'health_save_access_requested';

  final AppPreferencesStore _preferences;

  /// Whether recordings are saved to Health. On unless the user turned it
  /// off.
  Future<bool> isEnabled() =>
      _preferences.readBool(key: _keyEnabled, defaultValue: true);

  Future<void> setEnabled(bool enabled) =>
      _preferences.writeBool(key: _keyEnabled, value: enabled);

  /// Whether the app has asked for access to save workouts. It asks once on
  /// its own, when a recording waits to be saved; after that only when the
  /// user turns saving on or taps to allow it.
  Future<bool> isAccessRequested() =>
      _preferences.readBool(key: _keyAccessRequested);

  Future<void> setAccessRequested() =>
      _preferences.writeBool(key: _keyAccessRequested, value: true);
}
