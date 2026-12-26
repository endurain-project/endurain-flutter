import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/features/health/models/health_access.dart';
import 'package:endurain/features/health/models/health_data_access_details.dart';
import 'package:endurain/features/health/models/health_data_kind.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/repositories/health_save_settings_repository.dart';
import 'package:endurain/features/health/services/health_access_adapter.dart';
import 'package:endurain/features/health/services/health_platform_adapter.dart';

/// The app's access to Apple Health or Health Connect, for saving recordings
/// and importing workouts together: one request, for everything the app
/// reads and writes, wherever the user is asked.
///
/// Works without a signed-in account: saving goes to this device's Health
/// store. Only the import, which uploads to a server, needs an account.
class HealthAccessService {
  HealthAccessService({
    required this._platform,
    required this._access,
    required this._saveSettings,
    required this._activeConnectionProfile,
    required this._diagnostics,
    required this._healthSyncEnabled,
    Future<void> Function()? onAccessRequested,
  }) : _onAccessRequested = onAccessRequested;

  final HealthPlatformAdapter _platform;
  final HealthAccessAdapter _access;
  final HealthSaveSettingsRepository _saveSettings;
  final Future<ConnectionProfile?> Function() _activeConnectionProfile;
  final DiagnosticsRecorder _diagnostics;
  final bool _healthSyncEnabled;

  /// Runs after every request, so recordings waiting for access are saved
  /// whichever screen asked.
  final Future<void> Function()? _onAccessRequested;

  Future<bool>? _pendingRequest;

  /// Reads what the app may do now, without asking the user anything.
  Future<HealthAccess> load() async {
    if (!_healthSyncEnabled) {
      return const HealthAccess(sdkStatus: HealthSdkStatus.unsupported);
    }
    final sdkStatus = await _platform.getSdkStatus();
    if (sdkStatus != HealthSdkStatus.available) {
      return HealthAccess(sdkStatus: sdkStatus);
    }
    final (grants, needsRequest, profile) = await (
      _access.grants(),
      _access.needsRequest(),
      _activeConnectionProfile(),
    ).wait;
    return HealthAccess(
      sdkStatus: sdkStatus,
      read: grants.read,
      write: grants.write,
      needsRequest: needsRequest,
      importAvailable: profile != null,
    );
  }

  /// Whether recordings may be saved now.
  Future<bool> canSave() async {
    if (!_healthSyncEnabled) return false;
    return (await _access.grants()).write.allowed.contains(
      HealthDataKind.workouts,
    );
  }

  /// Asks the user for everything the app reads and writes, in one request.
  ///
  /// Returns whether what is still missing can only be allowed in the
  /// platform's settings: something the user can use is known not to be
  /// allowed, and the request changed nothing, as when Health Connect no
  /// longer shows its dialog after two denials.
  ///
  /// A call made while a request is showing shares it: closing the platform's
  /// dialog also returns to the app, which may ask on its own.
  ///
  /// Throws [AppException] with [AppErrorCode.healthUnavailable] when the
  /// health platform cannot be reached.
  Future<bool> requestAccess() =>
      _pendingRequest ??= _request().whenComplete(() => _pendingRequest = null);

  Future<bool> _request() async {
    if (!_healthSyncEnabled) return false;
    final before = await load();
    try {
      await _access.request();
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(AppErrorCode.healthUnavailable, cause: e);
    }
    // Only now: once this is set, saves without access are dropped.
    try {
      await _saveSettings.setAccessRequested();
    } catch (_) {
      // The request went through; without the flag the app may ask again.
    }
    final after = await load();
    _diagnostics.recordBreadcrumbSync(
      DiagnosticsEvents.healthAuthRequested,
      details: {'missing': after.hasMissingAccess},
    );
    await _onAccessRequested?.call();
    return after.hasMissingAccess &&
        _sameGrants(before.read, after.read) &&
        _sameGrants(before.write, after.write);
  }

  /// Whether Health Connect lets the app read past data, without asking the
  /// user anything.
  Future<bool> hasHistoryAccess() async =>
      _healthSyncEnabled && await _platform.hasHistoryAccess();

  /// Asks for access to past data in Health Connect. It is not part of
  /// [requestAccess]: only an import of older workouts needs it.
  ///
  /// Returns whether it is allowed. Throws like
  /// [HealthPlatformAdapter.requestHistoryAccess].
  Future<bool> requestHistoryAccess() async =>
      _healthSyncEnabled && await _platform.requestHistoryAccess();

  /// Opens the store page of Health Connect on Android.
  Future<void> installHealthConnect() async {
    if (!_healthSyncEnabled) return;
    await _platform.installHealthConnect();
  }

  static bool _sameGrants(
    HealthDataAccessDetails a,
    HealthDataAccessDetails b,
  ) => a.allowed.length == b.allowed.length && a.allowed.containsAll(b.allowed);
}
