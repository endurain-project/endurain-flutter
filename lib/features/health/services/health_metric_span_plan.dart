import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_range.dart';
import 'package:endurain/features/health/models/health_metric_span.dart';
import 'package:endurain/features/health/services/health_metric_adapter.dart';
import 'package:endurain/features/health/services/health_metric_sender.dart';

/// The days an import of [range] goes through up to [today]: no earlier than
/// the platform lets the app read them and the [server] takes them, and what
/// of the two keeps it from going further back.
///
/// The platform may limit each of [kinds] differently. The days are those of
/// the kind that goes back furthest; the others have none before their own.
Future<HealthMetricSpan> planHealthMetricSpan({
  required HealthMetricRange range,
  required Set<HealthMetricKind> kinds,
  required HealthMetricAdapter adapter,
  required HealthMetricServerDays server,
  required CalendarDay today,
}) async {
  final limits = await adapter.firstReadableDays();
  final wanted = range.firstDay(today);
  final unlimited = kinds.difference(limits.keys.toSet());
  final spans = [
    if (unlimited.isNotEmpty)
      _span(
        wanted ?? await adapter.firstDayWithData(unlimited) ?? today,
        server: server.first,
        today: today,
      ),
    for (final kind in kinds)
      if (limits[kind] case final readable?)
        _span(
          // The platform would name no older data than it lets the app read.
          wanted ?? server.first,
          readable: readable,
          server: server.first,
          today: today,
        ),
  ];
  return (
    first: spans.fold(
      today,
      (first, span) => span.first.isBefore(first) ? span.first : first,
    ),
    last: today,
    limit:
        [
          // The one the user can change comes first.
          HealthMetricLimit.readableHistory,
          HealthMetricLimit.server,
        ].firstWhere(
          (limit) => spans.any((span) => span.limit == limit),
          orElse: () => HealthMetricLimit.none,
        ),
  );
}

HealthMetricSpan _span(
  CalendarDay wanted, {
  CalendarDay? readable,
  required CalendarDay server,
  required CalendarDay today,
}) {
  if (server.isAfter(wanted) &&
      (readable == null || !readable.isAfter(server))) {
    return (first: server, last: today, limit: HealthMetricLimit.server);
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
