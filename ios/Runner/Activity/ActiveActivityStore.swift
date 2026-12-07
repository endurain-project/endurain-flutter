import Foundation

/// What the recorder reads from the store to (re)start collecting, taken in
/// one call.
struct CollectionSnapshot {
    let session: ActiveActivitySessionData?
    let lastPoint: RecordedActivityPointData?
    let pointCount: Int
    let announcementState: AnnouncementStateData?
}

/// File-backed store for the in-progress activity recording on iOS.
///
/// Mirrors the Android `ActiveActivityStore` and the Dart active store layout.
/// All files live under app-private application support storage
/// (`Library/Application Support/activity_records/active/`) which matches the
/// path returned by `path_provider`'s `getApplicationSupportDirectory()` so the
/// Dart and native sides agree on the location. Never writes to shared or
/// publicly visible storage.
///
/// An actor, so its file work runs off the main thread, one call at a time.
/// Every method is synchronous inside the actor, so each read-modify-write is
/// atomic. The order of calls across recorder operations comes from
/// `ActivityRecorderPipeline`, which is the only caller besides tests. Never
/// calls main-actor code: failures are thrown, and the pipeline reports them.
actor ActiveActivityStore {
    static let shared = ActiveActivityStore()

    private let fileManager = FileManager.default

    private let activeDirectory: URL
    private let pointsLog: ActivePointsLog
    private let directoryRemover: @Sendable (URL) throws -> Void
    private let sessionWriter: @Sendable (Data, URL) throws -> Void

    /// Identifies one version of the session file. Every write replaces the
    /// file atomically (new inode, new modification time), so a change by any
    /// writer, including Dart, shows up here without reading the file.
    private struct FileStamp: Equatable {
        let fileNumber: UInt64
        let modified: Date
        let size: UInt64
    }

    /// The last session read from or written to disk, valid while the file
    /// still has [cachedStamp]. Spares the per-fix disk read and decode.
    private var cachedSession: ActiveActivitySessionData?
    private var cachedStamp: FileStamp?

    enum StoreError: Error {
        case unencodableSession
    }

    enum SensorError: Error {
        case invalidSession
    }

    init(
        activeDirectory: URL? = nil,
        directoryRemover: @escaping @Sendable (URL) throws -> Void = { url in
            try FileManager.default.removeItem(at: url)
        },
        sessionWriter: @escaping @Sendable (Data, URL) throws -> Void = { data, url in
            try data.write(to: url, options: .atomic)
        }
    ) {
        let directory = activeDirectory
            ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("activity_records", isDirectory: true)
                .appendingPathComponent("active", isDirectory: true)
        self.activeDirectory = directory
        self.pointsLog = ActivePointsLog(
            file: directory.appendingPathComponent("points.jsonl", isDirectory: false)
        )
        self.directoryRemover = directoryRemover
        self.sessionWriter = sessionWriter
    }

    private var sessionFile: URL {
        return activeDirectory.appendingPathComponent("session.json", isDirectory: false)
    }

    private var sensorFile: URL {
        return activeDirectory.appendingPathComponent("sensors.jsonl", isDirectory: false)
    }

    private var announcementFile: URL {
        return activeDirectory.appendingPathComponent("announcement.json", isDirectory: false)
    }

    /// The files are only touched on this actor's executor, never on the
    /// main thread; checked in debug builds at every file access.
    private func assertOffMainThread() {
        #if DEBUG
        dispatchPrecondition(condition: .notOnQueue(.main))
        #endif
    }

    private func ensureDirectory() throws {
        if !fileManager.fileExists(atPath: activeDirectory.path) {
            try fileManager.createDirectory(
                at: activeDirectory,
                withIntermediateDirectories: true
            )
        }
    }

    /// Replaces the session file with [session]. Throws on I/O failure.
    func saveSession(_ session: ActiveActivitySessionData) throws {
        assertOffMainThread()
        guard let data = session.toJsonString()?.data(using: .utf8) else {
            throw StoreError.unencodableSession
        }
        try ensureDirectory()
        try sessionWriter(data, sessionFile)
        remember(session)
    }

    func loadSession() -> ActiveActivitySessionData? {
        assertOffMainThread()
        let stamp = sessionFileStamp()
        if let stamp, stamp == cachedStamp, let cachedSession {
            return cachedSession
        }
        guard
            let data = try? Data(contentsOf: sessionFile),
            let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else {
            return pointsLog.orphanedSession()
        }
        guard let session = ActiveActivitySessionData.fromJson(object) else {
            return pointsLog.orphanedSession()
        }
        cachedSession = session
        cachedStamp = stamp
        return session
    }

    /// The session, the last point, the point count and the announcement
    /// state, for a collection (re)start.
    func collectionSnapshot() -> CollectionSnapshot {
        return CollectionSnapshot(
            session: loadSession(),
            lastPoint: lastPoint(),
            pointCount: pointCount(),
            announcementState: loadAnnouncementState()
        )
    }

    /// Caches [session] as the content of the session file just written. If
    /// another writer replaced the file in between, the stamp differs on the
    /// next read and the file is read again.
    private func remember(_ session: ActiveActivitySessionData) {
        cachedSession = session
        cachedStamp = sessionFileStamp()
    }

    private func sessionFileStamp() -> FileStamp? {
        guard
            let attributes = try? fileManager.attributesOfItem(atPath: sessionFile.path),
            let modified = attributes[.modificationDate] as? Date,
            let size = attributes[.size] as? NSNumber,
            let fileNumber = attributes[.systemFileNumber] as? NSNumber
        else {
            return nil
        }
        return FileStamp(
            fileNumber: fileNumber.uint64Value,
            modified: modified,
            size: size.uint64Value
        )
    }

    func hasRecoverableData() -> Bool {
        assertOffMainThread()
        guard let files = try? fileManager.contentsOfDirectory(
            at: activeDirectory,
            includingPropertiesForKeys: nil
        ) else {
            return false
        }
        return !files.isEmpty
    }

    /// Appends already-validated points to the JSONL file. Throws on I/O
    /// failure so callers can surface a typed recorder failure.
    func appendPoints(_ points: [RecordedActivityPointData]) throws {
        assertOffMainThread()
        if points.isEmpty {
            return
        }
        try ensureDirectory()
        try pointsLog.append(points)
    }

    func appendSensorSample(_ sample: RecordedSensorSampleData, localSessionId: String) throws {
        assertOffMainThread()
        guard let session = loadSession(),
              session.localSessionId == localSessionId,
              session.status == ActiveActivitySessionData.statusRecording else {
            throw SensorError.invalidSession
        }
        var payload = try JSONSerialization.data(withJSONObject: sample.toMap())
        payload.append(10)
        try appendLogData(payload, to: sensorFile)
    }

    func readSensorSamples(localSessionId: String) throws -> [RecordedSensorSampleData] {
        assertOffMainThread()
        guard loadSession()?.localSessionId == localSessionId else {
            throw SensorError.invalidSession
        }
        guard fileManager.fileExists(atPath: sensorFile.path) else {
            return []
        }
        let content = try String(contentsOf: sensorFile, encoding: .utf8)
        return content.split(separator: "\n").compactMap { line in
            guard let data = String(line).data(using: .utf8),
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                return nil
            }
            return RecordedSensorSampleData.fromJson(json)
        }
    }

    /// Reads up to `limit` persisted points, skipping malformed lines,
    /// returning entries at or after `sinceOffset` (counted across valid
    /// points only).
    func readPoints(sinceOffset: Int = 0, limit: Int = Int.max) throws -> [RecordedActivityPointData] {
        assertOffMainThread()
        return try pointsLog.read(sinceOffset: sinceOffset, limit: limit)
    }

    func pointCount() -> Int {
        assertOffMainThread()
        return pointsLog.count()
    }

    func lastPoint() -> RecordedActivityPointData? {
        assertOffMainThread()
        return pointsLog.last()
    }

    /// Removes every file of the recording. Throws when they cannot be
    /// removed, and keeps them.
    func clear() throws {
        assertOffMainThread()
        cachedSession = nil
        cachedStamp = nil
        if fileManager.fileExists(atPath: activeDirectory.path) {
            try directoryRemover(activeDirectory)
        }
    }

    /// Persists the audio-announcement config + progress for the active
    /// recording. Lives inside the same active-recording directory as the
    /// session/points files, so `clear()` removes it too and
    /// `hasRecoverableData()` keeps working unchanged.
    @discardableResult
    func saveAnnouncementState(_ state: AnnouncementStateData) -> Bool {
        assertOffMainThread()
        guard let json = state.toJsonString() else { return false }
        do {
            try ensureDirectory()
            try json.data(using: .utf8)?.write(to: announcementFile, options: .atomic)
            return true
        } catch {
            // Losing this write only risks a duplicate or skipped
            // announcement on the next fix, never the recorded track.
            return false
        }
    }

    /// Returns the persisted announcement state, or `nil` when absent/corrupt.
    func loadAnnouncementState() -> AnnouncementStateData? {
        assertOffMainThread()
        guard
            let data = try? Data(contentsOf: announcementFile),
            let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else {
            return nil
        }
        return AnnouncementStateData.fromJson(object)
    }
}
