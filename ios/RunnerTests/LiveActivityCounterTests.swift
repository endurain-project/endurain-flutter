import XCTest

@testable import Runner

/// The metrics a Live Activity shows after a relaunch, while Flutter is not
/// running. Counting and formatting are pinned by the shared vectors
/// (`NativeSharedVectorsTests`).
@MainActor
final class LiveActivityCounterTests: XCTestCase {
  private let format = WorkoutActivityAttributes.MetricsFormat(
    maxSpeedMetersPerSecond: 12,
    showsPace: false,
    useImperialUnits: false,
    decimalSeparator: ",",
    groupingSeparator: ".",
    shortDistanceTemplate: "{value} m",
    longDistanceTemplate: "{value} km",
    speedTemplate: "{value} km/h"
  )

  /// 0.0001 degrees of latitude, about 11.1 m, every two seconds.
  private func point(_ index: Int) -> RecordedActivityPointData {
    RecordedActivityPointData(
      timestamp: IsoTime.format(Date(timeIntervalSince1970: 1_800_000_000 + Double(index) * 2)),
      latitude: 38.7 + Double(index) * 0.0001,
      longitude: -9.1,
      segmentIndex: 0
    )
  }

  private func counter(format: WorkoutActivityAttributes.MetricsFormat?) -> LiveActivityCounter {
    LiveActivityCounter(
      localSessionId: "session",
      sent: WorkoutActivityAttributes.Metrics(
        title: "Fahrt",
        distanceLabel: "Distanz",
        distanceValue: "10 m",
        speedLabel: "Tempo",
        speedValue: "99,9 km/h",
        pausedLabel: "Pausiert",
        staleLabel: "Endurain öffnen",
        format: format
      )
    )
  }

  private func makeStore() -> (store: ActiveActivityStore, directory: URL) {
    let directory = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    addTeardownBlock { try? FileManager.default.removeItem(at: directory) }
    return (ActiveActivityStore(activeDirectory: directory), directory)
  }

  func testCountsEveryStoredPointAndGoesOnWithTheNextOnes() async throws {
    let store = makeStore().store
    let stored = LiveActivityCounter.pageSize + 1
    try await store.appendPoints((0..<stored).map(point))
    let counter = counter(format: format)
    let now = Date()

    await counter.countStoredPoints(in: store)

    // 500 steps of 11.10 m, read over more than one page. No point came since
    // the relaunch, so there is no speed.
    XCTAssertEqual(counter.metrics(now: now).distanceValue, "5,55 km")
    XCTAssertEqual(counter.metrics(now: now).speedValue, "-")

    for index in stored..<(stored + 100) {
      counter.pointStored(point(index), now: now)
    }

    XCTAssertEqual(counter.metrics(now: now).distanceValue, "6,66 km")
    XCTAssertEqual(counter.metrics(now: now).speedValue, "20,0 km/h")
    XCTAssertEqual(counter.metrics(now: now).title, "Fahrt")
  }

  func testTheSpeedGoesOnceNoPointFollowsOrTheRecordingPauses() async {
    let counter = counter(format: format)
    await counter.countStoredPoints(in: makeStore().store)
    let now = Date()
    (0..<5).forEach { counter.pointStored(point($0), now: now) }

    XCTAssertEqual(counter.metrics(now: now.addingTimeInterval(9.9)).speedValue, "20,0 km/h")
    XCTAssertEqual(counter.metrics(now: now.addingTimeInterval(10)).speedValue, "-")
    XCTAssertEqual(counter.metrics(now: now.addingTimeInterval(10)).distanceValue, "44 m")

    counter.paused()

    XCTAssertEqual(counter.metrics(now: now).speedValue, "-")
  }

  func testShowsNoValueRatherThanAnOldOneWhenItCannotCount() async throws {
    // An activity an earlier version of the app started.
    let withoutFormat = counter(format: nil)
    await withoutFormat.countStoredPoints(in: makeStore().store)
    // A points file that cannot be read.
    let (store, directory) = makeStore()
    try FileManager.default.createDirectory(
      at: directory.appendingPathComponent("points.jsonl"), withIntermediateDirectories: true)
    let unreadable = counter(format: format)
    await unreadable.countStoredPoints(in: store)

    for counter in [withoutFormat, unreadable] {
      counter.pointStored(point(0), now: Date())
      XCTAssertEqual(counter.metrics(now: Date()).distanceValue, "-")
      XCTAssertEqual(counter.metrics(now: Date()).speedValue, "-")
    }
  }
}
