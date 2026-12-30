import 'package:endurain/core/models/calendar_day.dart';

/// How far back daily health data is imported.
enum HealthMetricRange {
  last30Days(30),
  last90Days(90),
  lastYear(365),

  /// Everything the phone has.
  all(null);

  const HealthMetricRange(this._days);

  /// How many days it covers, today included.
  final int? _days;

  /// Its first day when it ends [today], or `null` for [all].
  CalendarDay? firstDay(CalendarDay today) {
    final days = _days;
    return days == null ? null : today.addDays(1 - days);
  }
}
