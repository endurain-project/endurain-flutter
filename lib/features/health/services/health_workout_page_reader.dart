import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/features/health/models/health_history_limit.dart';
import 'package:endurain/features/health/models/health_workout.dart';
import 'package:endurain/features/health/services/health_discovery_cursor.dart';
import 'package:endurain/features/health/services/health_platform_adapter.dart';

const Duration _pageLength = Duration(days: 30);

/// Reads the workouts of a range from the health platform one page at a time,
/// so only one page's routes and heart rate are in memory at once.
///
/// Workouts already imported, or recorded by another Endurain path, are left
/// out inside each read, before their heart rate is fetched. Reading never
/// changes the import history: an imported workout whose local activity is
/// missing stays left out until the user restores it.
class HealthWorkoutPageReader {
  HealthWorkoutPageReader({
    required this._adapter,
    required this._diagnostics,
    required this._now,
  });

  final HealthPlatformAdapter _adapter;
  final DiagnosticsRecorder _diagnostics;
  final DateTime Function() _now;

  /// Reads the page [cursor] is at, adds it to the cursor's candidates and
  /// moves the cursor to the next one. Returns the page's workouts with their
  /// routes and heart rate, which the cursor does not keep; none when the
  /// range has no more pages.
  ///
  /// [ensureCurrent] throws when the result no longer applies (the account
  /// changed during the read); the cursor then stays where it was.
  Future<List<HealthWorkout>> readNextPage(
    HealthDiscoveryCursor cursor, {
    required Future<bool> Function(String sourceId) isAlreadyHandled,
    required Future<void> Function() ensureCurrent,
  }) async {
    final rangeStart = cursor.bounds!.startInclusive;
    final pageEndExclusive = cursor.nextPageEndExclusive!;
    if (!cursor.hasMore || !pageEndExclusive.isAfter(rangeStart)) {
      cursor.hasMore = false;
      return const [];
    }

    final proposedStart = pageEndExclusive.subtract(_pageLength);
    final window = (
      start: proposedStart.isBefore(rangeStart) ? rangeStart : proposedStart,
      end: pageEndExclusive.subtract(const Duration(microseconds: 1)),
    );
    final workouts = await _adapter.readWorkouts(
      start: window.start,
      end: window.end,
      exclude: isAlreadyHandled,
    );
    await ensureCurrent();

    cursor.addPage(window, workouts);
    cursor.nextPageEndExclusive = window.start;
    if (_adapter.historyLimit != HealthHistoryLimit.none) {
      cursor.historyLimit = _adapter.historyLimit;
    }
    cursor.hasMore =
        cursor.historyLimit != HealthHistoryLimit.reached &&
        window.start.isAfter(rangeStart);
    cursor.routeConsentDeniedCount += _adapter.routeConsentDeniedCount;
    _diagnostics.recordBreadcrumbSync(
      DiagnosticsEvents.healthListImportable,
      details: {
        'total': workouts.length,
        'importable': workouts.where((w) => w.isImportable).length,
        'no_route': workouts.where((w) => !w.hasRoute).length,
        'route_withheld': workouts.where((w) => w.routeWithheld).length,
        'held': workouts.where((w) => w.isHeldBack(_now())).length,
        'has_more': cursor.hasMore,
        'history_limit': cursor.historyLimit.name,
      },
    );
    return workouts;
  }

  /// Reads the workouts [sourceIds] of the page listed from [window] again.
  ///
  /// The whole [window] is read, as when they were listed, because a route is
  /// matched to its workout among all the workouts of the read.
  Future<List<HealthWorkout>> readAgain(
    HealthDiscoveryWindow window,
    Set<String> sourceIds, {
    required Future<bool> Function(String sourceId) isAlreadyHandled,
  }) => _adapter.readWorkouts(
    start: window.start,
    end: window.end,
    exclude: (sourceId) async =>
        !sourceIds.contains(sourceId) || await isAlreadyHandled(sourceId),
  );
}
