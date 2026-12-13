import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health/models/health_workout_save.dart';

/// Saves workouts to Apple Health or Health Connect.
///
/// Implementations never log coordinates or device identifiers.
abstract class HealthWorkoutSaveAdapter {
  /// Whether this platform has a Health store to save to.
  bool get isSupported;

  /// Whether the app may save workouts, routes, distance and heart rate.
  /// False when it cannot tell (Health Connect missing).
  Future<bool> hasWriteAccess();

  /// Asks the user for access to save workouts and returns whether it was
  /// granted. False when the request cannot be shown.
  Future<bool> requestWriteAccess();

  /// Whether Health has heart rate readings between [start] and [end], from
  /// any source.
  ///
  /// Throws when it cannot be read.
  Future<bool> hasHeartRate({required DateTime start, required DateTime end});

  /// Saves [workout], replacing the one saved before for the same id.
  ///
  /// Throws [AppException] with [AppErrorCode.healthPermissionDenied] when
  /// access was taken away, [AppErrorCode.healthUnavailable] when there is no
  /// Health store, and [AppErrorCode.healthSaveFailed] otherwise.
  Future<void> save(HealthWorkoutSave workout);
}

/// [HealthWorkoutSaveAdapter] for platforms without a Health store.
class UnsupportedHealthWorkoutSaveAdapter implements HealthWorkoutSaveAdapter {
  const UnsupportedHealthWorkoutSaveAdapter();

  @override
  bool get isSupported => false;

  @override
  Future<bool> hasWriteAccess() async => false;

  @override
  Future<bool> requestWriteAccess() async => false;

  @override
  Future<bool> hasHeartRate({
    required DateTime start,
    required DateTime end,
  }) async => false;

  @override
  Future<void> save(HealthWorkoutSave workout) async =>
      throw const AppException(AppErrorCode.healthUnavailable);
}
