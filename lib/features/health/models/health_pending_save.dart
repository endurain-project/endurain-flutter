/// A recording waiting to be saved to Health.
class HealthPendingSave {
  const HealthPendingSave({
    required this.activityId,
    required this.attemptCount,
    this.nextAttemptAt,
  });

  /// The local activity id of the recording.
  final String activityId;

  /// Consecutive failed attempts so far.
  final int attemptCount;

  /// When the next attempt may run after a failure; none when it may run now.
  final DateTime? nextAttemptAt;
}
