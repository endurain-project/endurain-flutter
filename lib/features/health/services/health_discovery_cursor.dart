import 'package:endurain/features/health/models/health_history_limit.dart';
import 'package:endurain/features/health/models/health_import_range.dart';
import 'package:endurain/features/health/models/health_workout.dart';
import 'package:endurain/features/health/models/health_workout_summary.dart';

/// The time one page of the importable list was read from.
typedef HealthDiscoveryWindow = ({DateTime start, DateTime end});

/// Route-scoped discovery/pagination state for the importable-workout list.
///
/// Groups the candidate cache and paging bounds that back a single health-sync
/// route so this view state is a cohesive unit rather than seven loose fields
/// on the service. `HealthSyncService.clearDiscoveryCache` resets it when the
/// route is torn down.
class HealthDiscoveryCursor {
  /// The workouts of the pages read so far, newest first.
  List<HealthWorkoutSummary> candidates = const [];

  /// The page each candidate was read from, by source id.
  final Map<String, HealthDiscoveryWindow> _windows = {};
  String? profileId;
  HealthImportRange? range;
  HealthImportBounds? bounds;
  DateTime? nextPageEndExclusive;
  bool hasMore = false;
  int routeConsentDeniedCount = 0;

  /// Whether the platform kept older workouts from the pages read so far.
  HealthHistoryLimit historyLimit = HealthHistoryLimit.none;

  /// Starts a fresh discovery pass for [profileId] over [range]/[bounds].
  void begin({
    required String profileId,
    required HealthImportRange range,
    required HealthImportBounds bounds,
  }) {
    _clearCandidates();
    this.profileId = profileId;
    this.range = range;
    this.bounds = bounds;
    nextPageEndExclusive = bounds.endExclusive;
    hasMore = bounds.endExclusive.isAfter(bounds.startInclusive);
    routeConsentDeniedCount = 0;
    historyLimit = HealthHistoryLimit.none;
  }

  /// Drops all cursor state so no route-scoped candidates linger.
  void reset() {
    _clearCandidates();
    profileId = null;
    range = null;
    bounds = null;
    nextPageEndExclusive = null;
    hasMore = false;
    routeConsentDeniedCount = 0;
    historyLimit = HealthHistoryLimit.none;
  }

  /// Adds the [workouts] read from [window] to the [candidates].
  void addPage(HealthDiscoveryWindow window, List<HealthWorkout> workouts) {
    final byId = {
      for (final candidate in candidates) candidate.sourceId: candidate,
      for (final workout in workouts)
        workout.sourceId: HealthWorkoutSummary.of(workout),
    };
    candidates = byId.values.toList()
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    for (final workout in workouts) {
      _windows[workout.sourceId] = window;
    }
  }

  /// The importable candidates among [sourceIds], by the page they were read
  /// from.
  Map<HealthDiscoveryWindow, List<HealthWorkoutSummary>> importableByWindow(
    Set<String> sourceIds,
  ) {
    final byWindow = <HealthDiscoveryWindow, List<HealthWorkoutSummary>>{};
    for (final candidate in candidates) {
      if (sourceIds.contains(candidate.sourceId) && candidate.isImportable) {
        (byWindow[_windows[candidate.sourceId]!] ??= []).add(candidate);
      }
    }
    return byWindow;
  }

  void _clearCandidates() {
    candidates = const [];
    _windows.clear();
  }
}
