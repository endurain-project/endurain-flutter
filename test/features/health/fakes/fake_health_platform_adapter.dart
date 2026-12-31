import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health/models/health_history_limit.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/models/health_workout.dart';
import 'package:endurain/features/health/models/health_workout_changes.dart';
import 'package:endurain/features/health/services/health_platform_adapter.dart';

/// Configurable fake [HealthPlatformAdapter] for use in unit and widget tests.
///
/// All return values are programmable via the public fields. Call counts are
/// recorded so tests can assert that methods were (or were not) called.
class FakeHealthPlatformAdapter implements HealthPlatformAdapter {
  FakeHealthPlatformAdapter({
    this._sdkStatus = HealthSdkStatus.available,
    List<HealthWorkout>? workouts,
  }) : _workouts = workouts ?? [];

  HealthSdkStatus _sdkStatus;
  List<HealthWorkout> _workouts;

  /// What each window read returns: the first window the first page, and so on.
  /// Reading a window again returns its page again.
  List<List<HealthWorkout>> workoutPages = const [];
  int _routeConsentDeniedCount = 0;

  /// Reported as [historyLimit] after a read whose start is before
  /// [historyLimitedBefore].
  HealthHistoryLimit limitOfOlderReads = HealthHistoryLimit.none;
  DateTime? historyLimitedBefore;
  HealthHistoryLimit _historyLimit = HealthHistoryLimit.none;
  AppException? readWorkoutsError;

  /// Thrown only by the reads whose end is before [readErrorsBefore].
  DateTime? readErrorsBefore;

  /// Returned by [workoutChangesToken]; each call takes the next one.
  List<String> changesTokens = const ['token-1'];

  /// Returned by [workoutChangesSince], by token; a missing token throws.
  Map<String, HealthWorkoutChanges> changesByToken = {};

  bool backgroundReadAccess = true;

  /// What [requestBackgroundReadAccess] grants.
  bool backgroundReadAccessOnRequest = true;

  bool historyAccess = false;

  /// What [requestHistoryAccess] grants.
  bool historyAccessOnRequest = true;

  // Call counters
  int getSdkStatusCallCount = 0;
  int workoutChangesTokenCallCount = 0;
  int requestBackgroundReadAccessCallCount = 0;
  final List<String> changesSinceTokens = [];
  int readWorkoutsCallCount = 0;
  int installHealthConnectCallCount = 0;

  // Last arguments passed to readWorkouts
  DateTime? lastReadStart;

  /// Source ids the `exclude` callback of readWorkouts left out.
  final List<String> excludedSourceIds = [];
  DateTime? lastReadEnd;
  final List<({DateTime start, DateTime end})> readWindows = [];

  // Programmable setters
  set sdkStatus(HealthSdkStatus value) => _sdkStatus = value;
  set workouts(List<HealthWorkout> value) => _workouts = value;
  set routeConsentDeniedCountValue(int value) =>
      _routeConsentDeniedCount = value;

  @override
  int get routeConsentDeniedCount => _routeConsentDeniedCount;

  @override
  HealthHistoryLimit get historyLimit => _historyLimit;

  @override
  Future<HealthSdkStatus> getSdkStatus() async {
    getSdkStatusCallCount++;
    return _sdkStatus;
  }

  @override
  Future<void> installHealthConnect() async {
    installHealthConnectCallCount++;
  }

  @override
  Future<List<HealthWorkout>> readWorkouts({
    required DateTime start,
    required DateTime end,
    Future<bool> Function(String sourceId)? exclude,
  }) async {
    readWorkoutsCallCount++;
    lastReadStart = start;
    lastReadEnd = end;
    readWindows.add((start: start, end: end));
    final limitedBefore = historyLimitedBefore;
    _historyLimit = limitedBefore != null && start.isBefore(limitedBefore)
        ? limitOfOlderReads
        : HealthHistoryLimit.none;
    if (readWorkoutsError case final error?
        when readErrorsBefore == null || end.isBefore(readErrorsBefore!)) {
      throw error;
    }
    final List<HealthWorkout> page;
    if (workoutPages.isNotEmpty) {
      final windows = readWindows.toSet().toList();
      final index = windows
          .indexOf((start: start, end: end))
          .clamp(0, workoutPages.length - 1);
      page = workoutPages[index];
    } else {
      page = _workouts;
    }
    final result = <HealthWorkout>[];
    for (final workout in page) {
      if (exclude != null && await exclude(workout.sourceId)) {
        excludedSourceIds.add(workout.sourceId);
      } else {
        result.add(workout);
      }
    }
    return List.unmodifiable(result);
  }

  @override
  Future<String> workoutChangesToken() async {
    final token =
        changesTokens[workoutChangesTokenCallCount.clamp(
          0,
          changesTokens.length - 1,
        )];
    workoutChangesTokenCallCount++;
    return token;
  }

  @override
  Future<HealthWorkoutChanges> workoutChangesSince(String token) async {
    changesSinceTokens.add(token);
    final changes = changesByToken[token];
    if (changes == null) {
      throw StateError('No changes programmed for token $token');
    }
    return changes;
  }

  /// Thrown by [hasBackgroundReadAccess] when set.
  Object? backgroundReadAccessError;

  @override
  Future<bool> hasBackgroundReadAccess() async {
    if (backgroundReadAccessError case final error?) {
      Error.throwWithStackTrace(error, StackTrace.current);
    }
    return backgroundReadAccess;
  }

  @override
  Future<bool> requestBackgroundReadAccess() async {
    requestBackgroundReadAccessCallCount++;
    backgroundReadAccess = backgroundReadAccessOnRequest;
    return backgroundReadAccess;
  }

  @override
  Future<bool> hasHistoryAccess() async => historyAccess;

  @override
  Future<bool> requestHistoryAccess() async =>
      historyAccess = historyAccessOnRequest;
}
