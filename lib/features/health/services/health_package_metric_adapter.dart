import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_sample.dart';
import 'package:endurain/features/health/models/health_night.dart';
import 'package:endurain/features/health/services/health_connect_access_channel.dart';
import 'package:endurain/features/health/services/health_daily_data_channel.dart';
import 'package:endurain/features/health/services/health_data_origin.dart';
import 'package:endurain/features/health/services/health_metric_adapter.dart';
import 'package:endurain/features/health/services/health_metric_points.dart';
import 'package:endurain/features/health/services/health_metric_types.dart';
import 'package:endurain/features/health/services/health_plugin_setup.dart';
import 'package:endurain/features/health/services/health_read_failure.dart';
import 'package:endurain/features/health/services/health_read_window.dart';
import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

/// The hour of the evening before from which a day counts as readable: a night
/// that began later is read whole.
const _nightsBeginAfterHour = 18;

/// [HealthMetricAdapter] for HealthKit and Health Connect, through the
/// `health` package and, for what it cannot give, [HealthDailyDataChannel].
///
/// `hasHistoryAccess` tells whether Health Connect shares data older than 30
/// days. `androidAppName` (Android) gives the name of an app by its package
/// name, the only thing Health Connect tells about the app that wrote data.
class HealthPackageMetricAdapter implements HealthMetricAdapter {
  HealthPackageMetricAdapter({
    required this._hasHistoryAccess,
    Health? health,
    HealthDailyDataChannel dailyData = const HealthDailyDataChannel(),
    HealthConnectAccessChannel healthConnect =
        const HealthConnectAccessChannel.daily(),
    this._androidAppName,
    DiagnosticsRecorder? diagnostics,
    TargetPlatform Function()? targetPlatform,
    DateTime Function()? now,
  }) : _health = health ?? Health(),
       _dailyData = dailyData,
       _healthConnect = healthConnect,
       _diagnostics = diagnostics ?? const NoopDiagnosticsRecorder(),
       _targetPlatform = targetPlatform ?? (() => defaultTargetPlatform),
       _now = now ?? DateTime.now;

  final Health _health;
  final HealthDailyDataChannel _dailyData;
  final HealthConnectAccessChannel _healthConnect;
  final Future<bool> Function() _hasHistoryAccess;
  final Future<String?> Function(String packageName)? _androidAppName;
  final DiagnosticsRecorder _diagnostics;
  final TargetPlatform Function() _targetPlatform;
  final DateTime Function() _now;
  late final HealthPluginSetup _setup = HealthPluginSetup(_health);

  bool get _isAndroid => _targetPlatform() == TargetPlatform.android;

  @override
  ({String app, String name}) get store => _isAndroid
      ? (app: 'com.google.android.apps.healthdata', name: 'Health Connect')
      : (app: 'com.apple.health', name: 'Apple Health');

  // ── Access ──────────────────────────────────────────────────────────────

  @override
  Future<HealthMetricAccess> access() async {
    if (_isAndroid) {
      final status = await _healthConnect.status();
      return (
        readable: {
          for (final MapEntry(key: kind, value: permission)
              in healthConnectDailyPermissions.entries)
            if (status.granted.contains(permission)) kind,
        },
        needsRequest: !status.granted.containsAll(status.requested),
      );
    }
    try {
      await _setup.ensureConfigured();
      final status = await _health.getRequestStatusForAuthorization(
        healthKitDailyReadTypes,
        permissions: _readOnly,
      );
      return (
        readable: null,
        needsRequest: status != HealthAuthorizationRequestStatus.unnecessary,
      );
    } catch (error) {
      throw healthReadFailed(error);
    }
  }

  @override
  Future<void> requestAccess() async {
    if (_isAndroid) {
      await _healthConnect.request();
      return;
    }
    try {
      await _setup.ensureConfigured();
      await _health.requestAuthorization(
        healthKitDailyReadTypes,
        permissions: _readOnly,
      );
    } catch (error) {
      if (isHealthPlatformUnavailable(error)) {
        throw AppException(AppErrorCode.healthUnavailable, cause: error);
      }
      throw healthReadFailed(error);
    }
  }

  static final List<HealthDataAccess> _readOnly = List.filled(
    healthKitDailyReadTypes.length,
    HealthDataAccess.READ,
  );

  // ── Reading ─────────────────────────────────────────────────────────────

  @override
  Future<Map<HealthMetricKind, CalendarDay>> firstReadableDays() async {
    try {
      if (!_isAndroid) {
        final starts = await _dailyData.readableHistoryStarts();
        return starts.map((kind, since) => MapEntry(kind, _dayAfter(since)));
      }
      final since = await _healthConnectSince();
      return {
        if (since != null)
          for (final kind in HealthMetricKind.values) kind: _dayAfter(since),
      };
    } on AppException {
      rethrow;
    } catch (error) {
      throw healthReadFailed(error);
    }
  }

  /// The first day read in full when everything before [since] is missing.
  static CalendarDay _dayAfter(DateTime since) {
    final day = CalendarDay.ofLocal(since);
    final evening = DateTime(
      day.year,
      day.month,
      day.day,
      _nightsBeginAfterHour,
    );
    return day.addDays(since.isAfter(evening) ? 2 : 1);
  }

  /// From when on Health Connect lets the app read, or `null` when nothing
  /// limits it.
  Future<DateTime?> _healthConnectSince() async => await _hasHistoryAccess()
      ? null
      : _now()
            .subtract(healthConnectHistoryWindow)
            .add(healthHistoryCutoffSafetyMargin);

  @override
  Future<CalendarDay?> firstDayWithData(Set<HealthMetricKind> kinds) async {
    try {
      final start = await _dailyData.earliestSampleStart(kinds);
      return start == null ? null : CalendarDay.ofLocal(start);
    } catch (error) {
      throw healthReadFailed(error);
    }
  }

  @override
  Future<HealthMetricSamples> read({
    required CalendarDay first,
    required CalendarDay last,
    required Set<HealthMetricKind> kinds,
  }) async {
    final end = last.addDays(1).localStart;
    // A night belongs to the day it ends, so it can begin the day before, and
    // one that goes on past the last day must not look as if it ended there.
    final eveningBefore = first.addDays(-1).localStart;
    final nightsEnd = last.addDays(2).localStart;
    final hasSleep = kinds.contains(HealthMetricKind.sleep);
    try {
      // Health Connect may refuse a whole read that starts any earlier.
      final since = _isAndroid ? await _healthConnectSince() : null;
      final nightsStart = since != null && eveningBefore.isBefore(since)
          ? since
          : eveningBefore;
      await _setup.ensureConfigured();
      final sleep = hasSleep
          ? await _read(
              _isAndroid ? healthConnectSleepTypes : healthKitSleepTypes,
              nightsStart,
              nightsEnd,
            )
          : const <HealthDataPoint>[];
      final measurements = [
        for (final kind in kinds)
          ...await _read(
            healthMeasurementTypes(kind, isAndroid: _isAndroid),
            kind == HealthMetricKind.sleep ? nightsStart : first.localStart,
            end,
          ),
      ];
      final steps = kinds.contains(HealthMetricKind.steps)
          ? await _steps(first, last)
          : const <CalendarDay, int>{};
      final points = HealthMetricPoints(
        androidAppNames: await _appNames([...sleep, ...measurements]),
      );
      final samples = HealthMetricSamples(
        steps: steps,
        sleep: points.sleep(sleep),
        measurements: points.measurements(measurements),
      );
      // Counts only, never values.
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.healthReadDailyData,
        details: {
          'days': last.differenceInDays(first) + 1,
          'step_days': samples.steps.length,
          'sleep_samples': samples.sleep.length,
          'measurements': samples.measurements.length,
        },
      );
      return samples;
    } catch (error) {
      throw healthReadFailed(error);
    }
  }

  @override
  Future<List<HealthNightHeartRate?>> heartRates(
    List<HealthNight> nights,
  ) async {
    try {
      return await _orWithoutAccess(
        () => _dailyData.heartRates(nights),
        List.filled(nights.length, null),
      );
    } catch (error) {
      throw healthReadFailed(error);
    }
  }

  Future<Map<CalendarDay, int>> _steps(CalendarDay first, CalendarDay last) =>
      _orWithoutAccess(
        () => _dailyData.stepTotals(first, last),
        const <CalendarDay, int>{},
      );

  /// The points of [types], each read on its own so one the user did not
  /// allow, or this device does not have, does not keep the others back.
  Future<List<HealthDataPoint>> _read(
    Iterable<HealthDataType> types,
    DateTime start,
    DateTime end,
  ) async => [
    for (final type in types)
      ...await _orWithoutAccess(
        () => _health.getHealthDataFromTypes(
          types: [type],
          startTime: start,
          endTime: end,
        ),
        const <HealthDataPoint>[],
      ),
  ];

  Future<T> _orWithoutAccess<T>(Future<T> Function() read, T nothing) async {
    try {
      return await read();
    } on HealthException catch (error) {
      if (error.errorCode == HealthErrorCode.permissionDenied ||
          error.errorCode == HealthErrorCode.notSupported) {
        return nothing;
      }
      rethrow;
    }
  }

  /// The names of the Android apps that wrote [points], by package name.
  Future<Map<String, String?>> _appNames(List<HealthDataPoint> points) async {
    final nameOf = _androidAppName;
    if (nameOf == null) return const {};
    return {
      for (final packageName in points.map(healthWritingAppId).toSet())
        packageName: await nameOf(packageName),
    };
  }
}
