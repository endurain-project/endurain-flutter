import 'package:endurain/core/models/calendar_day.dart';

/// How far back a metric's page looks, today included.
enum HealthRange {
  week(7),
  month(30),
  quarter(90),
  year(365),

  /// Everything there is.
  all(null);

  const HealthRange(this.days);

  /// How many days the range spans, or `null` for all of them.
  final int? days;

  /// The first day of the range that ends on [today], or `null` when it has
  /// no start.
  CalendarDay? startFrom(CalendarDay today) {
    final days = this.days;
    return days == null ? null : today.addDays(1 - days);
  }
}
