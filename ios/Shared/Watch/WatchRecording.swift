import Foundation

/// Timing state of a workout being recorded on the watch.
///
/// Persisted on every pause and resume, so a session interrupted by a crash
/// can still be finished with the right duration. Each resume starts a new
/// segment, matching the phone recorders, so a pause shows as a track break.
/// It also keeps the auto-pause setting the workout started with, so a
/// recovered workout behaves as it did and the handoff reports it.
struct WatchRecording: Codable, Equatable {
    let sessionId: String
    let activityType: WatchActivityType
    let startedAt: Date
    let autoPause: WatchAutoPauseSettings
    private(set) var segmentIndex: Int = 0

    /// Active time accumulated before the current run of the clock.
    private(set) var activeSecondsBeforeCurrentRun: TimeInterval = 0

    /// When the clock last started; nil while paused.
    private(set) var currentRunStartedAt: Date?

    /// Whether the current pause was made by auto-pause rather than the user.
    /// Only such a pause is ended by movement.
    private(set) var pausedAutomatically = false

    init(
        sessionId: String,
        activityType: WatchActivityType,
        startedAt: Date,
        autoPause: WatchAutoPauseSettings = .disabled
    ) {
        self.sessionId = sessionId
        self.activityType = activityType
        self.startedAt = startedAt
        self.autoPause = autoPause
        self.currentRunStartedAt = startedAt
    }

    /// Reads a saved recording. One saved before workouts kept the auto-pause
    /// setting ran without it, so it decodes with auto-pause off.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        sessionId = try container.decode(String.self, forKey: .sessionId)
        activityType = try container.decode(WatchActivityType.self, forKey: .activityType)
        startedAt = try container.decode(Date.self, forKey: .startedAt)
        autoPause = try container.decodeIfPresent(WatchAutoPauseSettings.self, forKey: .autoPause)
            ?? .disabled
        segmentIndex = try container.decode(Int.self, forKey: .segmentIndex)
        activeSecondsBeforeCurrentRun = try container.decode(
            TimeInterval.self,
            forKey: .activeSecondsBeforeCurrentRun
        )
        currentRunStartedAt = try container.decodeIfPresent(Date.self, forKey: .currentRunStartedAt)
        pausedAutomatically = try container.decodeIfPresent(Bool.self, forKey: .pausedAutomatically)
            ?? false
    }

    var isPaused: Bool {
        return currentRunStartedAt == nil
    }

    /// Active (unpaused) seconds as of [date].
    func elapsedSeconds(at date: Date) -> TimeInterval {
        guard let runStart = currentRunStartedAt else {
            return activeSecondsBeforeCurrentRun
        }
        return activeSecondsBeforeCurrentRun + max(0, date.timeIntervalSince(runStart))
    }

    /// Stops the clock at [date]; [automatically] says auto-pause made the
    /// pause.
    mutating func pause(at date: Date, automatically: Bool = false) {
        guard !isPaused else { return }
        activeSecondsBeforeCurrentRun = elapsedSeconds(at: date)
        currentRunStartedAt = nil
        pausedAutomatically = automatically
    }

    mutating func resume(at date: Date) {
        guard isPaused else { return }
        currentRunStartedAt = date
        segmentIndex += 1
        pausedAutomatically = false
    }
}

/// One GPS fix recorded on the watch.
///
/// Serializes with the short keys of the Dart `RecordedActivityPoint`, so the
/// phone can hand the points to Dart unchanged.
struct WatchRecordedPoint: Equatable {
    let timestamp: Date
    let latitude: Double
    let longitude: Double
    let segmentIndex: Int
    var elevationMeters: Double?
    var horizontalAccuracyMeters: Double?
    var verticalAccuracyMeters: Double?
    var headingDegrees: Double?
    var speedMetersPerSecond: Double?
    var speedAccuracyMetersPerSecond: Double?
    var heartRateBpm: Int?

    func jsonObject() -> [String: Any] {
        var json: [String: Any] = [
            "t": WatchProtocol.timestamp(timestamp),
            "lat": latitude,
            "lon": longitude,
            "seg": segmentIndex,
        ]
        if let elevationMeters { json["ele"] = elevationMeters }
        if let horizontalAccuracyMeters { json["hAcc"] = horizontalAccuracyMeters }
        if let verticalAccuracyMeters { json["vAcc"] = verticalAccuracyMeters }
        if let headingDegrees { json["head"] = headingDegrees }
        if let speedMetersPerSecond { json["spd"] = speedMetersPerSecond }
        if let speedAccuracyMetersPerSecond { json["spdAcc"] = speedAccuracyMetersPerSecond }
        if let heartRateBpm { json["hr"] = heartRateBpm }
        return json
    }

    init(
        timestamp: Date,
        latitude: Double,
        longitude: Double,
        segmentIndex: Int,
        elevationMeters: Double? = nil,
        horizontalAccuracyMeters: Double? = nil,
        verticalAccuracyMeters: Double? = nil,
        headingDegrees: Double? = nil,
        speedMetersPerSecond: Double? = nil,
        speedAccuracyMetersPerSecond: Double? = nil,
        heartRateBpm: Int? = nil
    ) {
        self.timestamp = timestamp
        self.latitude = latitude
        self.longitude = longitude
        self.segmentIndex = segmentIndex
        self.elevationMeters = elevationMeters
        self.horizontalAccuracyMeters = horizontalAccuracyMeters
        self.verticalAccuracyMeters = verticalAccuracyMeters
        self.headingDegrees = headingDegrees
        self.speedMetersPerSecond = speedMetersPerSecond
        self.speedAccuracyMetersPerSecond = speedAccuracyMetersPerSecond
        self.heartRateBpm = heartRateBpm
    }

    init?(json: [String: Any]) {
        guard let time = json["t"] as? String,
              let timestamp = WatchProtocol.date(fromTimestamp: time),
              let latitude = Self.double(json["lat"]),
              let longitude = Self.double(json["lon"]),
              (-90...90).contains(latitude),
              (-180...180).contains(longitude)
        else {
            return nil
        }
        self.init(
            timestamp: timestamp,
            latitude: latitude,
            longitude: longitude,
            segmentIndex: (json["seg"] as? NSNumber)?.intValue ?? 0,
            elevationMeters: Self.double(json["ele"]),
            horizontalAccuracyMeters: Self.double(json["hAcc"]),
            verticalAccuracyMeters: Self.double(json["vAcc"]),
            headingDegrees: Self.double(json["head"]),
            speedMetersPerSecond: Self.double(json["spd"]),
            speedAccuracyMetersPerSecond: Self.double(json["spdAcc"]),
            heartRateBpm: (json["hr"] as? NSNumber)?.intValue
        )
    }

    private static func double(_ value: Any?) -> Double? {
        guard let number = value as? NSNumber else { return nil }
        let result = number.doubleValue
        return result.isFinite ? result : nil
    }
}

/// Durable copy of the workout being recorded on the watch: the timing state
/// in `recording.json` and the points appended to `points.jsonl`.
///
/// Lets a workout interrupted by a crash or a forced quit be resumed, or at
/// least finished and sent, instead of being lost.
final class WatchRecordingStore {
    let directory: URL
    private let fileManager = FileManager.default
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(directory: URL) {
        self.directory = directory
    }

    private var recordingURL: URL {
        return directory.appendingPathComponent("recording.json")
    }

    private var pointsURL: URL {
        return directory.appendingPathComponent("points.jsonl")
    }

    /// Starts a new recording, discarding any previous one.
    func begin(_ recording: WatchRecording) throws {
        clear()
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        try? WatchStorage.excludeFromBackup(directory)
        try update(recording)
        try Data().write(to: pointsURL, options: .atomic)
    }

    func update(_ recording: WatchRecording) throws {
        try encoder.encode(recording).write(to: recordingURL, options: .atomic)
    }

    func append(_ points: [WatchRecordedPoint]) throws {
        guard !points.isEmpty else { return }
        var lines = Data()
        for point in points {
            let line = try JSONSerialization.data(withJSONObject: point.jsonObject())
            lines.append(line)
            lines.append(0x0A)
        }
        if !fileManager.fileExists(atPath: pointsURL.path) {
            try Data().write(to: pointsURL, options: .atomic)
        }
        let handle = try FileHandle(forUpdating: pointsURL)
        defer { try? handle.close() }
        let end = try handle.seekToEnd()
        if end > 0 {
            // A crash can cut the last line short. Terminate it first, or the
            // new points would be glued onto it and lost with it on load.
            try handle.seek(toOffset: end - 1)
            if try handle.read(upToCount: 1) != Data([0x0A]) {
                lines.insert(0x0A, at: 0)
            }
            try handle.seekToEnd()
        }
        try handle.write(contentsOf: lines)
        try handle.synchronize()
    }

    /// The unfinished recording and its points, or nil when there is none.
    /// A corrupt line (for example one cut short by a crash) is skipped.
    ///
    /// A `recording.json` that exists but cannot be read or decoded is
    /// unrecoverable (the timing state is lost), so it is cleared here, as
    /// the Wear OS store does: left on disk, it would be read and rejected at
    /// every launch, and its route would stay on the watch for nothing.
    func load() -> (recording: WatchRecording, points: [WatchRecordedPoint])? {
        guard fileManager.fileExists(atPath: recordingURL.path) else {
            return nil
        }
        guard let data = try? Data(contentsOf: recordingURL),
              let recording = try? decoder.decode(WatchRecording.self, from: data)
        else {
            clear()
            return nil
        }
        var points: [WatchRecordedPoint] = []
        if let contents = try? Data(contentsOf: pointsURL) {
            for line in contents.split(separator: 0x0A) where !line.isEmpty {
                guard let object = try? JSONSerialization.jsonObject(with: Data(line)),
                      let json = object as? [String: Any],
                      let point = WatchRecordedPoint(json: json)
                else {
                    continue
                }
                points.append(point)
            }
        }
        return (recording, points)
    }

    func clear() {
        if fileManager.fileExists(atPath: directory.path) {
            try? fileManager.removeItem(at: directory)
        }
    }
}
