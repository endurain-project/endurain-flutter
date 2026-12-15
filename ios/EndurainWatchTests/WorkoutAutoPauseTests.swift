import CoreLocation
import XCTest

@testable import EndurainWatch

/// Movement-based auto-pause on the watch: when the workout pauses and
/// resumes itself, that a pause the user made is never ended by movement,
/// and that the setting a workout ran with is kept and handed to the phone.
final class WorkoutAutoPauseTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)
    private let enabled = WatchAutoPauseSettings(enabled: true, delaySeconds: 5)

    private func fix(_ second: TimeInterval, speed: CLLocationSpeed) -> CLLocation {
        return CLLocation(
            coordinate: CLLocationCoordinate2D(latitude: 38.7, longitude: -9.1),
            altitude: 0,
            horizontalAccuracy: 5,
            verticalAccuracy: -1,
            course: -1,
            speed: speed,
            timestamp: start.addingTimeInterval(second)
        )
    }

    private func recording(_ settings: WatchAutoPauseSettings) -> WatchRecording {
        return WatchRecording(sessionId: "s", activityType: .run, startedAt: start, autoPause: settings)
    }

    // MARK: - WorkoutAutoPause

    func testPausesOnceStillForTheDelayAndDoesNotRecordTheTriggeringFix() {
        let autoPause = WorkoutAutoPause(settings: enabled, now: start)
        let still = [fix(1, speed: 0), fix(4, speed: 0), fix(5, speed: 0), fix(6, speed: 0)]

        let outcome = autoPause.handle(still, for: recording(enabled))

        XCTAssertEqual(outcome.transition, .autoPause)
        XCTAssertEqual(outcome.fixesToRecord, Array(still.prefix(2)))
    }

    func testMovementKeepsTheWorkoutRunning() {
        let autoPause = WorkoutAutoPause(settings: enabled, now: start)
        let moving = (1...30).map { fix(TimeInterval($0), speed: 3) }

        let outcome = autoPause.handle(moving, for: recording(enabled))

        XCTAssertEqual(outcome.transition, .none)
        XCTAssertEqual(outcome.fixesToRecord, moving)
    }

    func testNeverPausesWhenTheWorkoutStartedWithAutoPauseOff() {
        let autoPause = WorkoutAutoPause(settings: .disabled, now: start)
        let still = (1...60).map { fix(TimeInterval($0), speed: 0) }

        let outcome = autoPause.handle(still, for: recording(.disabled))

        XCTAssertEqual(outcome.transition, .none)
        XCTAssertEqual(outcome.fixesToRecord, still)
    }

    func testUsesTheDelayTheWorkoutStartedWith() {
        let settings = WatchAutoPauseSettings(enabled: true, delaySeconds: 30)
        let autoPause = WorkoutAutoPause(settings: settings, now: start)

        XCTAssertEqual(autoPause.handle([fix(29, speed: 0)], for: recording(settings)).transition, .none)
        XCTAssertEqual(autoPause.handle([fix(30, speed: 0)], for: recording(settings)).transition, .autoPause)
    }

    func testResumesAnAutomaticPauseOnceMovingAgain() {
        let autoPause = WorkoutAutoPause(settings: enabled, now: start)
        var paused = recording(enabled)
        XCTAssertEqual(autoPause.handle([fix(5, speed: 0)], for: paused).transition, .autoPause)
        paused.pause(at: start.addingTimeInterval(5), automatically: true)

        let firstMoves = autoPause.handle([fix(20, speed: 3), fix(21, speed: 3)], for: paused)
        XCTAssertEqual(firstMoves.transition, .none)
        XCTAssertTrue(firstMoves.fixesToRecord.isEmpty)

        let trigger = fix(22, speed: 3)
        let resumed = autoPause.handle([trigger], for: paused)
        XCTAssertEqual(resumed.transition, .autoResume)
        XCTAssertEqual(resumed.fixesToRecord, [trigger], "the fix that resumes starts the new segment")
    }

    func testAnAutomaticPauseIsBackDatedToTheLastMovement() {
        let autoPause = WorkoutAutoPause(settings: enabled, now: start)
        let moving = (1...10).map { fix(TimeInterval($0), speed: 3) }
        let still = (11...15).map { fix(TimeInterval($0), speed: 0) }

        XCTAssertEqual(autoPause.handle(moving + still, for: recording(enabled)).transition, .autoPause)

        XCTAssertEqual(
            autoPause.pauseDate(at: start.addingTimeInterval(15.5), runStartedAt: start),
            start.addingTimeInterval(10),
            "the stillness delay does not count as active time"
        )
    }

    func testABackDatedPauseNeverStartsBeforeTheRun() {
        let autoPause = WorkoutAutoPause(settings: enabled, now: start)
        autoPause.restart(at: start.addingTimeInterval(100))

        XCTAssertEqual(
            autoPause.pauseDate(
                at: start.addingTimeInterval(106),
                runStartedAt: start.addingTimeInterval(102)
            ),
            start.addingTimeInterval(102)
        )
    }

    func testPausesWhenFixesStopArrivingWhileStill() {
        let autoPause = WorkoutAutoPause(settings: enabled, now: start)
        let fixes = [fix(10, speed: 3), fix(11, speed: 0)]
        XCTAssertEqual(autoPause.handle(fixes, for: recording(enabled)).transition, .none)

        XCTAssertEqual(autoPause.pauseDueDate, start.addingTimeInterval(15))
        XCTAssertEqual(autoPause.stationary(at: start.addingTimeInterval(14)), .none)
        XCTAssertEqual(autoPause.stationary(at: start.addingTimeInterval(15)), .autoPause)
    }

    func testAGpsOutageWhileMovingDoesNotPause() {
        let autoPause = WorkoutAutoPause(settings: enabled, now: start)
        XCTAssertEqual(autoPause.handle([fix(10, speed: 3)], for: recording(enabled)).transition, .none)

        XCTAssertNil(autoPause.pauseDueDate, "no fix since the movement says the user stopped")
        XCTAssertEqual(autoPause.stationary(at: start.addingTimeInterval(60)), .none)
    }

    func testNoFixAtAllDoesNotPause() {
        let autoPause = WorkoutAutoPause(settings: enabled, now: start)

        XCTAssertNil(autoPause.pauseDueDate)
        XCTAssertEqual(autoPause.stationary(at: start.addingTimeInterval(60)), .none)
    }

    func testMovementAgainEndsTheFixlessPauseWait() {
        let autoPause = WorkoutAutoPause(settings: enabled, now: start)
        _ = autoPause.handle([fix(10, speed: 0)], for: recording(enabled))
        XCTAssertNotNil(autoPause.pauseDueDate)

        _ = autoPause.handle([fix(12, speed: 3)], for: recording(enabled))
        XCTAssertNil(autoPause.pauseDueDate)
    }

    func testNeverPausesWithoutFixesWhenAutoPauseIsOff() {
        let autoPause = WorkoutAutoPause(settings: .disabled, now: start)

        XCTAssertNil(autoPause.pauseDueDate)
        XCTAssertEqual(autoPause.stationary(at: start.addingTimeInterval(600)), .none)
    }

    func testAPauseTheUserMadeIsNeverResumedByMovement() {
        let autoPause = WorkoutAutoPause(settings: enabled, now: start)
        var paused = recording(enabled)
        paused.pause(at: start.addingTimeInterval(10), automatically: false)

        let moving = (11...60).map { fix(TimeInterval($0), speed: 3) }
        let outcome = autoPause.handle(moving, for: paused)

        XCTAssertEqual(outcome.transition, .none)
        XCTAssertTrue(outcome.fixesToRecord.isEmpty)
    }

    func testRestartTimesStillnessFromTheResume() {
        let autoPause = WorkoutAutoPause(settings: enabled, now: start)
        XCTAssertEqual(autoPause.handle([fix(3, speed: 0)], for: recording(enabled)).transition, .none)

        // The user paused at 3 s and resumed at 100 s: the stillness before
        // the pause must not count.
        autoPause.restart(at: start.addingTimeInterval(100))

        XCTAssertEqual(autoPause.handle([fix(101, speed: 0)], for: recording(enabled)).transition, .none)
        XCTAssertEqual(autoPause.handle([fix(105, speed: 0)], for: recording(enabled)).transition, .autoPause)
    }

    // MARK: - WatchRecording

    func testAnAutomaticPauseIsRememberedUntilTheWorkoutResumes() {
        var recording = recording(enabled)
        recording.pause(at: start.addingTimeInterval(60), automatically: true)
        XCTAssertTrue(recording.isPaused)
        XCTAssertTrue(recording.pausedAutomatically)

        recording.resume(at: start.addingTimeInterval(90))
        XCTAssertFalse(recording.pausedAutomatically)
        XCTAssertEqual(recording.segmentIndex, 1, "an automatic resume starts a segment like a manual one")
        XCTAssertEqual(recording.elapsedSeconds(at: start.addingTimeInterval(100)), 70)

        recording.pause(at: start.addingTimeInterval(120), automatically: false)
        XCTAssertFalse(recording.pausedAutomatically)
    }

    func testTheSettingAndPauseKindSurviveARelaunch() throws {
        let settings = WatchAutoPauseSettings(enabled: true, delaySeconds: 25)
        var saved = recording(settings)
        saved.pause(at: start.addingTimeInterval(30), automatically: true)

        let restored = try JSONDecoder().decode(
            WatchRecording.self,
            from: JSONEncoder().encode(saved)
        )

        XCTAssertEqual(restored, saved)
        XCTAssertEqual(restored.autoPause, settings)
        XCTAssertTrue(restored.pausedAutomatically)
    }

    func testARecordingSavedBeforeAutoPauseDecodesWithItOff() throws {
        var saved = recording(enabled)
        saved.pause(at: start.addingTimeInterval(30), automatically: true)
        var json = try XCTUnwrap(
            JSONSerialization.jsonObject(with: JSONEncoder().encode(saved)) as? [String: Any]
        )
        json.removeValue(forKey: "autoPause")
        json.removeValue(forKey: "pausedAutomatically")

        let restored = try JSONDecoder().decode(
            WatchRecording.self,
            from: JSONSerialization.data(withJSONObject: json)
        )

        XCTAssertEqual(restored.autoPause, .disabled)
        XCTAssertFalse(restored.pausedAutomatically)
        XCTAssertEqual(restored.sessionId, "s")
        XCTAssertEqual(restored.elapsedSeconds(at: start.addingTimeInterval(100)), 30)
    }

    func testTheLastKnownDistanceSurvivesAndARecordingWithoutItDecodes() throws {
        var saved = recording(enabled)
        saved.noteDistance(1234.5)
        let restored = try JSONDecoder().decode(WatchRecording.self, from: JSONEncoder().encode(saved))
        XCTAssertEqual(restored.distanceMeters, 1234.5)

        var json = try XCTUnwrap(
            JSONSerialization.jsonObject(with: JSONEncoder().encode(saved)) as? [String: Any]
        )
        json.removeValue(forKey: "distanceMeters")
        let old = try JSONDecoder().decode(
            WatchRecording.self,
            from: JSONSerialization.data(withJSONObject: json)
        )
        XCTAssertNil(old.distanceMeters)
        XCTAssertEqual(old.sessionId, saved.sessionId)
    }

    // MARK: - Handoff

    func testTheHandoffCarriesTheSettingTheWorkoutRanWith() throws {
        let settings = WatchAutoPauseSettings(enabled: true, delaySeconds: 40)
        let envelope = WatchHandoffBuilder.envelope(
            recording: recording(settings),
            points: [],
            heartRates: [],
            distanceMeters: nil,
            endedAt: start.addingTimeInterval(60),
            elapsedSeconds: 60,
            healthWorkoutId: nil
        )
        let session = try XCTUnwrap(envelope["session"] as? [String: Any])

        XCTAssertEqual(session["autoPauseEnabled"] as? Bool, true)
        XCTAssertEqual(session["autoPauseDelaySeconds"] as? Int, 40)
        XCTAssertEqual(session["pausedAutomatically"] as? Bool, false)
    }

    func testTheHandoffOfAWorkoutWithAutoPauseOffSaysSo() throws {
        let envelope = WatchHandoffBuilder.envelope(
            recording: recording(.disabled),
            points: [],
            heartRates: [],
            distanceMeters: nil,
            endedAt: start,
            elapsedSeconds: 0,
            healthWorkoutId: nil
        )
        let session = try XCTUnwrap(envelope["session"] as? [String: Any])

        XCTAssertEqual(session["autoPauseEnabled"] as? Bool, false)
        XCTAssertEqual(session["autoPauseDelaySeconds"] as? Int, 5)
    }
}
