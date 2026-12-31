import 'package:endurain/features/health/services/health_auto_sync_service.dart';

/// In-memory fake [HealthAutoSyncService] for controller and screen tests.
class FakeHealthAutoSyncService implements HealthAutoSyncService {
  bool enabled = false;
  bool dailyDataEnabled = false;

  /// Thrown by [setDailyDataEnabled] when set.
  Object? setDailyDataError;

  /// Whether the choice is kept before [setDailyDataError] is thrown.
  bool savesBeforeError = false;

  @override
  Future<bool> isEnabled() async => enabled;

  @override
  Future<void> setEnabled(bool enabled) async => this.enabled = enabled;

  @override
  Future<bool> isDailyDataEnabled() async => dailyDataEnabled;

  @override
  Future<void> setDailyDataEnabled(bool enabled) async {
    if (setDailyDataError case final error?) {
      if (savesBeforeError) dailyDataEnabled = enabled;
      Error.throwWithStackTrace(error, StackTrace.current);
    }
    dailyDataEnabled = enabled;
  }

  @override
  Future<({int imported, int failed})?> syncOnResume() async => null;

  @override
  Future<bool> syncInBackground() async => true;

  @override
  Future<void> deleteLocalData() async => enabled = dailyDataEnabled = false;

  @override
  void dispose() {}
}
