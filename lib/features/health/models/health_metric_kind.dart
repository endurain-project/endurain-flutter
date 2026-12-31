/// A kind of daily health data the import sends, each one record per day and
/// app.
///
/// The names are those of the lists of `POST /health/import`, of the ledger's
/// `kind` column and of the native channel (`HealthDailyDataChannel`).
enum HealthMetricKind {
  steps,

  /// A night, with its stages and the vital signs measured during it.
  sleep,

  /// The last weight of a day, with body fat and body water.
  weight,

  /// The water drunk in a day.
  water,
}
