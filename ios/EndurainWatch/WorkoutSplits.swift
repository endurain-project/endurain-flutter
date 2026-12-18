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

    /// The Dart `SplitInterval.defaultsFor`: 5 km or 5 mi for a type of the
    /// cycling group, 1 km or 1 mi otherwise.
    static func defaults(for type: WatchActivityType, imperial: Bool) -> WatchSplitInterval {
        let units = type.group == .cycling ? 5.0 : 1.0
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

/// A lap the watch shows: its number from 1, the moving seconds it took and
/// the distance the watch measured in it, when it had one at both ends.
struct WorkoutLap: Equatable {
    let number: Int
    let seconds: Int
    let distanceMeters: Double?

    /// Where the running lap ends: the workout's moving seconds and distance
    /// now, or at its end.
    struct End: Equatable {
        let elapsedSeconds: Int
        let distanceMeters: Double?
    }

    /// The laps of [marks]: lap N runs from mark N-1 (the start, at 0 s and
    /// 0 m, before the first) to mark N, and with an [end] the running lap
    /// follows, from the last mark to it. A lap's seconds and metres are the
    /// differences of its ends, never below 0, and it has metres only when
    /// both ends have a distance. The Wear OS app's `watchLaps` is the same
    /// (`lapCases` in test/fixtures/lap_mark_vectors.json).
    static func laps(_ marks: [LapMarkData], end: End? = nil) -> [WorkoutLap] {
        var ends = marks.map { End(elapsedSeconds: $0.elapsedSeconds, distanceMeters: $0.distanceMeters) }
        if let end {
            ends.append(end)
        }
        var start = End(elapsedSeconds: 0, distanceMeters: 0)
        var laps: [WorkoutLap] = []
        for lapEnd in ends {
            var meters: Double?
            if let from = start.distanceMeters, let to = lapEnd.distanceMeters {
                meters = max(0, to - from)
            }
            laps.append(WorkoutLap(
                number: laps.count + 1,
                seconds: max(0, lapEnd.elapsedSeconds - start.elapsedSeconds),
                distanceMeters: meters
            ))
            start = lapEnd
        }
        return laps
    }
}

/// What the card over the metrics reports: a completed split or a lap just
/// marked.
enum WorkoutCardAlert: Equatable {
    case split(WorkoutSplitAlert)
    case lap(WorkoutLap)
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

    init(_ alert: WorkoutLap, imperial: Bool, locale: Locale = .current) {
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
