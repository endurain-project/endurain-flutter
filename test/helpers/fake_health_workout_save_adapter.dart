import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health/models/health_workout_save.dart';
import 'package:endurain/features/health/services/health_workout_save_adapter.dart';

/// Records what is asked of it; access and failures are set by the test.
class FakeHealthWorkoutSaveAdapter implements HealthWorkoutSaveAdapter {
  bool writeAccess = false;
  bool grantOnRequest = false;
  bool healthHasHeartRate = false;
  bool heartRateReadFails = false;
  AppException? saveError;
  int requests = 0;
  int attempts = 0;
  (DateTime, DateTime)? heartRateRange;
  final List<HealthWorkoutSave> saved = [];

  @override
  bool get isSupported => true;

  @override
  Future<bool> hasWriteAccess() async => writeAccess;

  @override
  Future<bool> requestWriteAccess() async {
    requests++;
    writeAccess = grantOnRequest;
    return writeAccess;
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
    final error = saveError;
    if (error != null) throw error;
    saved.add(workout);
  }
}
