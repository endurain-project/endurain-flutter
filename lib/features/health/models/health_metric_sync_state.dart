import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';

/// The days an import that did not finish already went through
/// for `kinds`, so the next one goes on from there.
typedef HealthMetricWalk = ({
  CalendarDay first,
  CalendarDay last,
  Set<HealthMetricKind> kinds,
});

extension HealthMetricWalkProgress on HealthMetricWalk? {
  /// This walk after the days from [first] to [last] were gone through too,
  /// for [kinds]. Days before a gap between the two are left out.
  HealthMetricWalk through(
    CalendarDay first,
    CalendarDay last,
    Set<HealthMetricKind> kinds,
  ) {
    final walk = this;
    final isJoined = walk != null && !first.isAfter(walk.last.addDays(1));
    return (
      first: isJoined && walk.first.isBefore(first) ? walk.first : first,
      last: last,
      kinds: kinds,
    );
  }
}

/// How far the import of daily health data of one profile came.
typedef HealthMetricSyncState = ({
  /// When an import last finished, or null before the first one.
  DateTime? lastImportAt,
  HealthMetricWalk? walk,
});
