import Foundation
import HealthKit
import os

/// The heart-rate samples HealthKit saves during a watch workout, for its
/// heart-rate log.
///
/// The live builder's statistics give only the newest sample of each
/// delivery, which is enough for the screens but drops readings from the
/// log. An anchored query gives every sample instead: those saved from the
/// workout start on, then each new batch as it is saved. Each batch reaches
/// the owner on the main actor, as readings in time order.
@MainActor
final class WorkoutHeartRateSource {
    /// The heart-rate samples saved from a start date on, in batches: those
    /// already saved, then each new one, until the stream is cancelled.
    /// Injected so tests feed batches without HealthKit.
    typealias Samples = @MainActor (_ start: Date) -> AsyncThrowingStream<[HKQuantitySample], Error>

    nonisolated private static let log = AppLogger.make(category: "WorkoutHeartRateSource")

    private let samples: Samples
    private var task: Task<Void, Never>?

    init(samples: @escaping Samples) {
        self.samples = samples
    }

    /// Hands every sample from [start] on to [onReadings] until [stop],
    /// in place of an earlier query.
    func start(from start: Date, onReadings: @escaping @MainActor ([WatchHeartRateReading]) -> Void) {
        stop()
        let batches = samples(start)
        task = Task {
            do {
                for try await batch in batches {
                    // A batch already queued when the query was stopped.
                    guard !Task.isCancelled else { return }
                    onReadings(Self.readings(in: batch))
                }
            } catch {
                Self.log.error("The heart rate query failed: \(error.localizedDescription, privacy: .private)")
            }
        }
    }

    /// Stops the query; cancelling the stream stops it in HealthKit.
    func stop() {
        task?.cancel()
        task = nil
    }

    /// [samples] as readings rounded to whole beats per minute, at the end of
    /// each sample, oldest first.
    nonisolated static func readings(in samples: [HKQuantitySample]) -> [WatchHeartRateReading] {
        let beatsPerMinute = HKUnit.count().unitDivided(by: .minute())
        return samples
            .map { sample in
                WatchHeartRateReading(
                    timestamp: sample.endDate,
                    bpm: Int(sample.quantity.doubleValue(for: beatsPerMinute).rounded())
                )
            }
            .sorted { $0.timestamp < $1.timestamp }
    }

    /// The predicate for the heart-rate samples this app saved that start at
    /// or after [start].
    ///
    /// The source filter keeps out heart-rate samples other apps save on the
    /// watch during the workout. The samples the workout's live data source
    /// collects are saved by this app, whether the sensor is the watch's own
    /// or a paired Bluetooth one, so the filter drops neither. No `HKDevice`
    /// filter: it would drop the Bluetooth sensor's samples.
    nonisolated static func predicate(from start: Date) -> NSPredicate {
        NSCompoundPredicate(andPredicateWithSubpredicates: [
            HKQuery.predicateForSamples(withStart: start, end: nil, options: .strictStartDate),
            HKQuery.predicateForObjects(from: HKSource.default()),
        ])
    }

    /// An anchored query on [healthStore] for this app's heart-rate samples
    /// that start at or after the given date.
    nonisolated static func samples(in healthStore: HKHealthStore) -> Samples {
        return { start in
            AsyncThrowingStream { continuation in
                let handler: @Sendable (HKAnchoredObjectQuery, [HKSample]?, [HKDeletedObject]?, HKQueryAnchor?, Error?)
                    -> Void = { _, added, _, _, error in
                        if let error {
                            continuation.finish(throwing: error)
                        } else {
                            continuation.yield((added ?? []).compactMap { $0 as? HKQuantitySample })
                        }
                    }
                let query = HKAnchoredObjectQuery(
                    type: HKQuantityType(.heartRate),
                    predicate: predicate(from: start),
                    anchor: nil,
                    limit: HKObjectQueryNoLimit,
                    resultsHandler: handler
                )
                query.updateHandler = handler
                continuation.onTermination = { _ in healthStore.stop(query) }
                healthStore.execute(query)
            }
        }
    }
}
