import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/health/controllers/health_access_controller.dart';
import 'package:endurain/features/health/models/health_access.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/repositories/health_save_settings_repository.dart';
import 'package:endurain/features/health/services/health_access_service.dart';
import 'package:endurain/features/health/services/health_save_queue.dart';

import '../../../helpers/fake_health_workout_save_adapter.dart';
import '../../../helpers/fake_preferences_store.dart';
import 'fake_health_save_store.dart';

/// In-memory fake [HealthAccessService] for controller and screen tests.
class FakeHealthAccessService implements HealthAccessService {
  FakeHealthAccessService({
    this.access = const HealthAccess(sdkStatus: HealthSdkStatus.available),
  });

  /// Returned by [load].
  HealthAccess access;

  /// Returned by [requestAccess]: whether what is missing can only be
  /// allowed in the platform's settings.
  bool settingsNeeded = false;

  /// What [access] becomes once [requestAccess] runs, when set.
  HealthAccess? accessAfterRequest;

  /// Returned by [hasHistoryAccess].
  bool historyAccess = false;

  /// What [requestHistoryAccess] grants.
  bool historyAccessOnRequest = false;

  /// Runs while [requestHistoryAccess] is showing, when set.
  Future<void> Function()? duringHistoryRequest;

  /// Thrown by the next call when set.
  AppException? nextError;

  int loadCount = 0;
  int requestCount = 0;
  int installCount = 0;

  @override
  Future<HealthAccess> load() async {
    _maybeThrow();
    loadCount++;
    return access;
  }

  @override
  Future<bool> requestAccess() async {
    _maybeThrow();
    requestCount++;
    if (accessAfterRequest case final after?) access = after;
    return settingsNeeded;
  }

  @override
  Future<bool> canSave() async => access.canSave;

  @override
  Future<bool> hasHistoryAccess() async {
    _maybeThrow();
    return historyAccess;
  }

  @override
  Future<bool> requestHistoryAccess() async {
    _maybeThrow();
    await duringHistoryRequest?.call();
    return historyAccess = historyAccessOnRequest;
  }

  @override
  Future<void> installHealthConnect() async {
    _maybeThrow();
    installCount++;
  }

  void _maybeThrow() {
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
  }
}

/// A [HealthAccessController] over [service], with an in-memory save queue,
/// for widget tests.
HealthAccessController healthAccessControllerFor(
  FakeHealthAccessService service, {
  HealthSaveSettingsRepository? saveSettings,
}) {
  final settings =
      saveSettings ??
      HealthSaveSettingsRepository(preferences: FakePreferencesStore());
  return HealthAccessController(
    service: service,
    saveSettings: settings,
    saveQueue: HealthSaveQueue(
      store: FakeHealthSaveStore(),
      settings: settings,
      adapter: FakeHealthWorkoutSaveAdapter(),
      requestAccess: () async {},
      canSave: () async => false,
      isAppOnScreen: () => true,
      localActivities: LocalActivityRepository(
        supportDirectoryProvider: () async => throw UnimplementedError(),
      ),
    ),
  );
}
