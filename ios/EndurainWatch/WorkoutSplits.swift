import Foundation

// Split alerts follow the phone's split settings (the Dart `SplitInterval`)
// and alert from the distance and moving time the metrics page shows, pinned
// by test/fixtures/watch_split_vectors.json.

/// A split the workout just completed.
struct WorkoutSplitAlert: Equatable {
    let splitIndex: Int
    let unit: WatchSplitInterval.Unit
    /// What the split took: seconds for a distance split, metres for a time
    /// split. Per split when one update crossed several.
    let value: Double
}

extension WatchSplitInterval {
    static let defaultDistanceMeters = 1000.0
    static let defaultTimeSeconds = 300
    static let minDistanceMeters = 100.0
    static let maxDistanceMeters = 50_000.0
    static let minTimeSeconds = 60
    static let maxTimeSeconds = 3600

    /// The split for [type] in the phone's [payload]
    /// (`WatchProtocol.keySplitIntervals`), or its default in miles with
    /// [imperial] when there is no payload, it is not JSON, or it leaves
    /// [type] out.
    static func resolve(for type: WatchActivityType, payload: String?, imperial: Bool) -> WatchSplitInterval {
        guard let data = payload?.data(using: .utf8),
              let intervals = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
              let entry = intervals[type.rawValue]
        else {
            return defaults(for: type, imperial: imperial)
        }
        return WatchSplitInterval(entry: entry)
    }

    /// The Dart `SplitInterval.defaultsFor`: 5 km or 5 mi for a ride, 1 km
    /// or 1 mi otherwise.
    static func defaults(for type: WatchActivityType, imperial: Bool) -> WatchSplitInterval {
        let units = type == .ride ? 5.0 : 1.0
        return WatchSplitInterval(
            unit: .distance,
            distanceMeters: units * (imperial ? WorkoutFormat.metersPerMile : 1000),
            timeSeconds: defaultTimeSeconds
        )
    }

    /// The Dart `SplitInterval.fromJson`: any unit but time is distance, a
    /// missing value takes its default and values are clamped to their
    /// range; an entry that is not an object is 1 km and 5 min.
    private init(entry: Any) {
        let object = entry as? [String: Any]
        let distance = object.flatMap { Self.number($0["distanceMeters"]) } ?? Self.defaultDistanceMeters
        let time = object.flatMap { Self.number($0["timeSeconds"]) } ?? Double(Self.defaultTimeSeconds)
        // The bounds are whole seconds, so clamping before dropping the
        // fraction matches Dart, which drops it first, and cannot overflow.
        self.init(
            unit: object?["unit"] as? String == Unit.time.rawValue ? .time : .distance,
            distanceMeters: min(max(distance, Self.minDistanceMeters), Self.maxDistanceMeters),
            timeSeconds: Int(min(max(time, Double(Self.minTimeSeconds)), Double(Self.maxTimeSeconds)))
        )
    }

    /// A JSON number; JSON booleans, which Foundation also reads as
    /// numbers, are not.
    private static func number(_ value: Any?) -> Double? {
        guard let number = value as? NSNumber,
              CFGetTypeID(number) != CFBooleanGetTypeID(),
              number.doubleValue.isFinite
        else {
            return nil
        }
        return number.doubleValue
    }
}

extension WatchSplitState {
    /// Moves on to the displayed [distanceMeters] and [movingSeconds] and
    /// returns the split they completed, if any. Neither value moves back: a
    /// smaller one is held at the last.
    ///
    /// The value on the other axis at the split's end is interpolated
    /// between the last update and this one, so the split reports when it
    /// closed rather than when the update came. When an update crosses
    /// several splits only the latest alerts, with the value per split.
    mutating func update(
        distanceMeters: Double,
        movingSeconds: Double,
        interval: WatchSplitInterval
    ) -> WorkoutSplitAlert? {
        let distance = max(distanceMeters, lastDistanceMeters)
        let seconds = max(movingSeconds, lastSeconds)
        defer {
            lastDistanceMeters = distance
            lastSeconds = seconds
        }
        let byDistance = interval.unit == .distance
        guard let crossing = AnnouncementThresholdCalculator.latestCrossing(
            intervalValue: byDistance ? interval.distanceMeters : Double(interval.timeSeconds),
            previousCumulative: byDistance ? lastDistanceMeters : lastSeconds,
            newCumulative: byDistance ? distance : seconds,
            lastAnnouncedIndex: splitIndex
        ) else {
            return nil
        }
        let fraction = crossing.interpolationFraction
        let splits = Double(crossing.thresholdIndex - splitIndex)
        let value: Double
        if byDistance {
            let boundary = lastSeconds + fraction * (seconds - lastSeconds)
            value = (boundary - boundarySeconds) / splits
            boundaryDistanceMeters = crossing.thresholdValue
            boundarySeconds = boundary
        } else {
            let boundary = lastDistanceMeters + fraction * (distance - lastDistanceMeters)
            value = (boundary - boundaryDistanceMeters) / splits
            boundaryDistanceMeters = boundary
            boundarySeconds = crossing.thresholdValue
        }
        splitIndex = crossing.thresholdIndex
        return WorkoutSplitAlert(splitIndex: splitIndex, unit: interval.unit, value: value)
    }
}

/// A Lap press the workout just marked: which lap it closed, how long it
/// took and, when the watch's distance covers it, how far it went.
struct WorkoutLapAlert: Equatable {
    let number: Int
    let seconds: Int
    /// The watch's distance over the lap; nil when the mark or the one before
    /// it has none.
    let distanceMeters: Double?

    /// The alert for [mark], the [number]th of the recording, after
    /// [previous] (nil for the first). A lap's time and distance run from the
    /// previous mark, or from 0 at the start.
    init(mark: LapMarkData, previous: LapMarkData?, number: Int) {
        self.number = number
        seconds = max(0, mark.elapsedSeconds - (previous?.elapsedSeconds ?? 0))
        if let end = mark.distanceMeters, previous == nil || previous?.distanceMeters != nil {
            distanceMeters = max(0, end - (previous?.distanceMeters ?? 0))
        } else {
            distanceMeters = nil
        }
    }
}

/// What the card over the metrics reports: a completed split or a lap just
/// marked.
enum WorkoutCardAlert: Equatable {
    case split(WorkoutSplitAlert)
    case lap(WorkoutLapAlert)
}

/// What the card over the metrics shows: "Split N" and the split's time, or
/// its distance for a time split; or "Lap N", the lap's time and, when known,
/// its distance. Written as the metrics page writes them.
struct WorkoutAlertCard: Equatable {
    let title: String
    let value: String
    /// What VoiceOver reads after the title.
    let spokenValue: String
    /// A second line under [value]; nil when the card has none.
    let detail: String?

    init(_ alert: WorkoutCardAlert, imperial: Bool, locale: Locale = .current) {
        switch alert {
        case .split(let split):
            self.init(split, imperial: imperial, locale: locale)
        case .lap(let lap):
            self.init(lap, imperial: imperial, locale: locale)
        }
    }

    init(_ alert: WorkoutSplitAlert, imperial: Bool, locale: Locale = .current) {
        title = String(localized: "Split \(alert.splitIndex)")
        detail = nil
        switch alert.unit {
        case .distance:
            value = WorkoutFormat.duration(alert.value)
            spokenValue = WorkoutFormat.spokenDuration(alert.value)
        case .time:
            value = WorkoutFormat.distance(alert.value, usesMiles: imperial, locale: locale)
            spokenValue = WorkoutFormat.spokenDistance(alert.value, usesMiles: imperial)
        }
    }

    init(_ alert: WorkoutLapAlert, imperial: Bool, locale: Locale = .current) {
        title = String(localized: "Lap \(alert.number)")
        let seconds = TimeInterval(alert.seconds)
        value = WorkoutFormat.duration(seconds)
        if let meters = alert.distanceMeters {
            detail = WorkoutFormat.distance(meters, usesMiles: imperial, locale: locale)
            spokenValue = "\(WorkoutFormat.spokenDuration(seconds)), "
                + WorkoutFormat.spokenDistance(meters, usesMiles: imperial)
        } else {
            detail = nil
            spokenValue = WorkoutFormat.spokenDuration(seconds)
        }
    }
}
