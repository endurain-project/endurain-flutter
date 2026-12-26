/// Whether the platform kept older workouts from an import read.
enum HealthHistoryLimit {
  /// The whole requested range was readable.
  none,

  /// Health Connect may have left out older workouts: without access to past
  /// data it shares only what is newer than 30 days before the user first
  /// gave the app access, and never tells that date. Reading further back may
  /// still return workouts.
  possible,

  /// Nothing older can be read: iOS 27 tells where the history the user lets
  /// the app read begins, and the read reached it.
  reached,
}
