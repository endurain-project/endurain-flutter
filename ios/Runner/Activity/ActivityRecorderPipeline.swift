import Foundation

/// The one serial queue every recorder operation runs through: location
/// fixes, heart rate samples, the Flutter channel's commands, auto-pause and
/// announcement timers, authorization changes and the relaunch recovery.
///
/// Mirrors the Android recorder's single worker thread. Operations run on the
/// main actor, one at a time, in the order they were enqueued, and each one
/// finishes, including every `await` on the store, before the next starts.
/// The store's actor alone would not give this: every `await` lets other
/// main-actor work run, so without the queue a pause could save its session
/// while a fix that already read the session as recording is suspended, and
/// the fix would then append its point after the pause.
///
/// An operation never enqueues another one and waits for it, which would
/// wait on itself; it calls the work directly instead.
@MainActor
final class ActivityRecorderPipeline {
    let store: ActiveActivityStore

    /// Where every operation reports to Flutter.
    let events = ActivityRecorderCoordinator()

    /// Called after the pipeline saved a session, or with nil after it
    /// cleared the recording, in the order of the writes. Every native state
    /// change of a recording goes through here, so the Live Activity follows
    /// it from this one place.
    var onSessionChange: ((ActiveActivitySessionData?) -> Void)?

    /// Called with each point after it was stored.
    var onPointStored: ((RecordedActivityPointData) -> Void)?

    private var lastOperation: Task<Void, Never>?

    init(store: ActiveActivityStore) {
        self.store = store
    }

    /// Runs [operation] after every operation enqueued before it. The
    /// returned task completes when it has run.
    @discardableResult
    func enqueue(_ operation: @escaping @MainActor () async -> Void) -> Task<Void, Never> {
        let previous = lastOperation
        let task = Task {
            await previous?.value
            await operation()
        }
        lastOperation = task
        return task
    }

    /// Saves [session] and reports it through `onSessionChange`. Reports a
    /// persistence failure to Flutter and returns false when the write fails;
    /// the session payload itself is never logged.
    @discardableResult
    func saveSession(_ session: ActiveActivitySessionData) async -> Bool {
        do {
            try await store.saveSession(session)
        } catch {
            events.emitFailed(
                ActivityRecorderCoordinator.reasonPersistenceFailed
            )
            return false
        }
        onSessionChange?(session)
        return true
    }

    /// Removes the recording's files and reports it through
    /// `onSessionChange`. Reports a persistence failure to Flutter and returns
    /// false when they cannot be removed.
    func clear() async -> Bool {
        do {
            try await store.clear()
        } catch {
            events.emitFailed(
                ActivityRecorderCoordinator.reasonPersistenceFailed
            )
            return false
        }
        onSessionChange?(nil)
        return true
    }
}

/// A one-shot operation run on the recorder pipeline after a delay.
///
/// Cancelling or scheduling again drops the pending run, including one whose
/// delay already elapsed and that waits in the pipeline behind other work.
@MainActor
final class PipelineTimer {
    private let pipeline: ActivityRecorderPipeline
    private var task: Task<Void, Never>?
    /// Bumped by every cancel, so a run queued before it is dropped.
    private var generation = 0

    init(pipeline: ActivityRecorderPipeline) {
        self.pipeline = pipeline
    }

    /// Whether a run is pending.
    var isScheduled: Bool {
        return task != nil
    }

    /// Runs [operation] on the pipeline after [nanoseconds], in place of any
    /// pending run.
    func schedule(
        afterNanoseconds nanoseconds: UInt64,
        _ operation: @escaping @MainActor () async -> Void
    ) {
        cancel()
        let scheduled = generation
        task = Task { [weak self] in
            try? await Task.sleep(nanoseconds: nanoseconds)
            guard !Task.isCancelled, let self else {
                return
            }
            self.pipeline.enqueue { [weak self] in
                guard let self, self.generation == scheduled else {
                    return
                }
                self.task = nil
                await operation()
            }
        }
    }

    func cancel() {
        task?.cancel()
        task = nil
        generation += 1
    }
}
