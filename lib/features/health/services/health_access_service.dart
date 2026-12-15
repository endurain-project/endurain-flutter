import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/features/health/models/health_access.dart';
import 'package:endurain/features/health/models/health_authorization_status.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/repositories/health_sync_settings_repository.dart';
import 'package:endurain/features/health/services/health_platform_adapter.dart';
import 'package:endurain/features/health/services/health_workout_save_adapter.dart';

/// The app's access to Apple Health or Health Connect, for saving recordings
/// and importing workouts together.
///
/// Works without a signed-in account: saving goes to this device's Health
/// store. Only the import, which uploads to a server, is tied to an account.
class HealthAccessService {
  HealthAccessService({
    required this._adapter,
    required this._saveAdapter,
    required this._syncSettings,
    required this._activeConnectionProfile,
    required this._diagnostics,
    required this._healthSyncEnabled,
  });

  final HealthPlatformAdapter _adapter;
  final HealthWorkoutSaveAdapter _saveAdapter;
  final HealthSyncSettingsRepository _syncSettings;
  final Future<ConnectionProfile?> Function() _activeConnectionProfile;
  final DiagnosticsRecorder _diagnostics;
  final bool _healthSyncEnabled;

  /// Reads what the app may do now, without asking the user anything.
  Future<HealthAccess> load() async {
    if (!_healthSyncEnabled) {
      return const HealthAccess(sdkStatus: HealthSdkStatus.unsupported);
    }
    final sdkStatus = await _adapter.getSdkStatus();
    if (sdkStatus != HealthSdkStatus.available) {
      return HealthAccess(sdkStatus: sdkStatus);
    }
    final (canSave, readDetails, needsRequest) = await (
      _saveAdapter.hasWriteAccess(),
      _adapter.getAccessDetails(),
      _adapter.needsAccessRequest(),
    ).wait;
    return HealthAccess(
      sdkStatus: sdkStatus,
      canSave: canSave,
      readDetails: readDetails,
      needsRequest: needsRequest,
    );
  }

  /// Asks the user for everything the app uses, in one request, and returns
  /// the import's read status.
  ///
  /// HealthKit never tells whether reading was allowed, so a granted request
  /// marks the signed-in account connected: the import then treats an
  /// undetermined read status as granted.
  ///
  /// Throws [AppException] with [AppErrorCode.healthPermissionDenied] on a
  /// hard denial.
  Future<HealthAuthorizationStatus> requestAccess() async {
    if (!_healthSyncEnabled) return HealthAuthorizationStatus.denied;
    final profile = await _activeConnectionProfile();
    try {
      final result = await _adapter.requestAuthorization();
      if (profile != null && result == HealthAuthorizationStatus.granted) {
        await _syncSettings.setConnected(profile.id, true);
      }
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.healthAuthRequested,
        details: {'result': result.name},
      );
      return result;
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(AppErrorCode.healthPermissionDenied, cause: e);
    }
  }

  /// Opens the store page of Health Connect on Android.
  Future<void> installHealthConnect() async {
    if (!_healthSyncEnabled) return;
    await _adapter.installHealthConnect();
  }
}
