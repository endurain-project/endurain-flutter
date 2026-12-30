import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_range.dart';
import 'package:endurain/features/health/models/health_metric_span.dart';
import 'package:endurain/features/health/services/health_metric_adapter.dart';
import 'package:endurain/features/health/services/health_metric_sender.dart';

/// The days an import of [range] goes through up to [today]: no earlier than
/// the platform lets the app read them and the [server] takes them, and what
/// of the two keeps it from going further back.
Future<HealthMetricSpan> planHealthMetricSpan({
  required HealthMetricRange range,
  required Set<HealthMetricKind> kinds,
  required HealthMetricAdapter adapter,
  required HealthMetricServerDays server,
  required CalendarDay today,
}) async {
  final readable = await adapter.firstReadableDay();
  final CalendarDay wanted;
  if (range.firstDay(today) case final day?) {
    wanted = day;
  } else if (readable != null) {
    // The platform would name no older data than it lets the app read.
    wanted = server.first;
  } else {
    wanted = await adapter.firstDayWithData(kinds) ?? today;
  }
  if (server.first.isAfter(wanted) &&
      (readable == null || !readable.isAfter(server.first))) {
    return (first: server.first, last: today, limit: HealthMetricLimit.server);
  }
  if (readable == null || !readable.isAfter(wanted)) {
    return (first: wanted, last: today, limit: HealthMetricLimit.none);
  }
  return (
    first: readable,
    last: today,
    // Of the last 30 days, which are always readable, only the first night can
    // be cut off. That is nothing the user can change.
    limit: readable.differenceInDays(wanted) > 1
        ? HealthMetricLimit.readableHistory
        : HealthMetricLimit.none,
  );
}

/// The first day of the window that ends with [last], as long as one request
/// allows and no earlier than [first].
CalendarDay healthMetricWindowStart(CalendarDay last, CalendarDay first) {
  final start = last.addDays(1 - healthMetricBatchDays);
  return start.isBefore(first) ? first : start;
}
