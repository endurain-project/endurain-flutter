import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health_records/models/health_chart_series.dart';

/// Where the points of a chart stand: one slot for every day, week or month
/// of the range, so that one without data leaves a gap.
class HealthChartSlots {
  const HealthChartSlots._(this.first, this.bucket, this.count);

  /// The slots of [series] from the day [first] to the day [last].
  factory HealthChartSlots.of(
    HealthChartSeries series, {
    required CalendarDay first,
    required CalendarDay last,
  }) {
    // A week or a month that began before the range is still drawn whole.
    final start = switch (series.points.firstOrNull) {
      final point? when point.day.isBefore(first) => point.day,
      final point? when series.bucket != HealthChartBucket.day => point.day,
      _ => first,
    };
    final end = switch (series.points.lastOrNull) {
      final point? when point.day.isAfter(last) => point.day,
      _ => last,
    };
    final slots = HealthChartSlots._(start, series.bucket, 0);
    return HealthChartSlots._(start, series.bucket, slots.indexOf(end) + 1);
  }

  /// The day of the first slot.
  final CalendarDay first;
  final HealthChartBucket bucket;

  /// How many slots there are; at least one.
  final int count;

  /// The slot [day] falls in.
  int indexOf(CalendarDay day) => switch (bucket) {
    HealthChartBucket.day => day.differenceInDays(first),
    HealthChartBucket.week =>
      day.differenceInDays(first) ~/ DateTime.daysPerWeek,
    HealthChartBucket.month =>
      (day.year - first.year) * DateTime.monthsPerYear +
          day.month -
          first.month,
  };

  /// The day the slot [index] starts on.
  CalendarDay dayAt(int index) => switch (bucket) {
    HealthChartBucket.day => first.addDays(index),
    HealthChartBucket.week => first.addDays(index * DateTime.daysPerWeek),
    HealthChartBucket.month => CalendarDay(
      first.year,
      first.month + index,
      first.day,
    ),
  };
}
