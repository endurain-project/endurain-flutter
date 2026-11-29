import CoreLocation
import Foundation

/// The state of a sensor the workout screens report on.
enum WorkoutSignal: Equatable {
    /// No reading yet: the sensor is still starting.
    case acquiring
    case available
    /// Readings arrived but stopped.
    case lost
    /// No reading ever arrived, long after the workout started. HealthKit
    /// does not tell an app whether its read access was denied, so for heart
    /// rate this is the only sign of it.
    case missing
}

/// Whether GPS fixes and heart-rate readings arrive, for the notes the
/// countdown and workout screens show (Wear OS gets the same from Health
/// Services availability).
///
/// Only times are kept: the state is worked out for the moment a screen
/// shows, so a sensor that goes quiet is noticed without a timer.
struct WorkoutSignals: Equatable {
    /// A GPS fix older than this means the signal is lost.
    static let gpsTimeout: TimeInterval = 10

    /// A heart-rate reading older than this means the sensor stopped.
    static let heartRateTimeout: TimeInterval = 30

    /// A workout with no heart-rate reading this long after it started has
    /// none, most likely because Health access to heart rate is off.
    static let heartRateMissingAfter: TimeInterval = 60

    private var lastFixAt: Date?
    /// When the workout first collected heart rate.
    private var heartRateFirstExpectedAt: Date?
    /// When the workout last started or resumed collecting heart rate.
    private var heartRateExpectedSince: Date?
    private var lastHeartRateAt: Date?

    /// Keeps the time of the newest fix accurate enough for the route.
    mutating func noteFixes(_ locations: [CLLocation]) {
        let usable = locations.filter(WorkoutSpeed.isUsable).map(\.timestamp)
        guard let newest = usable.max() else { return }
        lastFixAt = max(newest, lastFixAt ?? newest)
    }

    /// Heart rate is collected from [date]: the workout started or resumed.
    /// Readings stop while the workout is paused, so a resume restarts the
    /// wait for the next one.
    mutating func expectHeartRate(from date: Date) {
        heartRateExpectedSince = date
        if heartRateFirstExpectedAt == nil {
            heartRateFirstExpectedAt = date
        }
    }

    mutating func noteHeartRate(at date: Date) {
        lastHeartRateAt = max(date, lastHeartRateAt ?? date)
    }

    func gps(at now: Date) -> WorkoutSignal {
        guard let lastFixAt else { return .acquiring }
        return now.timeIntervalSince(lastFixAt) > Self.gpsTimeout ? .lost : .available
    }

    /// Acquiring before the workout collects heart rate.
    func heartRate(at now: Date) -> WorkoutSignal {
        guard let firstExpected = heartRateFirstExpectedAt,
              let since = heartRateExpectedSince
        else {
            return .acquiring
        }
        guard let lastHeartRateAt else {
            return now.timeIntervalSince(firstExpected) > Self.heartRateMissingAfter ? .missing : .acquiring
        }
        let quietSince = max(lastHeartRateAt, since)
        return now.timeIntervalSince(quietSince) > Self.heartRateTimeout ? .lost : .available
    }
}

/// The current speed, from the GPS fixes of the last few seconds.
///
/// Core Location's per-fix speed is noisy at walking pace; the mean over
/// [window] keeps the pace from jumping every second. Covers every activity
/// the watch records, which HealthKit's running and cycling speeds do not.
struct WorkoutSpeed: Equatable {
    static let window: TimeInterval = 5

    private var samples: [Sample] = []

    private struct Sample: Equatable {
        let at: Date
        let metersPerSecond: Double
    }

    /// Whether [location] is accurate enough to show or record: the route
    /// keeps the same fixes.
    static func isUsable(_ location: CLLocation) -> Bool {
        return location.horizontalAccuracy >= 0
            && location.horizontalAccuracy <= WorkoutRouteRecorder.maxHorizontalAccuracyMeters
    }

    mutating func add(_ locations: [CLLocation]) {
        let new = locations
            .filter { Self.isUsable($0) && $0.speed >= 0 }
            .map { Sample(at: $0.timestamp, metersPerSecond: $0.speed) }
        guard !new.isEmpty else { return }
        samples = (samples + new).sorted { $0.at < $1.at }
        let newest = samples[samples.count - 1].at
        samples.removeAll { newest.timeIntervalSince($0.at) > Self.window }
    }

    mutating func reset() {
        samples = []
    }

    /// The mean speed over the window ending at the newest fix, or nil when
    /// that fix is older than [WorkoutSignals.gpsTimeout] at [now].
    func metersPerSecond(at now: Date) -> Double? {
        guard let newest = samples.last,
              now.timeIntervalSince(newest.at) <= WorkoutSignals.gpsTimeout
        else {
            return nil
        }
        return samples.map(\.metersPerSecond).reduce(0, +) / Double(samples.count)
    }
}
