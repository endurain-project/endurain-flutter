import Foundation
import os

/// Runs everything that touches the [WatchRecordingStore] on a serial queue,
/// one operation at a time and in the order they were requested, so the main
/// actor never waits for the disk. The Wear OS `RecordingWriter` does the same.
///
/// A dispatch queue rather than an actor: separate tasks calling an actor
/// are not guaranteed to run in the order they were made, and a clear that
/// overtook a write would leave a finished workout on disk.
///
/// The store, [unwritten] and [unwrittenHeartRates] are only touched on
/// [queue], which is what makes the unchecked `Sendable` conformance sound.
final class WatchRecordingWriter: @unchecked Sendable {
    nonisolated private static let log = AppLogger.make(category: "WatchRecordingWriter")

    private let store: WatchRecordingStore
    private let queue = DispatchQueue(label: "com.endurain.watch.recording-writer", qos: .userInitiated)

    /// Points whose write failed, retried ahead of the next batch.
    private var unwritten: [WatchRecordedPoint] = []

    /// Heart-rate readings whose write failed, retried ahead of the next batch.
    private var unwrittenHeartRates: [WatchHeartRateReading] = []

    init(store: WatchRecordingStore) {
        self.store = store
    }

    /// Starts [recording] on disk in place of any earlier one, dropping
    /// points of that one still waiting to be saved; a failure is rethrown.
    func begin(_ recording: WatchRecording) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            queue.async {
                self.unwritten = []
                self.unwrittenHeartRates = []
                continuation.resume(with: Result { try self.store.begin(recording) })
            }
        }
    }

    /// The unfinished recording with its points and heart-rate readings, read
    /// after every earlier operation.
    func load() async -> (
        recording: WatchRecording,
        points: [WatchRecordedPoint],
        heartRates: [WatchHeartRateReading]
    )? {
        return await withCheckedContinuation { continuation in
            queue.async {
                continuation.resume(returning: self.store.load())
            }
        }
    }

    /// Runs [block] in the background after every earlier operation, logging
    /// its failure.
    func post(_ what: String, _ block: @escaping @Sendable (WatchRecordingStore) throws -> Void) {
        queue.async {
            do {
                try block(self.store)
            } catch {
                Self.log.error("Could not \(what, privacy: .public): \(error.localizedDescription, privacy: .private)")
            }
        }
    }

    /// Appends [points] after any whose write failed earlier, keeping the
    /// file in order; on failure they all wait for the next batch.
    func postPoints(_ points: [WatchRecordedPoint]) {
        queue.async {
            self.unwritten += points
            guard !self.unwritten.isEmpty else { return }
            do {
                try self.store.append(self.unwritten)
                self.unwritten = []
            } catch {
                Self.log.error("Could not save workout points: \(error.localizedDescription, privacy: .private)")
            }
        }
    }

    /// Appends [readings] after any whose write failed earlier, as
    /// [postPoints] does for points.
    func postHeartRates(_ readings: [WatchHeartRateReading]) {
        queue.async {
            self.unwrittenHeartRates += readings
            guard !self.unwrittenHeartRates.isEmpty else { return }
            do {
                try self.store.appendHeartRates(self.unwrittenHeartRates)
                self.unwrittenHeartRates = []
            } catch {
                Self.log.error("Could not save heart rate readings: \(error.localizedDescription, privacy: .private)")
            }
        }
    }

    /// Saves the timing state.
    func postRecording(_ recording: WatchRecording) {
        post("save the workout state") { try $0.update(recording) }
    }

    /// Runs [handOff] in the background after every earlier operation and,
    /// when it succeeds, forgets the saved workout in the same step, so a
    /// recording begun after this call is never the one forgotten. On
    /// failure the workout stays for the next start or launch. [completion]
    /// gets the outcome, on the writer's queue.
    func postHandOff(
        _ handOff: @escaping @Sendable () throws -> Void,
        completion: @escaping @Sendable (Result<Void, Error>) -> Void
    ) {
        queue.async {
            do {
                try handOff()
            } catch {
                completion(.failure(error))
                return
            }
            self.unwritten = []
            self.unwrittenHeartRates = []
            self.store.clear()
            completion(.success(()))
        }
    }

    /// Forgets the saved workout, and any points and readings still waiting
    /// to be saved.
    func postClear() {
        queue.async {
            self.unwritten = []
            self.unwrittenHeartRates = []
            self.store.clear()
        }
    }
}
