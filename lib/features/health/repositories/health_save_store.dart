import 'package:endurain/features/health/models/health_pending_save.dart';

/// The recordings waiting to be saved to Health. A recording is listed only
/// while its save is pending.
abstract class HealthSaveStore {
  /// Adds [activityId] as pending; a recording already pending keeps its
  /// state.
  Future<void> add(String activityId);

  Future<bool> contains(String activityId);

  /// The pending saves, oldest first.
  Future<List<HealthPendingSave>> list();

  /// Records a failed attempt of [activityId]: [attemptCount] failures so
  /// far, retried no earlier than [nextAttemptAt].
  Future<void> recordFailure(
    String activityId, {
    required int attemptCount,
    required DateTime nextAttemptAt,
  });

  Future<void> remove(String activityId);

  Future<void> deleteAll();
}
