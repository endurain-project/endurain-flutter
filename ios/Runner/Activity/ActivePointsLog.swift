import Foundation

/// Append-only, file-backed log of recorded points for the active recording,
/// one JSON point per line.
///
/// Mirrors the Android `ActivePointsLog`. Malformed lines are skipped
/// everywhere and never advance a read offset, so a single corrupt entry
/// cannot drop a real, still-pending point.
///
/// The point count, the first and last points and a byte offset every
/// `checkpointStride` valid points are cached (built by one full scan, then
/// extended on every append), so the recorder's bookkeeping and paged reads
/// do not re-parse the whole file. The cache is tied to the file's length
/// and modification date, so a write from elsewhere or a deletion makes it
/// rebuild.
///
/// Performs no locking; the owning `ActiveActivityStore` is main-actor
/// isolated and serializes every access.
final class ActivePointsLog {
    private struct Index {
        var length: UInt64
        var modified: Date
        var count: Int
        var first: RecordedActivityPointData?
        var last: RecordedActivityPointData?
        var endsWithNewline: Bool
        /// Byte offset of the line holding valid point `i * checkpointStride`.
        var checkpoints: [UInt64]

        mutating func add(_ point: RecordedActivityPointData, lineOffset: UInt64) {
            if count % ActivePointsLog.checkpointStride == 0 {
                checkpoints.append(lineOffset)
            }
            if first == nil {
                first = point
            }
            count += 1
            last = point
        }
    }

    static let checkpointStride = 64
    private static let readChunkBytes = 64 * 1024
    private static let newline: UInt8 = 10

    private let file: URL
    private let fileManager = FileManager.default
    private var index: Index?

    init(file: URL) {
        self.file = file
    }

    /// Appends `points` as one JSON line each. No-op for an empty list.
    /// Throws on I/O failure.
    func append(_ points: [RecordedActivityPointData]) throws {
        let lines = points.compactMap { $0.toJsonLine() }
        if lines.isEmpty {
            return
        }
        // A new file starts an empty cache, so a fresh recording never scans.
        let cached = fileManager.fileExists(atPath: file.path)
            ? currentIndex()
            : Index(
                length: 0, modified: Date(timeIntervalSince1970: 0), count: 0,
                first: nil, last: nil, endsWithNewline: true, checkpoints: []
            )
        index = nil
        var payload = Data()
        for line in lines {
            payload.append(contentsOf: Array((line + "\n").utf8))
        }
        try appendLogData(payload, to: file)
        // After a partial last line (a crash mid-write) the cache is rebuilt
        // by the next read.
        guard var extended = cached, extended.endsWithNewline else {
            return
        }
        var offset = extended.length
        for line in lines {
            if let point = RecordedActivityPointData.tryParseLine(line) {
                extended.add(point, lineOffset: offset)
            }
            offset += UInt64(line.utf8.count + 1)
        }
        guard let stamp = stamp(), stamp.length == offset else {
            return
        }
        extended.length = stamp.length
        extended.modified = stamp.modified
        index = extended
    }

    /// Reads up to `limit` stored points, skipping the first `sinceOffset`
    /// valid points, so a long track is read one page at a time. Lines
    /// before the closest checkpoint at or below `sinceOffset` are not
    /// parsed again.
    func read(sinceOffset: Int = 0, limit: Int = Int.max) throws -> [RecordedActivityPointData] {
        guard fileManager.fileExists(atPath: file.path), limit > 0 else {
            return []
        }
        let cached = try indexOrScan()
        guard let cached, sinceOffset < cached.count else {
            return []
        }
        let checkpoint = min(max(sinceOffset, 0) / Self.checkpointStride, cached.checkpoints.count - 1)
        var validIndex = checkpoint * Self.checkpointStride
        var result: [RecordedActivityPointData] = []
        _ = try forEachLine(from: cached.checkpoints[checkpoint]) { _, line in
            if let point = RecordedActivityPointData.tryParseLine(line) {
                if validIndex >= sinceOffset {
                    result.append(point)
                }
                validIndex += 1
            }
            return result.count < limit
        }
        return result
    }

    /// Counts only valid, parseable points so callers can compute offsets.
    func count() -> Int {
        return ((try? indexOrScan()) ?? nil)?.count ?? 0
    }

    /// The first valid point, or `nil` without one.
    func first() -> RecordedActivityPointData? {
        return ((try? indexOrScan()) ?? nil)?.first
    }

    /// The last valid point, for segment-gap recovery after a restart.
    func last() -> RecordedActivityPointData? {
        return ((try? indexOrScan()) ?? nil)?.last
    }

    /// Rebuilds a recoverable session from orphaned points, for when the
    /// session file is missing or unreadable (the process died after points
    /// were flushed but before the session was persisted). Mirrors the
    /// Android `ActivePointsLog.orphanedSession`.
    ///
    /// Returns a `statusFailed` session spanning the first and last valid
    /// points, with no elapsed time when either timestamp does not parse, or
    /// `nil` when no valid point remains. Its ID carries the log's
    /// modification time in epoch milliseconds.
    func orphanedSession() -> ActiveActivitySessionData? {
        guard let first = first(), let last = last(), let stamp = stamp() else {
            return nil
        }
        var elapsedSeconds = 0
        if let startedMillis = IsoTime.toEpochMillis(first.timestamp),
           let endedMillis = IsoTime.toEpochMillis(last.timestamp) {
            elapsedSeconds = max(0, Int((endedMillis - startedMillis) / 1000))
        }
        return ActiveActivitySessionData(
            localSessionId: "recovered_\(Int64(stamp.modified.timeIntervalSince1970 * 1000))",
            activityType: "other",
            status: ActiveActivitySessionData.statusFailed,
            startedAt: first.timestamp,
            endedAt: last.timestamp,
            elapsedDurationSeconds: elapsedSeconds,
            currentSegmentIndex: last.segmentIndex
        )
    }

    /// The cache, rebuilt by a full scan when missing or out of date; `nil`
    /// without a file.
    private func indexOrScan() throws -> Index? {
        guard fileManager.fileExists(atPath: file.path) else {
            index = nil
            return nil
        }
        if let cached = currentIndex() {
            return cached
        }
        var rebuilt = Index(
            length: 0, modified: Date(timeIntervalSince1970: 0), count: 0,
            first: nil, last: nil, endsWithNewline: true, checkpoints: []
        )
        rebuilt.endsWithNewline = try forEachLine(from: 0) { offset, line in
            if let point = RecordedActivityPointData.tryParseLine(line) {
                rebuilt.add(point, lineOffset: offset)
            }
            return true
        }
        guard let stamp = stamp() else {
            index = nil
            return nil
        }
        rebuilt.length = stamp.length
        rebuilt.modified = stamp.modified
        index = rebuilt
        return rebuilt
    }

    private func currentIndex() -> Index? {
        guard let cached = index, let stamp = stamp(),
              cached.length == stamp.length, cached.modified == stamp.modified
        else {
            index = nil
            return nil
        }
        return cached
    }

    private func stamp() -> (length: UInt64, modified: Date)? {
        guard
            let attributes = try? fileManager.attributesOfItem(atPath: file.path),
            let size = attributes[.size] as? NSNumber,
            let modified = attributes[.modificationDate] as? Date
        else {
            return nil
        }
        return (size.uint64Value, modified)
    }

    /// Calls `action` with each line from byte `startOffset` on, with the
    /// line's starting offset, until it returns false. A trailing line
    /// without a newline is still passed. Returns whether the file ends with
    /// a newline (or is empty).
    private func forEachLine(
        from startOffset: UInt64,
        _ action: (UInt64, String) -> Bool
    ) throws -> Bool {
        let handle = try FileHandle(forReadingFrom: file)
        defer { try? handle.close() }
        if startOffset > 0 {
            try handle.seek(toOffset: startOffset)
        }
        var line = Data()
        var lineStart = startOffset
        var position = startOffset
        var endsWithNewline = true
        while let chunk = try handle.read(upToCount: Self.readChunkBytes), !chunk.isEmpty {
            var from = chunk.startIndex
            for i in chunk.indices where chunk[i] == Self.newline {
                line.append(chunk[from..<i])
                if !action(lineStart, String(decoding: line, as: UTF8.self)) {
                    return endsWithNewline
                }
                line.removeAll(keepingCapacity: true)
                from = i + 1
                lineStart = position + UInt64(from - chunk.startIndex)
            }
            line.append(chunk[from..<chunk.endIndex])
            position += UInt64(chunk.count)
            endsWithNewline = chunk.last == Self.newline
        }
        if !line.isEmpty {
            _ = action(lineStart, String(decoding: line, as: UTF8.self))
        }
        return endsWithNewline
    }
}

/// Appends `payload` to `file`, first ending a partial last line so the
/// payload starts on a line of its own, and flushes it to disk.
func appendLogData(_ payload: Data, to file: URL) throws {
    let fileManager = FileManager.default
    if !fileManager.fileExists(atPath: file.path) {
        guard fileManager.createFile(atPath: file.path, contents: nil) else {
            throw CocoaError(.fileWriteUnknown)
        }
    }
    let handle = try FileHandle(forUpdating: file)
    defer { try? handle.close() }
    let endOffset = try handle.seekToEnd()
    if endOffset > 0 {
        try handle.seek(toOffset: endOffset - 1)
        let lastByte = try handle.read(upToCount: 1)
        try handle.seekToEnd()
        if lastByte != Data([10]) {
            try handle.write(contentsOf: Data([10]))
        }
    }
    try handle.write(contentsOf: payload)
    try handle.synchronize()
}
