import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_sample.dart';
import 'package:endurain/features/health/models/health_night.dart';
import 'package:endurain/features/health/services/health_metric_adapter.dart';

/// A phone with the daily health data tests put in it.
class FakeHealthMetricAdapter implements HealthMetricAdapter {
  Map<CalendarDay, int> steps = {};
  List<HealthMetricSample> measurements = [];
  List<HealthSleepSample> sleep = [];

  HealthMetricAccess accessNow = (readable: null, needsRequest: false);

  /// The first readable day of each kind that has a limit.
  Map<HealthMetricKind, CalendarDay> readableFrom = {};

  /// Thrown by [read] when set.
  Object? readError;

  /// Awaited by every [read] before it answers.
  Future<void> Function()? beforeRead;

  /// Runs when [access] is asked for.
  void Function()? beforeAccess;

  int accessRequests = 0;
  final reads = <({CalendarDay first, CalendarDay last})>[];

  void addWeight(
    CalendarDay day,
    double kilograms, {
    String app = 'com.example.scale',
  }) {
    final at = day.localStart.add(const Duration(hours: 9));
    measurements.add(
      HealthMetricSample(
        type: HealthMetricSampleType.weight,
        start: at,
        end: at,
        value: kilograms,
        originApp: app,
        originName: 'Scale',
      ),
    );
  }

  @override
  ({String app, String name}) get store =>
      (app: 'com.apple.health', name: 'Apple Health');

  @override
  Future<HealthMetricAccess> access() async {
    beforeAccess?.call();
    return accessNow;
  }

  @override
  Future<void> requestAccess() async => accessRequests++;

  @override
  Future<Map<HealthMetricKind, CalendarDay>> firstReadableDays() async =>
      readableFrom;

  @override
  Future<CalendarDay?> firstDayWithData(Set<HealthMetricKind> kinds) async {
    final days = steps.keys.toList()..sort();
    return days.firstOrNull;
  }

  @override
  Future<HealthMetricSamples> read({
    required CalendarDay first,
    required CalendarDay last,
    required Set<HealthMetricKind> kinds,
  }) async {
    reads.add((first: first, last: last));
    await beforeRead?.call();
    if (readError case final error?) {
      Error.throwWithStackTrace(error, StackTrace.current);
    }
    bool isRead(DateTime at) {
      final day = CalendarDay.ofLocal(at);
      return !day.isBefore(first) && !day.isAfter(last);
    }

    return HealthMetricSamples(
      steps: {
        if (kinds.contains(HealthMetricKind.steps))
          for (final MapEntry(:key, :value) in steps.entries)
            if (isRead(key.localStart)) key: value,
      },
      sleep: kinds.contains(HealthMetricKind.sleep) ? sleep : const [],
      measurements: [
        for (final sample in measurements)
          if (isRead(sample.end) && kinds.contains(_kindOf(sample))) sample,
      ],
    );
  }

  static HealthMetricKind _kindOf(HealthMetricSample sample) =>
      switch (sample.type) {
        HealthMetricSampleType.weight ||
        HealthMetricSampleType.bodyFat ||
        HealthMetricSampleType.bodyWaterMass => HealthMetricKind.weight,
        HealthMetricSampleType.water => HealthMetricKind.water,
        _ => HealthMetricKind.sleep,
      };

  @override
  Future<List<HealthNightHeartRate?>> heartRates(
    List<HealthNight> nights,
  ) async => List.filled(nights.length, null);
}
