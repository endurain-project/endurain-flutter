import 'package:endurain/core/services/app_preferences_store.dart';
import 'package:endurain/features/activity/repositories/health_heart_rate_settings_repository.dart';
import 'package:endurain/features/activity/services/health_heart_rate_policy.dart';

import 'fake_preferences_store.dart';

/// Builds a [HealthHeartRatePolicy], by default on a device that has no live
/// heart rate from Apple Health.
HealthHeartRatePolicy createTestHealthHeartRate({
  AppPreferencesStore? preferences,
  Future<bool> Function()? canReadLive,
  bool Function()? isSensorConnected,
}) => HealthHeartRatePolicy(
  settings: HealthHeartRateSettingsRepository(
    preferences: preferences ?? FakePreferencesStore(),
  ),
  canReadLive: canReadLive ?? () async => false,
  isSensorConnected: isSensorConnected ?? () => false,
);
