import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health/models/health_workout_save.dart';

/// Saves workouts to Apple Health or Health Connect.
///
/// Implementations never log coordinates or device identifiers.
abstract class HealthWorkoutSaveAdapter {
  /// Whether this device has a Health store to save to: Health Connect may
  /// be missing on Android.
  ///
  /// Throws when that cannot be told.
  Future<bool> isAvailable();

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
  Future<bool> isAvailable() async => false;

  @override
  Future<bool> hasHeartRate({
    required DateTime start,
    required DateTime end,
  }) async => false;

  @override
  Future<void> save(HealthWorkoutSave workout) async =>
      throw const AppException(AppErrorCode.healthUnavailable);
}
