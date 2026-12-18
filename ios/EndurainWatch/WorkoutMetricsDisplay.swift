import Foundation

/// What the metrics page shows at a moment: elapsed time, pace or speed,
/// heart rate and distance, in the order the built-in workout apps use, and
/// at most one note below them.
///
/// Built from plain values so the tests can check what the page shows
/// without a running workout.
struct WorkoutMetricsDisplay: Equatable {
    struct Line: Equatable {
        var value: String
        var unit: String?
        /// False for a placeholder shown while the value is not known.
        var isKnown = true

        /// What VoiceOver reads after the line's label, such as "142 bpm".
        var spokenValue: String {
            guard isKnown else { return String(localized: "Not available") }
            return [value, unit].compactMap { $0 }.joined(separator: " ")
        }
    }

    /// One short line below the metrics; the most important one wins.
    enum Note: Equatable, CaseIterable {
        case saving
        case autoPaused
        /// Location access is off, so no route or pace is recorded.
        case locationOff
        case gpsAcquiring
        case gpsLost
        /// No heart rate ever arrived; Health access may be off.
        case heartRateMissing
        case heartRateUnavailable
    }

    struct State {
        var activityType: WatchActivityType
        var elapsedSeconds: TimeInterval
        var isRunning: Bool
        var isPausedAutomatically: Bool
        var isEnding: Bool
        var distanceMeters: Double?
        var speedMetersPerSecond: Double?
        var heartRateBpm: Int?
        /// Total kilocalories burned, resting and active.
        var caloriesKilocalories: Double?
        var gps: WorkoutSignal
        var heartRate: WorkoutSignal
        var isLocationDenied: Bool
    }

    /// The placeholder for a pace or heart rate not known.
    static let none = "--"
    static let paceNone = "--:--"

    let time: String
    let paceOrSpeed: Line
    let heartRate: Line
    let distance: Line
    let calories: Line
    let showsPace: Bool
    let note: Note?

    /// [alwaysOn] shows the time in whole minutes, as the always-on display
    /// refreshes once a minute.
    init(_ state: State, alwaysOn: Bool, imperial: Bool, locale: Locale = .current) {
        time = alwaysOn
            ? WorkoutFormat.durationInMinutes(state.elapsedSeconds)
            : WorkoutFormat.duration(state.elapsedSeconds)
        showsPace = state.activityType.showsPace
        // A paused workout is not moving.
        paceOrSpeed = Self.paceOrSpeed(
            state.isRunning ? state.speedMetersPerSecond : nil,
            showsPace: showsPace,
            imperial: imperial,
            locale: locale
        )
        heartRate = Line(
            value: state.heartRateBpm.map { "\($0)" } ?? Self.none,
            unit: String(localized: "bpm"),
            isKnown: state.heartRateBpm != nil
        )
        distance = Self.distance(state.distanceMeters, imperial: imperial, locale: locale)
        let calories = WorkoutFormat.calories(state.caloriesKilocalories, locale: locale)
        self.calories = Line(
            value: calories ?? Self.none,
            unit: String(localized: "kcal"),
            isKnown: calories != nil
        )
        note = Self.note(for: state)
    }

    /// The pace, or the speed of a ride, at [speed].
    static func paceOrSpeed(_ speed: Double?, showsPace: Bool, imperial: Bool, locale: Locale) -> Line {
        guard showsPace else {
            return Line(
                value: WorkoutFormat.speed(speed, imperial: imperial, locale: locale),
                unit: imperial ? String(localized: "mph") : String(localized: "km/h")
            )
        }
        let pace = WorkoutFormat.pace(speed, imperial: imperial)
        return Line(
            value: pace ?? Self.paceNone,
            unit: imperial ? String(localized: "/mi") : String(localized: "/km"),
            isKnown: pace != nil
        )
    }

    static func distance(_ meters: Double?, imperial: Bool, locale: Locale) -> Line {
        return Line(
            value: WorkoutFormat.distanceValue(meters, imperial: imperial, locale: locale),
            unit: imperial ? String(localized: "mi") : String(localized: "km")
        )
    }

    /// The note of the start countdown, while GPS warms up.
    static func countdownNote(gps: WorkoutSignal, isLocationDenied: Bool) -> Note? {
        if isLocationDenied { return .locationOff }
        return gps == .acquiring ? .gpsAcquiring : nil
    }

    private static func note(for state: State) -> Note? {
        if state.isEnding { return .saving }
        if state.isPausedAutomatically { return .autoPaused }
        if state.isLocationDenied { return .locationOff }
        // Sensors stop while paused, so their state says nothing then.
        guard state.isRunning else { return nil }
        switch state.gps {
        case .acquiring: return .gpsAcquiring
        case .lost: return .gpsLost
        case .available, .missing: break
        }
        switch state.heartRate {
        case .missing: return .heartRateMissing
        case .lost: return .heartRateUnavailable
        case .acquiring, .available: return nil
        }
    }
}

extension WorkoutMetricsDisplay.Note {
    var text: String {
        switch self {
        case .saving: return String(localized: "Saving…")
        case .autoPaused: return String(localized: "Auto-paused")
        case .locationOff: return String(localized: "No route or pace: location is off")
        case .gpsAcquiring: return String(localized: "Acquiring GPS…")
        case .gpsLost: return String(localized: "GPS signal lost")
        case .heartRateMissing: return String(localized: "No heart rate: check Health access")
        case .heartRateUnavailable: return String(localized: "Heart rate unavailable")
        }
    }
}

/// What the Laps page shows: the running lap's number, moving time and, when
/// the watch measured its distance, its average pace or speed and distance;
/// then the time of the lap before it, as on the Wear OS Laps page.
struct WorkoutLapDisplay: Equatable {
    let title: String
    let seconds: Int
    let time: String
    let showsPace: Bool
    /// Nil when the lap has no distance.
    let paceOrSpeed: WorkoutMetricsDisplay.Line?
    let distance: WorkoutMetricsDisplay.Line?
    /// "Last lap" and its time; nil during the first lap.
    let lastLap: String?

    /// Nil without [laps], whose last is the running lap.
    init?(laps: [WorkoutLap], activityType: WatchActivityType, imperial: Bool, locale: Locale = .current) {
        guard let lap = laps.last else { return nil }
        title = String(localized: "Lap \(lap.number)")
        seconds = lap.seconds
        time = WorkoutFormat.duration(TimeInterval(lap.seconds))
        showsPace = activityType.showsPace
        if let meters = lap.distanceMeters {
            paceOrSpeed = WorkoutMetricsDisplay.paceOrSpeed(
                lap.seconds > 0 ? meters / Double(lap.seconds) : nil,
                showsPace: showsPace,
                imperial: imperial,
                locale: locale
            )
            distance = WorkoutMetricsDisplay.distance(meters, imperial: imperial, locale: locale)
        } else {
            paceOrSpeed = nil
            distance = nil
        }
        lastLap = laps.dropLast().last.map {
            String(localized: "Last lap \(WorkoutFormat.duration(TimeInterval($0.seconds)))")
        }
    }
}
