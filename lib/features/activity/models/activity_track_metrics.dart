/// The metrics of a finished track, equal to the ones the Endurain server
/// computes from the GPX uploaded for it.
class ActivityTrackMetrics {
  const ActivityTrackMetrics({
    required this.distanceMeters,
    required this.elapsedSeconds,
    required this.movingDurationSeconds,
    required this.averageSpeedMetersPerSecond,
    required this.maxSpeedMetersPerSecond,
    required this.elevationGainMeters,
    required this.averageHeartRateBpm,
    required this.averagePowerWatts,
    required this.averageCadenceRpm,
  });

  /// Distance covered while moving, rounded to a whole metre.
  final double distanceMeters;

  /// Time from the first to the last fix, pauses included.
  final double elapsedSeconds;

  /// Time spent moving, or [elapsedSeconds] when nothing moved.
  final double movingDurationSeconds;

  /// Distance over [movingDurationSeconds], or `null` without a distance.
  final double? averageSpeedMetersPerSecond;

  /// Highest mean speed over five seconds, or `null` without a distance.
  final double? maxSpeedMetersPerSecond;

  /// Total ascent rounded to a whole metre, or `null` when no fix carried a
  /// valid elevation.
  final double? elevationGainMeters;

  /// Mean heart rate over time, or `null` without a reading.
  final int? averageHeartRateBpm;

  /// Mean power over time, coasting included, or `null` without a reading.
  final int? averagePowerWatts;

  /// Mean cadence over the time it was above zero, or `null` without one.
  ///
  /// In the unit the sensor reports. For a run the server doubles it, as it
  /// expects the rate of one leg.
  final int? averageCadenceRpm;
}
