import 'package:endurain/features/health/models/health_pending_save.dart';
import 'package:endurain/features/health/repositories/health_save_store.dart';

/// In-memory [HealthSaveStore] for widget tests, where sqflite cannot run.
class FakeHealthSaveStore implements HealthSaveStore {
  final Map<String, HealthPendingSave> _pending = {};

  @override
  Future<void> add(String activityId) async {
    _pending.putIfAbsent(
      activityId,
      () => HealthPendingSave(activityId: activityId, attemptCount: 0),
    );
  }

  @override
  Future<bool> contains(String activityId) async =>
      _pending.containsKey(activityId);

  @override
  Future<List<HealthPendingSave>> list() async => _pending.values.toList();

  @override
  Future<void> recordFailure(
    String activityId, {
    required int attemptCount,
    required DateTime nextAttemptAt,
  }) async {
    _pending[activityId] = HealthPendingSave(
      activityId: activityId,
      attemptCount: attemptCount,
      nextAttemptAt: nextAttemptAt,
    );
  }

  @override
  Future<void> remove(String activityId) async => _pending.remove(activityId);

  @override
  Future<void> deleteAll() async => _pending.clear();
}
