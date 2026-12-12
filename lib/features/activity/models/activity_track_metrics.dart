/// The metrics of a finished track, equal to the ones the Endurain server
/// computes from the GPX uploaded for it.
class ActivityTrackMetrics {
  const ActivityTrackMetrics({
    required this.distanceMeters,
    required this.movingDurationSeconds,
    required this.averageSpeedMetersPerSecond,
    required this.maxSpeedMetersPerSecond,
    required this.elevationGainMeters,
  });

  /// Distance covered while moving, rounded to a whole metre.
  final double distanceMeters;

  /// Time spent moving, or the time from the first to the last fix when
  /// nothing moved.
  final double movingDurationSeconds;

  /// Distance over [movingDurationSeconds], or `null` without a distance.
  final double? averageSpeedMetersPerSecond;

  /// Highest mean speed over five seconds, or `null` without a distance.
  final double? maxSpeedMetersPerSecond;

  /// Total ascent rounded to a whole metre, or `null` when no fix carried a
  /// valid elevation.
  final double? elevationGainMeters;
}
