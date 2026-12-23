class ActivityRecordingStats {
  const ActivityRecordingStats({
    required this.distanceMeters,
    required this.durationSeconds,
    this.averageSpeedMetersPerSecond,
    this.currentSpeedMetersPerSecond,
  });

  final double distanceMeters;
  final int durationSeconds;

  /// Mean of the per-point speeds derived from position deltas. The first
  /// point in each segment contributes zero. `null` when the recording holds
  /// no points.
  final double? averageSpeedMetersPerSecond;

  /// Speed over the last few seconds, from the distance covered. `null` until
  /// a segment holds two points.
  final double? currentSpeedMetersPerSecond;
}
