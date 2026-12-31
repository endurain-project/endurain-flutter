import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_record.dart';
import 'package:endurain/features/health/services/health_metric_adapter.dart';
import 'package:endurain/features/health/services/health_metric_mapper.dart';
import 'package:endurain/features/health/services/health_night_builder.dart';

/// Reads daily health data as the records the import sends.
class HealthMetricReader {
  const HealthMetricReader({required this._adapter});

  final HealthMetricAdapter _adapter;

  /// The first day the app may read every one of [kinds] on, or `null` when
  /// nothing limits it.
  Future<CalendarDay?> firstDayOfAll(Set<HealthMetricKind> kinds) async {
    final readable = await _adapter.firstReadableDays();
    CalendarDay? first;
    for (final kind in kinds) {
      final day = readable[kind];
      if (day != null && (first == null || day.isAfter(first))) first = day;
    }
    return first;
  }

  /// The records of [kinds] for the days from [first] to [last], newest day
  /// first, without the days of a kind the app may not read in full. Throws
  /// like [HealthMetricAdapter.read].
  Future<List<HealthMetricRecord>> read({
    required CalendarDay first,
    required CalendarDay last,
    required Set<HealthMetricKind> kinds,
  }) async {
    final readable = await _adapter.firstReadableDays();
    final kindsByStart = <CalendarDay, Set<HealthMetricKind>>{};
    for (final kind in kinds) {
      final limit = readable[kind];
      final start = limit != null && limit.isAfter(first) ? limit : first;
      if (start.isAfter(last)) continue;
      kindsByStart.putIfAbsent(start, () => {}).add(kind);
    }
    return [
      for (final MapEntry(key: start, value: kinds) in kindsByStart.entries)
        ...await _read(start, last, kinds),
    ]..sort((a, b) {
      final byDay = b.day.compareTo(a.day);
      return byDay != 0 ? byDay : a.kind.index.compareTo(b.kind.index);
    });
  }

  Future<List<HealthMetricRecord>> _read(
    CalendarDay first,
    CalendarDay last,
    Set<HealthMetricKind> kinds,
  ) async {
    final samples = await _adapter.read(first: first, last: last, kinds: kinds);
    final nights = [
      for (final night in longestNights(samples.sleep))
        if (!night.day.isBefore(first) && !night.day.isAfter(last)) night,
    ];
    final heartRates = await _adapter.heartRates(nights);
    final mapper = HealthMetricMapper(stepsOrigin: _adapter.store);
    return [
      ...mapper.steps(samples.steps),
      for (final (index, night) in nights.indexed)
        mapper.sleep(
          night,
          heartRate: heartRates[index],
          measurements: samples.measurements,
        ),
      ...mapper.weights(samples.measurements),
      ...mapper.water(samples.measurements),
    ];
  }
}
