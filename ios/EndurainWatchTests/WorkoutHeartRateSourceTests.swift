import HealthKit
import XCTest

@testable import EndurainWatch

/// The heart-rate query the watch logs readings from, fed batches of samples
/// in place of HealthKit.
@MainActor
final class WorkoutHeartRateSourceTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)
    private var starts: [Date] = []
    private var continuation: AsyncThrowingStream<[HKQuantitySample], Error>.Continuation!
    private var delivered: [[WatchHeartRateReading]] = []
    private var source: WorkoutHeartRateSource!

    override func setUp() async throws {
        source = WorkoutHeartRateSource { [unowned self] start in
            self.starts.append(start)
            let (stream, continuation) = AsyncThrowingStream<[HKQuantitySample], Error>.makeStream()
            self.continuation = continuation
            return stream
        }
    }

    private func sample(_ bpm: Double, at second: TimeInterval) -> HKQuantitySample {
        let date = start.addingTimeInterval(second)
        return HKQuantitySample(
            type: HKQuantityType(.heartRate),
            quantity: HKQuantity(unit: HKUnit.count().unitDivided(by: .minute()), doubleValue: bpm),
            start: date,
            end: date
        )
    }

    private func reading(_ bpm: Int, at second: TimeInterval) -> WatchHeartRateReading {
        return WatchHeartRateReading(timestamp: start.addingTimeInterval(second), bpm: bpm)
    }

    private func waitUntil(_ condition: () -> Bool) async {
        let deadline = Date().addingTimeInterval(5)
        while Date() < deadline, !condition() {
            try? await Task.sleep(for: .milliseconds(10))
        }
    }

    func testSamplesBecomeRoundedReadingsOldestFirst() {
        XCTAssertEqual(
            WorkoutHeartRateSource.readings(in: [sample(130.6, at: 20), sample(120.2, at: 10)]),
            [reading(120, at: 10), reading(131, at: 20)]
        )
    }

    func testHandsOverEverySampleOfEachBatchFromTheStart() async {
        source.start(from: start) { [unowned self] in self.delivered.append($0) }
        XCTAssertEqual(starts, [start])

        continuation.yield([sample(125, at: 15), sample(120, at: 10), sample(130, at: 20)])
        continuation.yield([sample(135, at: 25)])
        await waitUntil { self.delivered.count == 2 }

        XCTAssertEqual(delivered, [
            [reading(120, at: 10), reading(125, at: 15), reading(130, at: 20)],
            [reading(135, at: 25)],
        ])
    }

    func testStopEndsTheQueryAndDropsLaterBatches() async {
        source.start(from: start) { [unowned self] in self.delivered.append($0) }
        continuation.yield([sample(120, at: 10)])
        await waitUntil { self.delivered.count == 1 }

        source.stop()
        await waitUntil {
            if case .terminated = self.continuation.yield([]) { return true }
            return false
        }

        guard case .terminated = continuation.yield([sample(130, at: 20)]) else {
            return XCTFail("the query still runs")
        }
        XCTAssertEqual(delivered.count, 1)
    }

    func testQueryPredicateKeepsOnlyThisAppsSamplesFromTheStart() throws {
        let predicate = try XCTUnwrap(WorkoutHeartRateSource.predicate(from: start) as? NSCompoundPredicate)

        XCTAssertEqual(predicate.compoundPredicateType, .and)
        let formats = predicate.subpredicates.compactMap { ($0 as? NSPredicate)?.predicateFormat }
        XCTAssertEqual(formats.count, 2)
        let source = HKQuery.predicateForObjects(from: HKSource.default()).predicateFormat
        XCTAssertTrue(formats.contains(source))
        XCTAssertTrue(
            formats.contains(
                HKQuery.predicateForSamples(withStart: start, end: nil, options: .strictStartDate).predicateFormat
            )
        )
    }
}
