import CoreLocation
import Foundation
import WatchKit

// MARK: - Location and auto-pause

extension WorkoutManager {
    /// Adds the fixes of a workout to the track and lets auto-pause pause or
    /// resume it. Fixes keep arriving while paused, so movement can end an
    /// automatic pause; the track keeps those taken before the pause.
    func record(_ locations: [CLLocation]) {
        guard phase == .running || phase == .paused, let recording, let autoPause else {
            return
        }
        let outcome = autoPause.handle(locations, for: recording)
        if phase == .running {
            speed.add(locations)
            route.record(outcome.fixesToRecord, for: recording)
        } else {
            route.record(locations, for: recording)
        }
        guard !awaitingAutomaticTransition else { return }
        if case .autoResume = outcome.transition {
            resumeFixes = outcome.fixesToRecord
        }
        apply(outcome.transition)
        scheduleStationaryAutoPause()
    }

    /// Pauses a still workout once the stillness reaches the delay, also when
    /// Core Location stops delivering fixes meanwhile. Does nothing when one
    /// is already pending, auto-pause is off, or the workout is not running.
    func scheduleStationaryAutoPause() {
        guard stationaryAutoPauseTask == nil,
              phase == .running,
              !awaitingAutomaticTransition,
              let dueDate = autoPause?.pauseDueDate
        else {
            return
        }
        let delay = max(0, dueDate.timeIntervalSinceNow)
        stationaryAutoPauseTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(delay))
            guard !Task.isCancelled, let self else { return }
            self.stationaryAutoPauseTask = nil
            self.autoPauseWhileStationary(at: Date())
        }
    }

    func cancelStationaryAutoPause() {
        stationaryAutoPauseTask?.cancel()
        stationaryAutoPauseTask = nil
    }

    private func autoPauseWhileStationary(at date: Date) {
        guard phase == .running,
              !awaitingAutomaticTransition,
              recording?.isPaused == false,
              let autoPause
        else {
            return
        }
        apply(autoPause.stationary(at: date))
        // Movement since the task was scheduled moved the due time on.
        scheduleStationaryAutoPause()
    }

    /// Asks HealthKit to pause or resume and taps the wrist, as the
    /// built-in Workout app does.
    private func apply(_ transition: MovementAutoPauseTransition) {
        switch transition {
        case .autoPause:
            awaitingAutomaticTransition = true
            cancelStationaryAutoPause()
            session?.pause()
            WKInterfaceDevice.current().play(.stop)
        case .autoResume:
            awaitingAutomaticTransition = true
            session?.resume()
            WKInterfaceDevice.current().play(.start)
        case .none:
            break
        }
    }
}
