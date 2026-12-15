import Foundation

/// Appends `payload` to the line-per-record `file`, first ending a partial
/// last line so the payload starts on a line of its own, and flushes it to
/// disk. A crash can cut the last line short; without the newline the first
/// new record would be glued onto it and lost with it on load. Used by the
/// iPhone's active-session logs and the Apple Watch's workout recording.
///
/// All or nothing: if writing or flushing the payload fails, the file is cut
/// back to its length before the payload (keeping the newline that ended a
/// cut line) and the original error is thrown, so a caller that keeps the
/// batch and retries never writes a line twice. A failure of that cut is
/// dropped in favor of the original error. `writePayload` is the seam tests
/// use to fail a write part-way.
func appendLogData(
    _ payload: Data,
    to file: URL,
    writePayload: (FileHandle, Data) throws -> Void = { try $0.write(contentsOf: $1) }
) throws {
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
    let payloadStart = try handle.seekToEnd()
    do {
        try writePayload(handle, payload)
        try handle.synchronize()
    } catch {
        try? handle.truncate(atOffset: payloadStart)
        throw error
    }
}

/// Replaces `file` with `payload`: the bytes go to `<name>.tmp`, are flushed
/// to disk, and the temporary file is renamed onto `file`. A crash or power
/// loss leaves either the previous file or the complete new one, never a torn
/// one (`Data.write(options: .atomic)` does not guarantee the flush before
/// the rename). On failure the temporary file is removed and `file` keeps its
/// old content.
func writeFileAtomically(_ payload: Data, to file: URL) throws {
    let temporary = file.appendingPathExtension("tmp")
    let fileManager = FileManager.default
    try? fileManager.removeItem(at: temporary)
    guard fileManager.createFile(atPath: temporary.path, contents: nil) else {
        throw CocoaError(.fileWriteUnknown)
    }
    do {
        let handle = try FileHandle(forWritingTo: temporary)
        defer { try? handle.close() }
        try handle.write(contentsOf: payload)
        try handle.synchronize()
        guard rename(temporary.path, file.path) == 0 else {
            throw CocoaError(.fileWriteUnknown)
        }
    } catch {
        try? fileManager.removeItem(at: temporary)
        throw error
    }
}
