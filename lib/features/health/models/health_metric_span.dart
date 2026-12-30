import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_record.dart';

/// What keeps an import from reaching as far back as the user chose.
enum HealthMetricLimit {
  none,

  /// Apple Health or Health Connect lets the app read only newer data.
  readableHistory,

  /// The server takes only newer data for this account.
  server,
}

/// The days an import goes through, both included.
typedef HealthMetricSpan = ({
  CalendarDay first,
  CalendarDay last,
  HealthMetricLimit limit,
});

/// The records of some days of [span] the server does not have yet, from
/// [first] to the end of what was read before it.
class HealthMetricPreview {
  const HealthMetricPreview({
    required this.span,
    required this.first,
    required this.records,
  });

  final HealthMetricSpan span;

  /// The oldest day read so far.
  final CalendarDay first;

  /// Newest day first.
  final List<HealthMetricRecord> records;

  /// Whether every day of [span] was read.
  bool get isComplete => !first.isAfter(span.first);
}
