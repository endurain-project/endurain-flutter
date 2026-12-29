/// Lifecycle of the app's connection to a single external sensor.
///
/// The UI layer maps these to localized status text; the sensor layer never
/// emits user-facing strings.
enum SensorConnectionStatus {
  /// No sensor connected and no attempt in progress.
  disconnected,

  /// A connection attempt to a device the user chose is underway.
  connecting,

  /// Connected and receiving measurements.
  connected,

  /// The sensor layer is looking for the remembered sensor on its own, during
  /// an attempt or between two. The user can scan or connect meanwhile.
  reconnecting,

  /// The last connection attempt the user made failed.
  failed,
}
