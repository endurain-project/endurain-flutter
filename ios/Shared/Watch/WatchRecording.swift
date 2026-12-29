import Foundation

/// Timing state of a workout being recorded on the watch.
///
/// Persisted on every pause and resume, so a session interrupted by a crash
/// can still be finished with the right duration. Each resume starts a new
/// segment, matching the phone recorders, so a pause shows as a track break.
/// It also keeps the auto-pause setting the workout started with, so a
/// recovered workout behaves as it did and the handoff reports it, and the
/// split it alerts at with how far its alerts got, so a recovered workout
/// keeps its interval and never alerts a split twice. The account signed in
/// on the phone when it started is kept too, so the handoff names that
/// account even after the phone switched. The Lap presses are kept as marks,
/// which the handoff reports.
struct WatchRecording: Codable, Equatable {
    let sessionId: String
    let activityType: WatchActivityType
    let startedAt: Date
    let autoPause: WatchAutoPauseSettings

    /// The split the workout alerts at, chosen when it started; nil for a
    /// recording saved before workouts alerted splits, which alerts none.
    let splitInterval: WatchSplitInterval?

    /// The account signed in on the phone when the workout started; nil when
    /// none was, or for a recording saved before workouts kept one.
    let account: WatchAccount?

    /// How far the split alerts got.
    private(set) var splitState = WatchSplitState()
    private(set) var segmentIndex: Int = 0

    /// Active time accumulated before the current run of the clock.
    private(set) var activeSecondsBeforeCurrentRun: TimeInterval = 0

    /// When the clock last started; nil while paused.
    private(set) var currentRunStartedAt: Date?

    /// Whether the current pause was made by auto-pause rather than the user.
    /// Only such a pause is ended by movement.
    private(set) var pausedAutomatically = false

    /// The pauses that ended, oldest first.
    private(set) var pauses: [DateInterval] = []

    /// When the current pause started; nil while running.
    private(set) var pausedAt: Date?

    /// The distance HealthKit last reported, in meters; nil until it did.
    /// Kept so a workout cut short by a crash still hands its distance over.
    private(set) var distanceMeters: Double?

    /// The Lap presses the rule accepted, oldest first.
    private(set) var laps: [LapMarkData] = []

    init(
        sessionId: String,
        activityType: WatchActivityType,
        startedAt: Date,
        autoPause: WatchAutoPauseSettings = .disabled,
        splitInterval: WatchSplitInterval? = nil,
        account: WatchAccount? = nil
    ) {
        self.sessionId = sessionId
        self.activityType = activityType
        self.startedAt = startedAt
        self.autoPause = autoPause
        self.splitInterval = splitInterval
        self.account = account
        self.currentRunStartedAt = startedAt
    }

    /// Reads a saved recording. One saved before workouts kept the auto-pause
    /// setting ran without it, so it decodes with auto-pause off; one saved
    /// before they kept their pause history decodes without it, one saved
    /// before they kept their distance decodes without a distance, one saved
    /// before they alerted splits decodes without a split interval, and one
    /// saved before they kept an account decodes without one, and one saved
    /// before they marked laps decodes without any.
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
        pauses = try container.decodeIfPresent([DateInterval].self, forKey: .pauses) ?? []
        pausedAt = try container.decodeIfPresent(Date.self, forKey: .pausedAt)
        distanceMeters = try container.decodeIfPresent(Double.self, forKey: .distanceMeters)
        splitInterval = try container.decodeIfPresent(WatchSplitInterval.self, forKey: .splitInterval)
        splitState = try container.decodeIfPresent(WatchSplitState.self, forKey: .splitState)
            ?? WatchSplitState()
        account = try container.decodeIfPresent(WatchAccount.self, forKey: .account)
        laps = try container.decodeIfPresent([LapMarkData].self, forKey: .laps) ?? []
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

    /// Whether the clock ran at [date]: not before the start, nor in a pause.
    func isRunning(at date: Date) -> Bool {
        guard date >= startedAt else { return false }
        if let pausedAt, date >= pausedAt { return false }
        return !pauses.contains { $0.start <= date && date < $0.end }
    }

    /// The segment the clock was in at [date], or nil when it did not run
    /// then: each pause that ended later had not yet started its new segment.
    func segmentIndex(at date: Date) -> Int? {
        guard isRunning(at: date) else { return nil }
        return segmentIndex - pauses.filter { date < $0.end }.count
    }

    mutating func noteDistance(_ meters: Double) {
        distanceMeters = meters
    }

    mutating func noteSplitState(_ state: WatchSplitState) {
        splitState = state
    }

    /// Marks a Lap press at [date] with the watch's [distanceMeters] then, and
    /// returns the mark; nil, and no mark, when `LapMarkRule` ignores the
    /// press. Its moving seconds are the whole seconds of `elapsedSeconds(at:)`,
    /// the clock the handoff's total comes from.
    mutating func lap(at date: Date, distanceMeters: Double?) -> LapMarkData? {
        guard let mark = LapMarkRule.next(
            previous: laps.last,
            startMillis: Int64((startedAt.timeIntervalSince1970 * 1000).rounded()),
            nowMillis: Int64((date.timeIntervalSince1970 * 1000).rounded()),
            elapsedSeconds: Int(elapsedSeconds(at: date)),
            distanceMeters: distanceMeters
        ) else {
            return nil
        }
        laps.append(mark)
        return mark
    }

    /// Stops the clock at [date]; [automatically] says auto-pause made the
    /// pause.
    mutating func pause(at date: Date, automatically: Bool = false) {
        guard !isPaused else { return }
        activeSecondsBeforeCurrentRun = elapsedSeconds(at: date)
        currentRunStartedAt = nil
        pausedAt = date
        pausedAutomatically = automatically
    }

    mutating func resume(at date: Date) {
        guard isPaused else { return }
        if let pausedAt {
            pauses.append(DateInterval(start: pausedAt, end: max(date, pausedAt)))
        }
        pausedAt = nil
        currentRunStartedAt = date
        segmentIndex += 1
        pausedAutomatically = false
    }
}

/// The split a watch workout alerts at, a distance or a time (the Dart
/// `SplitInterval`). The watch app chooses it (`WorkoutSplits.swift`).
struct WatchSplitInterval: Codable, Equatable {
    enum Unit: String, Codable {
        case distance
        case time
    }

    var unit: Unit
    var distanceMeters: Double
    var timeSeconds: Int
}

/// How far the split alerts of a watch workout got: the last split alerted,
/// the distance and moving time where it ended, and the last distance and
/// moving time seen. The watch app advances it (`WorkoutSplits.swift`).
struct WatchSplitState: Codable, Equatable {
    var splitIndex = 0
    var boundaryDistanceMeters = 0.0
    var boundarySeconds = 0.0
    var lastDistanceMeters = 0.0
    var lastSeconds = 0.0
}

/// One heart-rate reading of the workout, whether or not a GPS fix came with
/// it. Serializes as the `heartRate` entries of the handoff envelope.
struct WatchHeartRateReading: Equatable {
    let timestamp: Date
    let bpm: Int

    func jsonObject() -> [String: Any] {
        return [
            "t": WatchProtocol.timestamp(timestamp),
            "bpm": bpm,
        ]
    }

    init(timestamp: Date, bpm: Int) {
        self.timestamp = timestamp
        self.bpm = bpm
    }

    /// Reads a logged reading; the segment index that lines logged by
    /// earlier builds carry is ignored.
    init?(json: [String: Any]) {
        guard let time = json["t"] as? String,
              let timestamp = WatchProtocol.date(fromTimestamp: time),
              let bpm = (json["bpm"] as? NSNumber)?.intValue
        else {
            return nil
        }
        self.init(timestamp: timestamp, bpm: bpm)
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
/// in `recording.json`, the points appended to `points.jsonl` and the
/// heart-rate readings appended to `heartrate.jsonl`.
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

    private var heartRateURL: URL {
        return directory.appendingPathComponent("heartrate.jsonl")
    }

    /// Starts a new recording, discarding any previous one.
    func begin(_ recording: WatchRecording) throws {
        clear()
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        try? WatchStorage.excludeFromBackup(directory)
        try update(recording)
        try Data().write(to: pointsURL, options: .atomic)
        try Data().write(to: heartRateURL, options: .atomic)
    }

    func update(_ recording: WatchRecording) throws {
        try writeFileAtomically(encoder.encode(recording), to: recordingURL)
    }

    func append(_ points: [WatchRecordedPoint]) throws {
        try appendLines(points.map { $0.jsonObject() }, to: pointsURL)
    }

    private func appendLines(_ objects: [[String: Any]], to file: URL) throws {
        guard !objects.isEmpty else { return }
        var lines = Data()
        for object in objects {
            lines.append(try JSONSerialization.data(withJSONObject: object))
            lines.append(0x0A)
        }
        try appendLogData(lines, to: file)
    }

    /// The valid lines of a line-per-record file; a corrupt one is skipped.
    private func records(in file: URL) -> [[String: Any]] {
        guard let contents = try? Data(contentsOf: file) else { return [] }
        return contents.split(separator: 0x0A).compactMap { line in
            (try? JSONSerialization.jsonObject(with: Data(line))) as? [String: Any]
        }
    }

    func appendHeartRates(_ readings: [WatchHeartRateReading]) throws {
        try appendLines(readings.map { $0.jsonObject() }, to: heartRateURL)
    }

    /// The unfinished recording with its points and heart-rate readings, or
    /// nil when there is none. A corrupt line (for example one cut short by a
    /// crash) is skipped.
    ///
    /// A `recording.json` that exists but cannot be read or decoded is
    /// unrecoverable (the timing state is lost), so it is cleared here, as
    /// the Wear OS store does: left on disk, it would be read and rejected at
    /// every launch, and its route would stay on the watch for nothing.
    func load() -> (
        recording: WatchRecording,
        points: [WatchRecordedPoint],
        heartRates: [WatchHeartRateReading]
    )? {
        guard fileManager.fileExists(atPath: recordingURL.path) else {
            return nil
        }
        guard let data = try? Data(contentsOf: recordingURL),
              let recording = try? decoder.decode(WatchRecording.self, from: data)
        else {
            clear()
            return nil
        }
        return (
            recording,
            records(in: pointsURL).compactMap { WatchRecordedPoint(json: $0) },
            records(in: heartRateURL).compactMap { WatchHeartRateReading(json: $0) }
        )
    }

    func clear() {
        if fileManager.fileExists(atPath: directory.path) {
            try? fileManager.removeItem(at: directory)
        }
    }
}
