class ActivityRecordingStats {
  const ActivityRecordingStats({
    required this.distanceMeters,
    required this.durationSeconds,
    this.averageSpeedMetersPerSecond,
    this.currentSpeedMetersPerSecond,
    this.currentHeartRateBpm,
    this.currentPowerWatts,
    this.currentCadenceRpm,
  });

  final double distanceMeters;
  final int durationSeconds;

  /// Mean of the per-point speeds derived from position deltas. The first
  /// point in each segment contributes zero. `null` when the recording holds
  /// no points.
  final double? averageSpeedMetersPerSecond;

  final double? currentSpeedMetersPerSecond;

  /// Most recent heart rate (bpm) stamped onto a track point, or `null` when no
  /// heart-rate source contributed to the recording. Surfaced live while
  /// recording.
  final int? currentHeartRateBpm;

  /// Most recent power (watts) stamped onto a track point, or `null` when no
  /// power source contributed to the recording. Surfaced live while recording.
  final int? currentPowerWatts;

  /// Most recent cadence (rpm) stamped onto a track point, or `null` when no
  /// cadence source contributed to the recording. Surfaced live while
  /// recording.
  final int? currentCadenceRpm;
}
