import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health/models/health_history_limit.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/models/health_workout.dart';
import 'package:endurain/features/health/models/health_workout_changes.dart';
import 'package:endurain/features/health/services/health_heart_rate_index.dart';
import 'package:endurain/features/health/services/health_platform_adapter.dart';
import 'package:endurain/features/health/services/health_plugin_setup.dart';
import 'package:endurain/features/health/services/health_read_failure.dart';
import 'package:endurain/features/health/services/health_read_window.dart';
import 'package:endurain/features/health/services/health_workout_changes_reader.dart';
import 'package:endurain/features/health/services/health_workout_mapper.dart';
import 'package:endurain/features/health/services/health_workout_origin.dart';
import 'package:endurain/features/health/services/heart_rate_series_reader.dart';
import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

/// [HealthPlatformAdapter] backed by the `health` Flutter package.
///
/// Connects to HealthKit on iOS and Health Connect on Android. Inject a
/// [Health] instance for unit testing (no native calls in tests).
///
/// When `heartRateSeriesReader` is given (iOS), heart rate is read through it
/// per workout instead of through the plugin, so readings HealthKit condensed
/// into a series are not reduced to one value each. If it fails, the plugin
/// read is used instead.
///
/// Workout changes are read through `workoutChangesReader` when given (iOS,
/// where the plugin has no change tracking), and otherwise through the
/// plugin's Health Connect changes token.
///
/// `readableHistoryStart` (iOS) tells where the history the user lets the app
/// read begins, which the plugin does not expose.
///
/// `androidAppName` (Android) gives the name of an app by its package name,
/// the only thing Health Connect tells about the app that wrote a workout.
class HealthPackagePlatformAdapter implements HealthPlatformAdapter {
  HealthPackagePlatformAdapter({
    Health? health,
    DiagnosticsRecorder? diagnostics,
    TargetPlatform Function()? targetPlatform,
    DateTime Function()? now,
    HeartRateSeriesReader? heartRateSeriesReader,
    HealthWorkoutChangesReader? workoutChangesReader,
    Future<DateTime?> Function()? readableHistoryStart,
    Future<String?> Function(String packageName)? androidAppName,
  }) : _health = health ?? Health(),
       _diagnostics = diagnostics ?? const NoopDiagnosticsRecorder(),
       _targetPlatform = targetPlatform ?? (() => defaultTargetPlatform),
       _now = now ?? DateTime.now,
       _heartRateSeriesReader = heartRateSeriesReader,
       _injectedChangesReader = workoutChangesReader,
       _readableHistoryStart = readableHistoryStart,
       _androidAppName = androidAppName;

  final Health _health;
  final HeartRateSeriesReader? _heartRateSeriesReader;
  final HealthWorkoutChangesReader? _injectedChangesReader;
  final Future<DateTime?> Function()? _readableHistoryStart;
  final Future<String?> Function(String packageName)? _androidAppName;
  late final HealthWorkoutChangesReader _changesReader =
      _injectedChangesReader ?? HealthConnectWorkoutChangesReader(_health);
  final DiagnosticsRecorder _diagnostics;
  final TargetPlatform Function() _targetPlatform;
  final DateTime Function() _now;
  int _routeConsentDeniedCount = 0;
  HealthHistoryLimit _historyLimit = HealthHistoryLimit.none;
  late final HealthPluginSetup _setup = HealthPluginSetup(_health);

  @override
  int get routeConsentDeniedCount => _routeConsentDeniedCount;

  @override
  HealthHistoryLimit get historyLimit => _historyLimit;

  // ── Status ──────────────────────────────────────────────

  @override
  Future<HealthSdkStatus> getSdkStatus() async {
    try {
      await _setup.ensureConfigured();
      if (_targetPlatform() == TargetPlatform.iOS) {
        return HealthSdkStatus.available;
      }
      if (_targetPlatform() != TargetPlatform.android) {
        return HealthSdkStatus.unsupported;
      }

      final status = await _health.getHealthConnectSdkStatus();
      // Record the raw platform SDK status (sanitized enum name only) so the
      // Diagnostics screen shows the ground-truth Health Connect availability.
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.healthConnectSdkStatus,
        details: {'status': status?.name ?? 'null'},
      );
      return switch (status) {
        HealthConnectSdkStatus.sdkAvailable => HealthSdkStatus.available,
        HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired =>
          HealthSdkStatus.needsProviderInstall,
        _ => HealthSdkStatus.unsupported,
      };
    } catch (_) {
      return HealthSdkStatus.unsupported;
    }
  }

  @override
  Future<void> installHealthConnect() async {
    if (_targetPlatform() != TargetPlatform.android) return;
    _diagnostics.recordBreadcrumbSync(
      DiagnosticsEvents.healthInstallProviderRequested,
    );
    await _health.installHealthConnect();
  }

  // ── Workout reading ─────────────────────────────────────────────────────

  @override
  Future<List<HealthWorkout>> readWorkouts({
    required DateTime start,
    required DateTime end,
    Future<bool> Function(String sourceId)? exclude,
  }) async {
    // Reset per-read state first, so an early return or a failure never
    // leaves the previous read's values behind.
    _routeConsentDeniedCount = 0;
    _historyLimit = HealthHistoryLimit.none;
    try {
      await _setup.ensureConfigured();
      final plan = await planHealthRead(
        requestedStart: start,
        end: end,
        now: _now(),
        isAndroid: _targetPlatform() == TargetPlatform.android,
        hasHistoryAccess: hasHistoryAccess,
        readableHistoryStart: _readableHistoryStart,
      );
      _historyLimit = plan.historyLimit;
      return [
        for (final window in plan.windows)
          ...await _readWindow(window, exclude: exclude),
      ];
    } on AppException {
      rethrow;
    } catch (e) {
      throw healthReadFailed(e);
    }
  }

  /// Reads the workouts of one [window] of a planned read, with their routes
  /// and heart rate.
  Future<List<HealthWorkout>> _readWindow(
    HealthReadWindow window, {
    required Future<bool> Function(String sourceId)? exclude,
  }) async {
    final (:start, :end, :mayBeRefused) = window;
    // Step 1 — Fetch workout metadata.
    final List<HealthDataPoint> allWorkoutPoints;
    try {
      allWorkoutPoints = await _health.getHealthDataFromTypes(
        types: [HealthDataType.WORKOUT],
        startTime: start,
        endTime: end,
      );
    } on HealthException catch (error) {
      if (!mayBeRefused ||
          error.errorCode != HealthErrorCode.permissionDenied) {
        rethrow;
      }
      // Too old to read without access to past data, which [historyLimit]
      // tells; the other windows are still readable.
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.healthReadWorkouts,
        details: {'refused': true, 'history_limit': _historyLimit.name},
      );
      return const [];
    }
    final partition = await partitionHealthWorkoutPoints(
      allWorkoutPoints,
      exclude: exclude,
    );
    final workoutPoints = partition.importable;
    if (workoutPoints.isEmpty) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.healthReadWorkouts,
        details: healthReadDiagnosticsDetails(
          partition: partition,
          historyLimit: _historyLimit,
        ),
      );
      return const [];
    }

    // Step 2 — Fetch GPS routes for the same window and give each one to
    // the single workout that owns it. Every workout in the window takes
    // part, including skipped ones, so a skipped workout's route is never
    // handed to a neighbour.
    final (:routes, :withheldWorkoutIds) = await _fetchRoutes(
      start: start,
      end: end,
      workoutCount: workoutPoints.length,
    );
    final routesByWorkout = assignHealthRoutes(
      routes: routes,
      workoutPoints: allWorkoutPoints,
    );

    // Step 3 — Fetch heart rate readings for the remaining workouts only.
    final heartRate = await _fetchHeartRate(workoutPoints: workoutPoints);
    final heartRateIndex = HealthHeartRateIndex(heartRate.samples);

    // Step 4 — Map each workout data point to a HealthWorkout.
    final androidAppNames = await _fetchAndroidAppNames(workoutPoints);
    final workouts = workoutPoints
        .map(
          (pt) => mapHealthWorkout(
            point: pt,
            locations: routesByWorkout[pt.uuid] ?? const [],
            heartRate: heartRateIndex,
            routeWithheld: withheldWorkoutIds.contains(pt.uuid),
            routeSavedLate: _targetPlatform() == TargetPlatform.iOS,
            androidAppName: androidAppNames[healthWritingAppId(pt)],
          ),
        )
        .whereType<HealthWorkout>()
        .toList();
    final routesWithheld = workouts.where((w) => w.routeWithheld).length;
    _routeConsentDeniedCount += routesWithheld;

    // Sanitized observability (counts only, never coordinates/PII): lets the
    // Diagnostics screen show where route correlation may be failing.
    _diagnostics.recordBreadcrumbSync(
      DiagnosticsEvents.healthReadWorkouts,
      details: healthReadDiagnosticsDetails(
        workouts: workouts,
        routes: routes,
        routeConsentDenied: routesWithheld,
        historyLimit: _historyLimit,
        partition: partition,
        heartRateReadings: heartRate.samples.length,
        heartRateSource: heartRate.source,
      ),
    );

    return workouts;
  }

  // ── Change tracking & background access ─────────────────────────────────

  @override
  Future<String> workoutChangesToken() async {
    try {
      await _setup.ensureConfigured();
      return await _changesReader.currentToken();
    } catch (error) {
      throw healthReadFailed(error);
    }
  }

  @override
  Future<HealthWorkoutChanges> workoutChangesSince(String token) async {
    try {
      await _setup.ensureConfigured();
      return await _changesReader.changesSince(token);
    } catch (error) {
      throw healthReadFailed(error);
    }
  }

  @override
  Future<bool> hasBackgroundReadAccess() => _hasOptInAccess(
    isAvailable: _health.isHealthDataInBackgroundAvailable,
    isAuthorized: _health.isHealthDataInBackgroundAuthorized,
  );

  @override
  Future<bool> requestBackgroundReadAccess() => _requestOptInAccess(
    isAvailable: _health.isHealthDataInBackgroundAvailable,
    isAuthorized: _health.isHealthDataInBackgroundAuthorized,
    request: _health.requestHealthDataInBackgroundAuthorization,
  );

  @override
  Future<bool> hasHistoryAccess() => _hasOptInAccess(
    isAvailable: _health.isHealthDataHistoryAvailable,
    isAuthorized: _health.isHealthDataHistoryAuthorized,
  );

  @override
  Future<bool> requestHistoryAccess() => _requestOptInAccess(
    isAvailable: _health.isHealthDataHistoryAvailable,
    isAuthorized: _health.isHealthDataHistoryAuthorized,
    request: _health.requestHealthDataHistoryAuthorization,
  );

  /// Whether an access Health Connect grants on its own, outside the app's one
  /// access request, is held. HealthKit has no such access.
  Future<bool> _hasOptInAccess({
    required Future<bool> Function() isAvailable,
    required Future<bool> Function() isAuthorized,
  }) async {
    if (_targetPlatform() == TargetPlatform.iOS) return true;
    if (_targetPlatform() != TargetPlatform.android) return false;
    try {
      await _setup.ensureConfigured();
      return await isAvailable() && await isAuthorized();
    } catch (error) {
      throw healthReadFailed(error);
    }
  }

  /// Like [_hasOptInAccess], but asks the user for the access when it is
  /// missing. An older Health Connect without the feature cannot grant it.
  Future<bool> _requestOptInAccess({
    required Future<bool> Function() isAvailable,
    required Future<bool> Function() isAuthorized,
    required Future<bool> Function() request,
  }) async {
    if (_targetPlatform() == TargetPlatform.iOS) return true;
    if (_targetPlatform() != TargetPlatform.android) return false;
    try {
      await _setup.ensureConfigured();
      if (!await isAvailable()) return false;
      if (await isAuthorized()) return true;
      return await request();
    } catch (error) {
      if (isHealthPlatformUnavailable(error)) {
        throw AppException(AppErrorCode.healthUnavailable, cause: error);
      }
      throw AppException(AppErrorCode.healthPermissionDenied, cause: error);
    }
  }

  // ── Private helpers ─────────────────────────────────────────────────────

  /// Fetches GPS route samples for the window.
  ///
  /// Each route is returned with its own time window so it can be correlated
  /// to a workout either by `workoutUuid` (Android / Health Connect) or, when
  /// that is absent, by time overlap (iOS — `HKWorkoutRoute` does not expose
  /// the owning workout's UUID).
  ///
  /// A route the platform withholds pending consent is not an error: the
  /// owning workout's id is returned in `withheldWorkoutIds` so the workout
  /// stays out of the import.
  Future<({List<HealthRouteData> routes, Set<String> withheldWorkoutIds})>
  _fetchRoutes({
    required DateTime start,
    required DateTime end,
    required int workoutCount,
  }) async {
    try {
      final points = await _health.getHealthDataFromTypes(
        types: [HealthDataType.WORKOUT_ROUTE],
        startTime: start,
        endTime: end,
      );
      return parseHealthRoutes(points);
    } catch (error) {
      throw healthReadFailed(error);
    }
  }

  /// The name of each app that wrote one of [workoutPoints], by package name.
  /// Empty without a way to read them (iOS, where the points name their app).
  Future<Map<String, String?>> _fetchAndroidAppNames(
    List<HealthDataPoint> workoutPoints,
  ) async {
    final nameOf = _androidAppName;
    if (nameOf == null) return const {};
    return {
      for (final packageName in workoutPoints.map(healthWritingAppId).toSet())
        packageName: await nameOf(packageName),
    };
  }

  /// Fetches heart rate readings for [workoutPoints], sorted by start.
  ///
  /// Reads each workout's own window (padded by [healthHeartRateWindowPadding])
  /// rather than the whole page. Uses the series reader when one is injected
  /// (iOS) and falls back to the plugin read when it fails. `source` names
  /// where the readings came from, for diagnostics: `series`, `samples`, or
  /// `samples_fallback`.
  ///
  /// A failed plugin read throws (see [healthReadFailed]) instead of returning no
  /// readings, so a workout is never imported without its heart rate because
  /// of a passing failure.
  Future<({List<HealthHeartRateSample> samples, String source})>
  _fetchHeartRate({required List<HealthDataPoint> workoutPoints}) async {
    final windows = healthHeartRateWindows(workoutPoints);
    final reader = _heartRateSeriesReader;
    if (reader != null) {
      try {
        final samples = <HealthHeartRateSample>[];
        for (final window in windows) {
          final readings = await reader.read(
            start: window.start,
            end: window.end,
          );
          samples.addAll(heartRateSamplesFromReadings(readings));
        }
        samples.sort(HealthHeartRateSample.byStart);
        return (samples: samples, source: 'series');
      } catch (error) {
        _diagnostics.recordBreadcrumbSync(
          DiagnosticsEvents.healthHeartRateSeriesFailed,
          details: diagnosticErrorDetails(error),
        );
        return (
          samples: await _fetchHeartRateSamples(windows),
          source: 'samples_fallback',
        );
      }
    }
    return (samples: await _fetchHeartRateSamples(windows), source: 'samples');
  }

  /// Fetches heart rate samples for each window through the plugin and returns
  /// them sorted by start.
  ///
  /// On iOS a condensed series arrives here as one sample spanning the whole
  /// series with a single summary value; it still covers its full interval.
  Future<List<HealthHeartRateSample>> _fetchHeartRateSamples(
    List<({DateTime start, DateTime end})> windows,
  ) async {
    final samples = <HealthHeartRateSample>[];
    try {
      for (final window in windows) {
        final points = await _health.getHealthDataFromTypes(
          types: [HealthDataType.HEART_RATE],
          startTime: window.start,
          endTime: window.end,
        );
        samples.addAll(heartRateSamplesFromPoints(points));
      }
    } catch (error) {
      throw healthReadFailed(error);
    }
    samples.sort(HealthHeartRateSample.byStart);
    return samples;
  }
}
