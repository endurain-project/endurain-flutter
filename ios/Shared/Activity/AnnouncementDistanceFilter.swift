import Foundation

/// A fix the announcer counts distance from, with the recording time at it.
struct AnnouncementFix: Equatable {
    let latitude: Double
    let longitude: Double
    let timeMillis: Int64
    let elapsedSeconds: Int

    func toMap() -> [String: Any] {
        return [
            "latitude": latitude,
            "longitude": longitude,
            "timeMillis": timeMillis,
            "elapsedSeconds": elapsedSeconds,
        ]
    }

    static func fromMap(_ map: [String: Any]?) -> AnnouncementFix? {
        guard
            let map,
            let latitude = JsonScalar.double(map["latitude"]),
            let longitude = JsonScalar.double(map["longitude"]),
            let timeMillis = (map["timeMillis"] as? NSNumber)?.int64Value,
            let elapsedSeconds = JsonScalar.int(map["elapsedSeconds"])
        else {
            return nil
        }
        return AnnouncementFix(
            latitude: latitude,
            longitude: longitude,
            timeMillis: timeMillis,
            elapsedSeconds: elapsedSeconds
        )
    }
}

/// The progress of `AnnouncementDistanceFilter` through one recording, saved
/// with the announcement state so a restarted recorder filters on where it was.
struct AnnouncementFilterState: Equatable {
    var inSegment = false
    /// The unsettled head of the current segment.
    var head: [AnnouncementFix] = []
    var headSettled = false
    var lastKept: AnnouncementFix?
    var drops = 0

    func toMap() -> [String: Any] {
        var map: [String: Any] = [
            "inSegment": inSegment,
            "head": head.map { $0.toMap() },
            "headSettled": headSettled,
            "drops": drops,
        ]
        if let lastKept {
            map["lastKept"] = lastKept.toMap()
        }
        return map
    }

    static func fromMap(_ map: [String: Any]?) -> AnnouncementFilterState {
        guard let map else {
            return AnnouncementFilterState()
        }
        let head = (map["head"] as? [[String: Any]] ?? []).compactMap { AnnouncementFix.fromMap($0) }
        return AnnouncementFilterState(
            inSegment: map["inSegment"] as? Bool ?? false,
            head: head,
            headSettled: map["headSettled"] as? Bool ?? false,
            lastKept: AnnouncementFix.fromMap(map["lastKept"] as? [String: Any]),
            drops: JsonScalar.int(map["drops"]) ?? 0
        )
    }
}

/// What the filter passes on: a new output segment, or a fix it keeps.
enum AnnouncementFilterEvent: Equatable {
    case startSegment
    case keep(AnnouncementFix)
}

/// Drops fixes that imply a speed the activity cannot reach, the way the Dart
/// `ActivityTrackOutlierFilter` cleans the track the screen measures, so the
/// announcer counts the same distance. Mirrors the Android
/// `AnnouncementDistanceFilter`; pinned with both by
/// test/fixtures/track_outlier_filter_vectors.json.
///
/// A bad first fix of a segment is judged against the two fixes after it, so
/// the head of a segment is held back until those arrive. The track never
/// ends here: fixes still held when the recording stops are never announced.
enum AnnouncementDistanceFilter {
    /// Step times shorter than this are counted as this long.
    private static let minIntervalSeconds = 1.0

    /// After this many drops in a row the next fix is kept, in a new segment if it still jumps.
    private static let maxConsecutiveDrops = 3

    struct Result: Equatable {
        let state: AnnouncementFilterState
        let events: [AnnouncementFilterEvent]
    }

    /// Ends the current segment and opens the next one.
    static func startSegment(_ state: AnnouncementFilterState, maxSpeed: Double) -> Result {
        var events: [AnnouncementFilterEvent] = []
        _ = settleHead(state, maxSpeed: maxSpeed, events: &events)
        events.append(.startSegment)
        return Result(state: AnnouncementFilterState(inSegment: true), events: events)
    }

    /// Adds the next fix of the current segment, opening one when none is.
    static func addFix(
        _ state: AnnouncementFilterState,
        _ fix: AnnouncementFix,
        maxSpeed: Double
    ) -> Result {
        var events: [AnnouncementFilterEvent] = []
        var current = state
        if !current.inSegment {
            let opened = startSegment(current, maxSpeed: maxSpeed)
            events += opened.events
            current = opened.state
        }
        if current.headSettled {
            let accepted = accept(current, fix, maxSpeed: maxSpeed, events: &events)
            return Result(state: accepted, events: events)
        }
        current.head.append(fix)
        let resolved = resolveHead(current, maxSpeed: maxSpeed, events: &events)
        return Result(state: resolved, events: events)
    }

    private static func resolveHead(
        _ state: AnnouncementFilterState,
        maxSpeed: Double,
        events: inout [AnnouncementFilterEvent]
    ) -> AnnouncementFilterState {
        var current = state
        while true {
            let head = current.head
            if head.count >= 2 && !exceeds(head[0], head[1], maxSpeed: maxSpeed) {
                break
            }
            if head.count < 3 {
                return current
            }
            if exceeds(head[1], head[2], maxSpeed: maxSpeed) {
                break
            }
            current.head.removeFirst()
        }
        return settleHead(current, maxSpeed: maxSpeed, events: &events)
    }

    private static func settleHead(
        _ state: AnnouncementFilterState,
        maxSpeed: Double,
        events: inout [AnnouncementFilterEvent]
    ) -> AnnouncementFilterState {
        guard !state.headSettled, let first = state.head.first else {
            return state
        }
        events.append(.keep(first))
        var settled = state
        settled.head = []
        settled.headSettled = true
        settled.lastKept = first
        for fix in state.head.dropFirst() {
            settled = accept(settled, fix, maxSpeed: maxSpeed, events: &events)
        }
        return settled
    }

    private static func accept(
        _ state: AnnouncementFilterState,
        _ candidate: AnnouncementFix,
        maxSpeed: Double,
        events: inout [AnnouncementFilterEvent]
    ) -> AnnouncementFilterState {
        var updated = state
        let jumps = state.lastKept.map { exceeds($0, candidate, maxSpeed: maxSpeed) } ?? false
        if state.drops < maxConsecutiveDrops && jumps {
            updated.drops += 1
            return updated
        }
        if jumps {
            events.append(.startSegment)
        }
        events.append(.keep(candidate))
        updated.lastKept = candidate
        updated.drops = 0
        return updated
    }

    private static func exceeds(
        _ from: AnnouncementFix,
        _ to: AnnouncementFix,
        maxSpeed: Double
    ) -> Bool {
        let seconds = Double(to.timeMillis - from.timeMillis) / 1000
        if seconds <= 0 {
            return false
        }
        let meters = GeodesicDistance.meters(
            lat1: from.latitude,
            lon1: from.longitude,
            lat2: to.latitude,
            lon2: to.longitude
        )
        return meters / max(seconds, minIntervalSeconds) > maxSpeed
    }
}
