import 'package:endurain/features/health/models/health_history_limit.dart';

/// Health Connect always lets an app that may read a type read its last 30
/// days, whenever access was given.
const healthConnectHistoryWindow = Duration(days: 30);

/// Absorbs the time between when a caller computes a 30-day range and when
/// Health Connect checks it, so such a range counts as inside the window.
const healthHistoryCutoffSafetyMargin = Duration(minutes: 5);

/// The reads that cover a requested range, and whether the platform may keep
/// older workouts of it from the app.
typedef HealthReadPlan = ({
  List<({DateTime start, DateTime end})> windows,
  HealthHistoryLimit historyLimit,
});

/// Plans the reads for the workouts from [requestedStart] to [end].
///
/// Without access to past data, Health Connect shares workouts from 30 days
/// before the user first gave the app access, a date it never tells. Android
/// 14 and later leave out what is older; earlier versions may refuse the whole
/// read. So the part older than the last 30 days is read on its own, where a
/// refusal cannot take recent workouts with it. [hasHistoryAccess] is only
/// asked for such a range and must not prompt.
///
/// On iOS 27 the user can let the app read only recent history: HealthKit
/// then returns nothing older than [readableHistoryStart], so the read starts
/// there.
Future<HealthReadPlan> planHealthRead({
  required DateTime requestedStart,
  required DateTime end,
  required DateTime now,
  required bool isAndroid,
  required Future<bool> Function() hasHistoryAccess,
  Future<DateTime?> Function()? readableHistoryStart,
}) async {
  final wholeRange = (
    windows: [(start: requestedStart, end: end)],
    historyLimit: HealthHistoryLimit.none,
  );
  if (!isAndroid) {
    final readableStart = await readableHistoryStart?.call();
    if (readableStart == null || !requestedStart.isBefore(readableStart)) {
      return wholeRange;
    }
    return (
      windows: [
        if (readableStart.isBefore(end)) (start: readableStart, end: end),
      ],
      historyLimit: HealthHistoryLimit.reached,
    );
  }
  final cutoff = now.toUtc().subtract(healthConnectHistoryWindow);
  final recentStart = cutoff.add(healthHistoryCutoffSafetyMargin);
  if (!requestedStart.isBefore(recentStart) || await hasHistoryAccess()) {
    return wholeRange;
  }
  final reachesOlderData = requestedStart.isBefore(
    cutoff.subtract(healthHistoryCutoffSafetyMargin),
  );
  return (
    windows: [
      (
        start: requestedStart,
        end: end.isBefore(recentStart) ? end : recentStart,
      ),
      if (recentStart.isBefore(end)) (start: recentStart, end: end),
    ],
    historyLimit: reachesOlderData
        ? HealthHistoryLimit.possible
        : HealthHistoryLimit.none,
  );
}
