import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_sample.dart';
import 'package:endurain/features/health/models/health_night.dart';

/// What the app may read of the daily health data. `readable` is null where the
/// platform never tells (HealthKit). `needsRequest` tells whether asking would
/// show the user something.
typedef HealthMetricAccess = ({
  Set<HealthMetricKind>? readable,
  bool needsRequest,
});

/// Reads daily health data (steps, sleep, weight and water) from Apple Health
/// or Health Connect.
///
/// It has an access request of its own, apart from the one for workouts, so
/// nobody who only imports workouts is asked for it.
///
/// Reads throw [AppException] with [AppErrorCode.healthReadFailed], transient
/// when a later try can work. Data the app may not read counts as missing.
abstract interface class HealthMetricAdapter {
  /// The health store itself, as the origin of its step totals.
  ({String app, String name}) get store;

  /// What is allowed now, without asking the user anything.
  Future<HealthMetricAccess> access();

  /// Asks for everything the import of daily health data reads, in one
  /// request.
  Future<void> requestAccess();

  /// The first day of each kind the platform lets the app read in full, with
  /// the evening before it for the night. Without a kind nothing limits.
  Future<Map<HealthMetricKind, CalendarDay>> firstReadableDays();

  /// The day the oldest data of [kinds] starts, or `null` without any.
  Future<CalendarDay?> firstDayWithData(Set<HealthMetricKind> kinds);

  /// The data of [kinds] for the days from [first] to [last], without what
  /// Endurain itself wrote. [first] is no earlier than the readable days of
  /// each of them.
  ///
  /// Sleep reaches one day further on both sides, so a night is never cut at
  /// midnight.
  Future<HealthMetricSamples> read({
    required CalendarDay first,
    required CalendarDay last,
    required Set<HealthMetricKind> kinds,
  });

  /// The heart rate of each of [nights], in order.
  Future<List<HealthNightHeartRate?>> heartRates(List<HealthNight> nights);
}

/// [HealthMetricAdapter] where health data is not supported.
class UnsupportedHealthMetricAdapter implements HealthMetricAdapter {
  const UnsupportedHealthMetricAdapter();

  @override
  ({String app, String name}) get store => (app: '', name: '');

  @override
  Future<HealthMetricAccess> access() async =>
      (readable: const <HealthMetricKind>{}, needsRequest: false);

  @override
  Future<void> requestAccess() async {}

  @override
  Future<Map<HealthMetricKind, CalendarDay>> firstReadableDays() async =>
      const {};

  @override
  Future<CalendarDay?> firstDayWithData(Set<HealthMetricKind> kinds) async =>
      null;

  @override
  Future<HealthMetricSamples> read({
    required CalendarDay first,
    required CalendarDay last,
    required Set<HealthMetricKind> kinds,
  }) async => const HealthMetricSamples();

  @override
  Future<List<HealthNightHeartRate?>> heartRates(
    List<HealthNight> nights,
  ) async => List.filled(nights.length, null);
}
