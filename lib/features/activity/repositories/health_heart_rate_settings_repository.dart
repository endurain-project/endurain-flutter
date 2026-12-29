import 'package:endurain/core/services/app_preferences_store.dart';

/// Persists whether recordings use heart rate from Apple Health, in
/// [AppPreferencesStore].
class HealthHeartRateSettingsRepository {
  const HealthHeartRateSettingsRepository({required this.preferences});

  static const String enabledKey = 'activity_health_heart_rate_enabled';

  final AppPreferencesStore preferences;

  /// The user's choice, or null when they have not made one yet.
  ///
  /// A failed read gives `false`, so a storage problem neither ends another
  /// app's workout nor asks about it again.
  Future<bool?> getChoice() async {
    try {
      return bool.tryParse(await preferences.read(key: enabledKey) ?? '');
    } catch (_) {
      return false;
    }
  }

  Future<void> setEnabled(bool enabled) =>
      preferences.write(key: enabledKey, value: enabled.toString());
}
