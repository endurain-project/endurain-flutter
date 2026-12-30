import 'dart:async';

import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/utils/serial_task_queue.dart';
import 'package:endurain/features/activity/services/activity_upload_queue.dart';
import 'package:endurain/features/health/models/health_authorization_status.dart';
import 'package:endurain/features/health/models/health_import_range.dart';
import 'package:endurain/features/health/repositories/health_import_repository.dart';
import 'package:endurain/features/health/repositories/health_metric_settings_repository.dart';
import 'package:endurain/features/health/repositories/health_sync_settings_repository.dart';
import 'package:endurain/features/health/services/health_background_sync_adapter.dart';
import 'package:endurain/features/health/services/health_metric_import_service.dart';
import 'package:endurain/features/health/services/health_platform_adapter.dart';
import 'package:endurain/features/health/services/health_sync_service.dart';

/// How far before the last successful sync a pass without a usable changes
/// token looks again.
///
/// Wearables can sync a workout into Health hours or days after it ended, so
/// the last-sync time alone would skip late arrivals.
const Duration _incrementalOverlap = Duration(hours: 48);

/// What one pass over workouts and daily health data did. A part has no result
/// when it threw, or does not apply: switched off, signed out, or not allowed
/// to read. One that threw did apply.
typedef _Passes = ({
  ({int imported, int failed, DateTime? heldUntil})? workouts,
  bool? dailyData,
  bool workoutsApply,
  bool dailyDataApplies,
  Object? error,
  StackTrace? stackTrace,
});

/// Imports new health workouts and daily health data without the user asking:
/// when the app returns to the foreground and, where the platform allows, in
/// the background (WorkManager on Android, HealthKit background delivery on
/// iOS).
///
/// Each has a per-profile setting of its own; a pass does what is on, and one
/// failing does not keep the other from running. Daily health data is imported
/// by [HealthMetricImportService.importRecent]. The rest of this service is
/// about workouts: each pass reads only the workouts
/// added or changed since the previous pass, through the platform's changes
/// token. Without a usable token (the first pass, or one Health Connect
/// expired) it reads the window since the last sync, with an overlap, and
/// takes a new token. Passes never reach further back than the default
/// import range.
///
/// A pass that holds workouts back for a late route (iOS) has them read again
/// when the first hold ends: by a timer while this engine runs, and by a
/// background recheck the platform runs when background import is on.
class HealthAutoSyncService {
  HealthAutoSyncService({
    required this._syncService,
    required this._adapter,
    required this._background,
    required this._settings,
    required this._importRepository,
    required this._dailyImport,
    required this._dailySettings,
    required this._uploadQueue,
    required this._diagnostics,
    required this._healthSyncEnabled,
    required this._activeConnectionProfile,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final HealthSyncService _syncService;
  final HealthPlatformAdapter _adapter;
  final HealthBackgroundSyncAdapter _background;
  final HealthSyncSettingsRepository _settings;
  final HealthImportRepository _importRepository;
  final HealthMetricImportService _dailyImport;
  final HealthMetricSettingsRepository _dailySettings;
  final ActivityUploadQueue _uploadQueue;
  final DiagnosticsRecorder _diagnostics;
  final bool _healthSyncEnabled;
  final Future<ConnectionProfile?> Function() _activeConnectionProfile;
  final DateTime Function() _now;
  final SerialTaskQueue _queue = SerialTaskQueue();
  Timer? _recheckTimer;
  bool _disposed = false;

  /// Whether the active profile has automatic import turned on.
  Future<bool> isEnabled() async {
    final profile = await _activeConnectionProfile();
    if (profile == null) return false;
    return _settings.isAutoSyncEnabled(profile.id);
  }

  /// Whether the active profile has automatic import of daily health data
  /// turned on.
  Future<bool> isDailyDataEnabled() async {
    final profile = await _activeConnectionProfile();
    if (profile == null) return false;
    return _dailySettings.isAutoImportEnabled(profile.id);
  }

  /// Turns automatic import of workouts on or off for the active profile.
  ///
  /// Turning it on asks for the Health Connect background permission where
  /// it is needed; the background trigger is only scheduled when it is held.
  /// Without it, workouts still import when the app returns to the
  /// foreground.
  Future<void> setEnabled(bool enabled) async {
    await _setEnabled(enabled, _settings.setAutoSyncEnabled);
    if (!enabled) _cancelRecheck();
  }

  /// Like [setEnabled], for daily health data.
  Future<void> setDailyDataEnabled(bool enabled) =>
      _setEnabled(enabled, _dailySettings.setAutoImportEnabled);

  Future<void> _setEnabled(
    bool enabled,
    Future<void> Function(String profileId, bool enabled) save,
  ) {
    return _queue.run(() async {
      final profile = await _activeConnectionProfile();
      if (profile == null) {
        throw const AppException(AppErrorCode.notAuthenticated);
      }
      final canSchedule =
          enabled && await _adapter.requestBackgroundReadAccess();
      await save(profile.id, enabled);
      final workouts = await _settings.isAutoSyncEnabled(profile.id);
      final dailyData = await _dailySettings.isAutoImportEnabled(profile.id);
      final isAllowed =
          canSchedule || !enabled && await _isLeftOn(workouts || dailyData);
      await _schedule(
        workouts: workouts && isAllowed,
        dailyData: dailyData && isAllowed,
      );
    });
  }

  /// Whether the background trigger stays for the import that is still on after
  /// the other was turned off. That one is off whatever comes of this, so
  /// access that cannot be read only stops the trigger until the next pass.
  Future<bool> _isLeftOn(bool isOtherOn) async {
    if (!isOtherOn) return false;
    try {
      return await _adapter.hasBackgroundReadAccess();
    } catch (error) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.healthBackgroundScheduleFailed,
        details: diagnosticErrorDetails(error),
      );
      return false;
    }
  }

  /// Forgets what health sync stored on this device, for every profile: the
  /// imported-workout records, the auto-sync, connected and changes-token
  /// settings, and everything about daily health data. Also cancels the
  /// background trigger.
  ///
  /// Called after sign-out. Runs behind any automatic pass in progress, so a
  /// pass cannot store an import after the delete.
  Future<void> deleteLocalData() {
    return _queue.run(() async {
      await _importRepository.deleteAll();
      await _schedule(workouts: false, dailyData: false);
      _cancelRecheck();
      await _dailyImport.deleteLocalData();
      // Last, so storage that cannot be read does not keep the imports.
      await _settings.clearAll();
    });
  }

  /// Runs one pass when the app returns to the foreground (and when a held
  /// workout's hold ends), and brings the background trigger in line with
  /// the setting, the health authorization and the background permission,
  /// which may all have changed meanwhile.
  ///
  /// Returns what happened to workouts, or `null` when their automatic import
  /// is off, nobody is signed in, or health access is not granted. Throws what
  /// failed, after both parts of the pass had their turn.
  Future<({int imported, int failed})?> syncOnResume() {
    if (!_healthSyncEnabled) return Future.value(null);
    return _queue.run(() async {
      final passes = await _runPasses();
      final inBackground =
          (passes.workoutsApply || passes.dailyDataApplies) &&
          await _adapter.hasBackgroundReadAccess();
      await _schedule(
        workouts: passes.workoutsApply && inBackground,
        dailyData: passes.dailyDataApplies && inBackground,
      );
      final workouts = passes.workouts;
      await _recheckAt(
        workouts?.heldUntil,
        inBackground: workouts != null && inBackground,
      );
      if (passes.error case final error?) {
        Error.throwWithStackTrace(error, passes.stackTrace!);
      }
      return workouts == null
          ? null
          : (imported: workouts.imported, failed: workouts.failed);
    });
  }

  /// Runs one pass for the background trigger and waits for the uploads it
  /// queued, so the platform keeps the app running until they finish.
  ///
  /// Returns whether the pass ran without failures. A pass with nothing to
  /// do (automatic import off, signed out, access gone) turns the background
  /// trigger off; [syncOnResume] turns it back on when it applies again.
  /// Failures are recorded, never thrown: the platform only needs to know
  /// that the run is over.
  Future<bool> syncInBackground() async {
    try {
      final passes = await _queue.run(() async {
        if (!_healthSyncEnabled || !await _adapter.hasBackgroundReadAccess()) {
          await _schedule(workouts: false, dailyData: false);
          await _recheckAt(null, inBackground: false);
          return null;
        }
        final passes = await _runPasses();
        if (!passes.workoutsApply && !passes.dailyDataApplies) {
          await _schedule(workouts: false, dailyData: false);
        }
        await _recheckAt(
          passes.workouts?.heldUntil,
          inBackground: passes.workouts != null,
        );
        return passes;
      });
      if (passes == null) return true;
      if ((passes.workouts?.imported ?? 0) > 0) await _uploadQueue.drain();
      if (passes.error case final error?) {
        Error.throwWithStackTrace(error, passes.stackTrace!);
      }
      return (passes.workouts?.failed ?? 0) == 0 && (passes.dailyData ?? true);
    } catch (error) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.healthBackgroundSyncFailed,
        details: diagnosticErrorDetails(error),
      );
      return false;
    }
  }

  /// Runs the pass over workouts, then the one over daily health data.
  Future<_Passes> _runPasses() async {
    ({int imported, int failed, DateTime? heldUntil})? workouts;
    bool? dailyData;
    (Object, StackTrace)? workoutsError;
    (Object, StackTrace)? dailyDataError;
    try {
      workouts = await _pass();
    } catch (error, stackTrace) {
      workoutsError = (error, stackTrace);
    }
    try {
      dailyData = await _dailyImport.importRecent();
    } catch (error, stackTrace) {
      dailyDataError = (error, stackTrace);
    }
    final first = workoutsError ?? dailyDataError;
    return (
      workouts: workouts,
      dailyData: dailyData,
      workoutsApply: workouts != null || workoutsError != null,
      dailyDataApplies: dailyData != null || dailyDataError != null,
      error: first?.$1,
      stackTrace: first?.$2,
    );
  }

  Future<({int imported, int failed, DateTime? heldUntil})?> _pass() async {
    // Re-armed by the caller from this pass's holds.
    _cancelRecheck();
    final profile = await _activeConnectionProfile();
    if (profile == null || !await _settings.isAutoSyncEnabled(profile.id)) {
      return null;
    }
    if (await _syncService.currentAuthorizationStatus() !=
        HealthAuthorizationStatus.granted) {
      return null;
    }

    final storedToken = await _settings.workoutChangesToken(profile.id);
    final changes = storedToken == null
        ? null
        : await _adapter.workoutChangesSince(storedToken);
    final String nextToken;
    final HealthImportBounds? bounds;
    if (changes?.nextToken case final token?) {
      nextToken = token;
      bounds = _boundsFrom(changes!.earliestStart);
    } else {
      // Taken before the window is read, so a workout saved while it is read
      // is reported by the next pass rather than missed.
      nextToken = await _adapter.workoutChangesToken();
      bounds = await _windowSinceLastSync(profile);
    }

    final result = await _syncService.importIncremental(profile, bounds);
    // A failed or held-back workout must be read again by the next pass, so
    // the token stays where it was and the next pass starts from it again.
    if (result.failed == 0 && result.heldUntil == null) {
      await _settings.setWorkoutChangesToken(profile.id, nextToken);
    }
    return result;
  }

  /// The default range from [earliestStart] on, or `null` when nothing
  /// changed.
  HealthImportBounds? _boundsFrom(DateTime? earliestStart) {
    if (earliestStart == null) return null;
    final defaults = HealthImportRange.defaultRange.resolve(_now());
    final start = earliestStart.toUtc();
    return HealthImportBounds(
      startInclusive: start.isAfter(defaults.startInclusive)
          ? start
          : defaults.startInclusive,
      endExclusive: defaults.endExclusive,
    );
  }

  /// The default range, starting [_incrementalOverlap] before the last sync
  /// when that is later.
  Future<HealthImportBounds> _windowSinceLastSync(
    ConnectionProfile profile,
  ) async {
    final defaults = HealthImportRange.defaultRange.resolve(_now());
    final lastSyncAt = await _importRepository.lastSyncAt(profile.id);
    if (lastSyncAt == null) return defaults;
    final start = lastSyncAt.toUtc().subtract(_incrementalOverlap);
    if (!start.isAfter(defaults.startInclusive)) return defaults;
    return HealthImportBounds(
      startInclusive: start,
      endExclusive: defaults.endExclusive,
    );
  }

  /// Arms the recheck of the workouts a pass held back, for [heldUntil], when
  /// the first hold ends: a timer while this engine runs and, when
  /// [inBackground] import is on, the platform's background recheck. Without
  /// held workouts ([heldUntil] `null`) the timer stays off; a background
  /// recheck already asked for still runs, as a pass with nothing to do.
  Future<void> _recheckAt(
    DateTime? heldUntil, {
    required bool inBackground,
  }) async {
    _cancelRecheck();
    if (heldUntil == null || _disposed) return;
    _recheckTimer = Timer(heldUntil.difference(_now()), () {
      _recheckTimer = null;
      unawaited(_recheck());
    });
    if (!inBackground) return;
    try {
      await _background.scheduleRecheck(heldUntil);
    } catch (error) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.healthBackgroundScheduleFailed,
        details: {'recheck': true, ...diagnosticErrorDetails(error)},
      );
    }
  }

  /// The timer's pass. Failures are recorded, like those of a pass on resume.
  Future<void> _recheck() async {
    try {
      await syncOnResume();
    } catch (error) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.healthAutoSyncFailed,
        details: diagnosticErrorDetails(error),
      );
    }
  }

  void _cancelRecheck() {
    _recheckTimer?.cancel();
    _recheckTimer = null;
  }

  /// Cancels the recheck timer; no pass is armed afterwards.
  void dispose() {
    _disposed = true;
    _cancelRecheck();
  }

  /// Sets what the background trigger runs for. A failure (for example a
  /// build without the HealthKit background delivery entitlement) is
  /// recorded and does not fail the caller: the import still runs when the
  /// app returns to the foreground.
  Future<void> _schedule({
    required bool workouts,
    required bool dailyData,
  }) async {
    try {
      await _background.setScheduled(workouts: workouts, dailyData: dailyData);
    } catch (error) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.healthBackgroundScheduleFailed,
        details: {
          'workouts': workouts,
          'daily_data': dailyData,
          ...diagnosticErrorDetails(error),
        },
      );
    }
  }
}
