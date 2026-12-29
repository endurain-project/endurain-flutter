import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health/models/health_workout_save.dart';
import 'package:endurain/features/health/services/health_workout_save_adapter.dart';

/// Records what is asked of it; failures are set by the test.
class FakeHealthWorkoutSaveAdapter implements HealthWorkoutSaveAdapter {
  bool available = true;

  /// Makes [isAvailable] throw, as when the platform cannot be asked.
  bool availabilityFails = false;
  bool healthHasHeartRate = false;
  bool heartRateReadFails = false;
  AppException? saveError;

  /// Runs during each save, before it is recorded.
  Future<void> Function()? onSave;
  int attempts = 0;
  (DateTime, DateTime)? heartRateRange;
  final List<HealthWorkoutSave> saved = [];

  @override
  Future<bool> isAvailable() async {
    if (availabilityFails) throw StateError('no answer');
    return available;
  }

  @override
  Future<bool> hasHeartRate({
    required DateTime start,
    required DateTime end,
  }) async {
    heartRateRange = (start, end);
    if (heartRateReadFails) throw StateError('no read access');
    return healthHasHeartRate;
  }

  @override
  Future<void> save(HealthWorkoutSave workout) async {
    attempts++;
    await onSave?.call();
    final error = saveError;
    if (error != null) throw error;
    saved.add(workout);
  }
}
