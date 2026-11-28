import CoreLocation

extension MovementSample {
    /// The auto-pause detector's view of a Core Location fix recorded at
    /// [millis]. A negative speed or accuracy means Core Location has none.
    init(_ location: CLLocation, millis: Int64) {
        self.init(
            timestampMillis: millis,
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude,
            speedMetersPerSecond: location.speed >= 0 ? location.speed : nil,
            horizontalAccuracyMeters: location.horizontalAccuracy >= 0
                ? location.horizontalAccuracy
                : nil
        )
    }
}
