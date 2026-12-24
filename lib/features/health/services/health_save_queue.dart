import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/activity_file_format.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/utils/retry_backoff.dart';
import 'package:endurain/core/utils/single_flight.dart';
import 'package:endurain/core/utils/tcx_document_parser.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/gpx_route_parser.dart';
import 'package:endurain/features/health/models/health_pending_save.dart';
import 'package:endurain/features/health/models/health_workout_save.dart';
import 'package:endurain/features/health/repositories/health_save_settings_repository.dart';
import 'package:endurain/features/health/repositories/health_save_store.dart';
import 'package:endurain/features/health/services/health_workout_save_adapter.dart';
import 'package:endurain/features/health/services/health_workout_save_builder.dart';

/// Saves the recordings made in Endurain to Apple Health or Health Connect.
///
/// A finished recording is queued in a durable store and saved by a later
/// [drain], so a save that cannot run now (Health busy, the phone locked) is
/// retried with a growing wait, up to `maxAttempts` attempts. While a save is
/// pending its activity file stays on the device ([isPending]).
///
/// Access is asked for once, when a save is waiting and the app is on screen
/// ([drainAskingForAccess]). Saves wait while it was never asked for, and are
/// dropped once it was refused, saving is turned off or the device has no
/// Health store.
class HealthSaveQueue {
  HealthSaveQueue({
    required HealthSaveStore store,
    required HealthSaveSettingsRepository settings,
    required HealthWorkoutSaveAdapter adapter,
    required Future<void> Function() requestAccess,
    required Future<bool> Function() canSave,
    required bool Function() isAppOnScreen,
    required LocalActivityRepository localActivities,
    GpxRouteParser parser = const GpxRouteParser(),
    HealthWorkoutSaveBuilder builder = const HealthWorkoutSaveBuilder(),
    RetryBackoff backoff = const RetryBackoff(),
    int maxAttempts = 8,
    Future<void> Function()? onSavesSettled,
    DiagnosticsRecorder? diagnostics,
    DateTime Function()? now,
  }) : _store = store,
       _settings = settings,
       _adapter = adapter,
       _requestAccess = requestAccess,
       _canSave = canSave,
       _isAppOnScreen = isAppOnScreen,
       _localActivities = localActivities,
       _parser = parser,
       _builder = builder,
       _backoff = backoff,
       _maxAttempts = maxAttempts,
       _onSavesSettled = onSavesSettled,
       _diagnostics = diagnostics ?? const NoopDiagnosticsRecorder(),
       _now = now ?? DateTime.now;

  final HealthSaveStore _store;
  final HealthSaveSettingsRepository _settings;
  final HealthWorkoutSaveAdapter _adapter;

  /// The app's one Health access request, which also covers saving.
  final Future<void> Function() _requestAccess;

  /// Whether the app may save workouts, which is all a save needs.
  final Future<bool> Function() _canSave;

  /// Whether the user has the app open, so an access request can show.
  final bool Function() _isAppOnScreen;
  final LocalActivityRepository _localActivities;
  final GpxRouteParser _parser;
  final HealthWorkoutSaveBuilder _builder;
  final RetryBackoff _backoff;
  final int _maxAttempts;

  /// Runs after a pass that settled saves (saved or dropped them), so the
  /// upload queue can delete the activity files it kept for them.
  final Future<void> Function()? _onSavesSettled;
  final DiagnosticsRecorder _diagnostics;
  final DateTime Function() _now;

  late final SingleFlight<void> _flight = SingleFlight(pass: _pass);

  /// Queues [record] for saving while saving is on. Never throws: the
  /// recording is stored whether or not it can be queued.
  Future<void> enqueue(LocalActivityRecord record) async {
    try {
      if (!await _settings.isEnabled() || await _hasNoHealthStore()) return;
      await _store.add(record.id);
    } catch (error) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.healthSaveQueueFailed,
        details: diagnosticErrorDetails(error),
      );
    }
  }

  /// Whether a save of the recording [activityId] is pending, so its activity
  /// file is still needed.
  Future<bool> isPending(String activityId) => _store.contains(activityId);

  /// Saves the pending recordings without asking for access. Never throws.
  Future<void> drain() => _flight.run();

  /// Saves the pending recordings, asking for access first when it was never
  /// asked for and the app is on screen. Never throws.
  Future<void> drainAskingForAccess() async {
    try {
      if (_isAppOnScreen() &&
          await _settings.isEnabled() &&
          !await _settings.isAccessRequested() &&
          (await _store.list()).isNotEmpty &&
          !await _hasNoHealthStore()) {
        await _requestAccess();
      }
    } catch (error) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.healthSaveQueueFailed,
        details: diagnosticErrorDetails(error),
      );
    }
    return drain();
  }

  /// Drops every pending save.
  Future<void> clear() => _store.deleteAll();

  Future<void> _pass() async {
    try {
      final pending = await _store.list();
      if (pending.isEmpty) return;
      if (!await _settings.isEnabled() || await _hasNoHealthStore()) {
        await _dropAll();
        return;
      }
      // Read before the access: a request that completes in between would
      // otherwise make the access read before it look refused.
      final accessRequested = await _settings.isAccessRequested();
      if (!await _canSave()) {
        if (accessRequested) await _dropAll();
        return;
      }
      var settled = false;
      for (final save in pending) {
        if (save.nextAttemptAt?.isAfter(_now()) ?? false) continue;
        settled = await _attempt(save) || settled;
      }
      if (settled) await _onSavesSettled?.call();
    } catch (error) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.healthSaveQueueFailed,
        details: diagnosticErrorDetails(error),
      );
    }
  }

  /// Whether this device is known to have no Health store. False when that
  /// cannot be told, so no save is lost to a failed check.
  Future<bool> _hasNoHealthStore() async {
    try {
      return !await _adapter.isAvailable();
    } catch (error) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.healthSaveQueueFailed,
        details: diagnosticErrorDetails(error),
      );
      return false;
    }
  }

  Future<void> _dropAll() async {
    await _store.deleteAll();
    await _onSavesSettled?.call();
  }

  /// Saves [save]'s recording; returns whether the save is settled (saved
  /// or dropped) rather than left for a retry.
  Future<bool> _attempt(HealthPendingSave save) async {
    final record = await _localActivities.get(save.activityId);
    if (record == null) {
      await _store.remove(save.activityId);
      return true;
    }
    try {
      await _adapter.save(await _workoutOf(record));
      await _store.remove(save.activityId);
      return true;
    } catch (error) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.healthSaveFailed,
        details: {
          ...diagnosticErrorDetails(error),
          'attempt': save.attemptCount + 1,
        },
      );
      final attempts = save.attemptCount + 1;
      if (_isRefusal(error) || attempts >= _maxAttempts) {
        await _store.remove(save.activityId);
        return true;
      }
      await _store.recordFailure(
        save.activityId,
        attemptCount: attempts,
        nextAttemptAt: _now().toUtc().add(_backoff.delayAfter(attempts)),
      );
      return false;
    }
  }

  bool _isRefusal(Object error) =>
      error is AppException &&
      error.code == AppErrorCode.healthPermissionDenied;

  Future<HealthWorkoutSave> _workoutOf(LocalActivityRecord record) async {
    final contents = await _localActivities.readActivityFileContents(record);
    final workout = record.fileFormat == ActivityFileFormat.tcx
        ? _builder.buildWithoutRoute(
            record: record,
            tracks: parseTcxTracks(contents),
          )
        : _builder.build(
            record: record,
            segments: _parser.parseTrack(contents),
          );
    if (workout.heartRate.isEmpty || !await _healthHasHeartRate(workout)) {
      return workout;
    }
    return workout.withoutHeartRate();
  }

  /// Whether Health has heart rate for [workout]'s time already, from a watch
  /// or the recording's own sensor. Readings carry no source, so the
  /// recording's are saved only when Health has none; when that cannot be
  /// read they are left out rather than risk saving them twice.
  Future<bool> _healthHasHeartRate(HealthWorkoutSave workout) async {
    try {
      return await _adapter.hasHeartRate(
        start: workout.start,
        end: workout.end,
      );
    } catch (error) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.healthSaveHeartRateCheckFailed,
        details: diagnosticErrorDetails(error),
      );
      return true;
    }
  }
}
