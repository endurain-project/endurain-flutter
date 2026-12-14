import XCTest

@testable import EndurainWatch

/// What the metrics page and the countdown show: the four metric lines and
/// which single note wins.
final class WorkoutMetricsDisplayTests: XCTestCase {
    private let posix = Locale(identifier: "en_US_POSIX")

    private func state(
        _ type: WatchActivityType = .run,
        isRunning: Bool = true,
        isPausedAutomatically: Bool = false,
        isEnding: Bool = false,
        speed: Double? = 4,
        heartRateBpm: Int? = 142,
        calories: Double? = 187.4,
        gps: WorkoutSignal = .available,
        heartRate: WorkoutSignal = .available,
        isLocationDenied: Bool = false
    ) -> WorkoutMetricsDisplay.State {
        return WorkoutMetricsDisplay.State(
            activityType: type,
            elapsedSeconds: 3_725,
            isRunning: isRunning,
            isPausedAutomatically: isPausedAutomatically,
            isEnding: isEnding,
            distanceMeters: 1_500,
            speedMetersPerSecond: speed,
            heartRateBpm: heartRateBpm,
            caloriesKilocalories: calories,
            gps: gps,
            heartRate: heartRate,
            isLocationDenied: isLocationDenied
        )
    }

    private func display(
        _ state: WorkoutMetricsDisplay.State,
        alwaysOn: Bool = false,
        imperial: Bool = false
    ) -> WorkoutMetricsDisplay {
        return WorkoutMetricsDisplay(state, alwaysOn: alwaysOn, imperial: imperial, locale: posix)
    }

    // MARK: - Lines

    func testARunShowsTimePaceHeartRateAndDistance() {
        let shown = display(state(.run))

        XCTAssertEqual(shown.time, "1:02:05")
        XCTAssertTrue(shown.showsPace)
        XCTAssertEqual(shown.paceOrSpeed, .init(value: "4:10", unit: "/km"))
        XCTAssertEqual(shown.heartRate, .init(value: "142", unit: "bpm"))
        XCTAssertEqual(shown.distance, .init(value: "1.50", unit: "km"))
        XCTAssertEqual(shown.calories, .init(value: "187", unit: "kcal"))
    }

    func testCaloriesShowAPlaceholderUntilHealthKitReportsThem() {
        XCTAssertEqual(display(state(calories: nil)).calories, .init(value: "--", unit: "kcal", isKnown: false))
    }

    func testARideShowsSpeed() {
        let shown = display(state(.ride, speed: 10))

        XCTAssertFalse(shown.showsPace)
        XCTAssertEqual(shown.paceOrSpeed, .init(value: "36.0", unit: "km/h"))
    }

    func testImperialRegionsUseMiles() {
        XCTAssertEqual(display(state(.walk), imperial: true).paceOrSpeed, .init(value: "6:42", unit: "/mi"))
        XCTAssertEqual(display(state(.ride, speed: 10), imperial: true).paceOrSpeed, .init(value: "22.4", unit: "mph"))
        XCTAssertEqual(display(state(.hike), imperial: true).distance, .init(value: "0.93", unit: "mi"))
    }

    func testUnknownValuesShowPlaceholders() {
        let shown = display(state(.hike, speed: nil, heartRateBpm: nil))

        XCTAssertEqual(shown.paceOrSpeed.value, "--:--")
        XCTAssertEqual(shown.heartRate.value, "--")
        XCTAssertEqual(shown.paceOrSpeed.spokenValue, "Not available")
        XCTAssertEqual(shown.heartRate.spokenValue, "Not available")
    }

    func testVoiceOverReadsTheValueWithItsUnit() {
        let shown = display(state(.run))

        XCTAssertEqual(shown.paceOrSpeed.spokenValue, "4:10 /km")
        XCTAssertEqual(shown.heartRate.spokenValue, "142 bpm")
        XCTAssertEqual(display(state(.ride, speed: nil)).paceOrSpeed.spokenValue, "0.0 km/h")
    }

    func testAPausedWorkoutShowsNoPace() {
        XCTAssertEqual(display(state(isRunning: false)).paceOrSpeed.value, "--:--")
        XCTAssertEqual(display(state(.ride, isRunning: false)).paceOrSpeed.value, "0.0")
    }

    func testTheAlwaysOnDisplayShowsWholeMinutes() {
        XCTAssertEqual(
            display(state(), alwaysOn: true).time,
            WorkoutFormat.durationInMinutes(3_725)
        )
    }

    // MARK: - Notes

    func testARunningWorkoutWithGoodSignalsHasNoNote() {
        XCTAssertNil(display(state()).note)
        XCTAssertNil(display(state(heartRate: .acquiring)).note)
    }

    func testTheMostImportantNoteWins() {
        XCTAssertEqual(
            display(state(isPausedAutomatically: true, isEnding: true, gps: .lost)).note,
            .saving
        )
        XCTAssertEqual(
            display(state(isRunning: false, isPausedAutomatically: true, isLocationDenied: true)).note,
            .autoPaused
        )
        XCTAssertEqual(display(state(gps: .acquiring, isLocationDenied: true)).note, .locationOff)
        XCTAssertEqual(display(state(gps: .acquiring, heartRate: .missing)).note, .gpsAcquiring)
        XCTAssertEqual(display(state(gps: .lost, heartRate: .lost)).note, .gpsLost)
        XCTAssertEqual(display(state(heartRate: .missing)).note, .heartRateMissing)
        XCTAssertEqual(display(state(heartRate: .lost)).note, .heartRateUnavailable)
    }

    func testAPauseTheUserMadeShowsNoSensorNote() {
        XCTAssertNil(display(state(isRunning: false, gps: .lost, heartRate: .lost)).note)
    }

    // MARK: - Shared vectors (test/fixtures/watch_note_vectors.json)

    /// The cases the Wear OS (Kotlin) tests also read, so both watches show
    /// the same note for the same state.
    private func vectors() throws -> [String: Any] {
        return try sharedFixture("watch_note_vectors.json")
    }

    func testTheMostImportantNoteWinsAsOnWearOS() throws {
        let gps: [String: WorkoutSignal] = ["acquiring": .acquiring, "lost": .lost, "available": .available]
        let heartRate: [String: WorkoutSignal] = ["missing": .missing, "unavailable": .lost, "available": .available]
        for vector in try sharedCases(try vectors(), "notes") {
            let name = vector["name"] as? String ?? ""
            let shown = display(state(
                isRunning: try XCTUnwrap(vector["running"] as? Bool),
                isPausedAutomatically: try XCTUnwrap(vector["pausedAutomatically"] as? Bool),
                isEnding: try XCTUnwrap(vector["ending"] as? Bool),
                gps: try XCTUnwrap(gps[vector["gps"] as? String ?? ""]),
                heartRate: try XCTUnwrap(heartRate[vector["heartRate"] as? String ?? ""]),
                isLocationDenied: try XCTUnwrap(vector["locationDenied"] as? Bool)
            ))
            XCTAssertEqual(shown.note.map { "\($0)" }, vector["expected"] as? String, name)
        }
    }

    func testAWorkoutThatIsNotRunningShowsNoPaceOrSpeedAsOnWearOS() throws {
        for vector in try sharedCases(try vectors(), "paceWhilePaused") {
            let type = try XCTUnwrap(WatchActivityType(rawValue: vector["activityType"] as? String ?? ""))
            let shownSpeed = (vector["shownMetersPerSecond"] as? NSNumber)?.doubleValue
            let shown = display(state(
                type,
                isRunning: try XCTUnwrap(vector["running"] as? Bool),
                speed: (vector["metersPerSecond"] as? NSNumber)?.doubleValue
            ))
            let expected = type.showsPace
                ? WorkoutFormat.pace(shownSpeed, imperial: false) ?? WorkoutMetricsDisplay.paceNone
                : WorkoutFormat.speed(shownSpeed, imperial: false, locale: posix)
            XCTAssertEqual(shown.paceOrSpeed.value, expected, vector["name"] as? String ?? "")
        }
    }

    func testTheCountdownNoteMatchesWearOS() throws {
        let gps: [String: WorkoutSignal] = ["acquiring": .acquiring, "lost": .lost, "available": .available]
        for vector in try sharedCases(try vectors(), "countdownNotes") {
            let note = WorkoutMetricsDisplay.countdownNote(
                gps: try XCTUnwrap(gps[vector["gps"] as? String ?? ""]),
                isLocationDenied: try XCTUnwrap(vector["locationDenied"] as? Bool)
            )
            XCTAssertEqual(note.map { "\($0)" }, vector["expected"] as? String, vector["name"] as? String ?? "")
        }
    }

    func testEveryNoteHasText() {
        for note in WorkoutMetricsDisplay.Note.allCases {
            XCTAssertFalse(note.text.isEmpty)
        }
    }

    func testTheCountdownNamesTheGpsWarmUp() {
        XCTAssertEqual(WorkoutMetricsDisplay.countdownNote(gps: .acquiring, isLocationDenied: false), .gpsAcquiring)
        XCTAssertEqual(WorkoutMetricsDisplay.countdownNote(gps: .acquiring, isLocationDenied: true), .locationOff)
        XCTAssertNil(WorkoutMetricsDisplay.countdownNote(gps: .available, isLocationDenied: false))
    }
}
