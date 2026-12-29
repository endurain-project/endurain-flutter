import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/health/models/health_workout.dart';

/// What the importable list shows of a [HealthWorkout].
///
/// It holds no route or heart rate, so a list over years of workouts stays
/// small; the import reads them again for the selected workouts.
class HealthWorkoutSummary {
  HealthWorkoutSummary.of(HealthWorkout workout)
    : sourceId = workout.sourceId,
      type = workout.type,
      startedAt = workout.startedAt,
      endedAt = workout.endedAt,
      distanceMeters = workout.distanceMeters,
      hasRoute = workout.hasRoute,
      isImportable = workout.isImportable,
      routeMayArrive = workout.routeMayArrive;

  /// See [HealthWorkout.sourceId].
  final String sourceId;

  /// See [HealthWorkout.type].
  final ActivityType type;

  /// See [HealthWorkout.startedAt].
  final DateTime startedAt;

  /// See [HealthWorkout.endedAt].
  final DateTime endedAt;

  /// See [HealthWorkout.distanceMeters].
  final double? distanceMeters;

  /// See [HealthWorkout.hasRoute].
  final bool hasRoute;

  /// See [HealthWorkout.isImportable].
  final bool isImportable;

  /// See [HealthWorkout.routeMayArrive].
  final bool routeMayArrive;
}
