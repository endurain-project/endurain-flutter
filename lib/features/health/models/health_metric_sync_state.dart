import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';

/// The days an import that did not finish already went through
/// for `kinds`, so the next one goes on from there.
typedef HealthMetricWalk = ({
  CalendarDay first,
  CalendarDay last,
  Set<HealthMetricKind> kinds,
});

/// How far the import of daily health data of one profile came.
typedef HealthMetricSyncState = ({
  /// When an import last finished, or null before the first one.
  DateTime? lastImportAt,
  HealthMetricWalk? walk,
});
