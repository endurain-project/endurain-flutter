import Foundation
import HealthKit

// MARK: - HKWorkoutSessionDelegate

extension WorkoutManager: HKWorkoutSessionDelegate {
    nonisolated func workoutSession(
        _ workoutSession: HKWorkoutSession,
        didChangeTo toState: HKWorkoutSessionState,
        from fromState: HKWorkoutSessionState,
        date: Date
    ) {
        let sessionId = ObjectIdentifier(workoutSession)
        Task { @MainActor in
            self.handle(state: toState, date: date, from: sessionId)
        }
    }

    nonisolated func workoutSession(
        _ workoutSession: HKWorkoutSession,
        didFailWithError error: Error
    ) {
        Self.log.error("The workout session failed: \(error.localizedDescription, privacy: .private)")
        let sessionId = ObjectIdentifier(workoutSession)
        Task { @MainActor in
            await self.handleSessionFailure(error, from: sessionId)
        }
    }
}

// MARK: - HKLiveWorkoutBuilderDelegate

extension WorkoutManager: HKLiveWorkoutBuilderDelegate {
    nonisolated func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {}

    nonisolated func workoutBuilder(
        _ workoutBuilder: HKLiveWorkoutBuilder,
        didCollectDataOf collectedTypes: Set<HKSampleType>
    ) {
        // The statistics keep earlier samples, and this is also called for
        // distance alone: only a new heart-rate sample counts as a reading,
        // at the time it was taken, so a sensor that stops is noticed. The
        // screens and the next points get the newest; the log gets every
        // sample from [WorkoutHeartRateSource].
        let heartRateType = HKQuantityType(.heartRate)
        let heartRate = collectedTypes.contains(heartRateType)
            ? workoutBuilder.statistics(for: heartRateType).flatMap { Self.latestHeartRate(in: $0) }
            : nil
        // The sport's own distance, the type the workout is saved with.
        let distanceType = HealthWorkoutWriter.distanceType(for: workoutBuilder.workoutConfiguration.activityType)
        let distance = workoutBuilder.statistics(for: distanceType)?.sumQuantity()?.doubleValue(for: .meter())
        // The total, resting and active, as Wear OS shows it.
        let energy = [HKQuantityType(.activeEnergyBurned), HKQuantityType(.basalEnergyBurned)]
            .compactMap { workoutBuilder.statistics(for: $0)?.sumQuantity()?.doubleValue(for: .kilocalorie()) }
        let calories = energy.isEmpty ? nil : energy.reduce(0, +)
        Task { @MainActor in
            if let heartRate {
                self.heartRateBpm = heartRate.bpm
                self.signals.noteHeartRate(at: heartRate.at)
                self.route.rememberHeartRate(heartRate.bpm, at: heartRate.at)
            }
            // A distance the watch measures itself is not replaced by the
            // samples it adds at the end.
            if let distance, self.trackMeter == nil {
                self.distanceMeters = distance
                self.keepDistance(distance)
            }
            if let calories {
                self.caloriesKilocalories = calories
            }
        }
    }
}

extension WorkoutManager {
    /// The newest heart rate in [statistics], rounded, and when it was taken.
    nonisolated static func latestHeartRate(in statistics: HKStatistics) -> (bpm: Int, at: Date)? {
        guard let quantity = statistics.mostRecentQuantity(),
              let interval = statistics.mostRecentQuantityDateInterval()
        else {
            return nil
        }
        let bpm = quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
        return (Int(bpm.rounded()), interval.end)
    }
}

extension WorkoutManager {
    /// Logs the [readings] the heart-rate query delivered, oldest first.
    func logHeartRates(_ readings: [WatchHeartRateReading]) {
        guard let recording else { return }
        for reading in readings {
            route.noteHeartRate(reading.bpm, at: reading.timestamp, for: recording)
        }
    }

    /// The recording is saved each time the distance passes another multiple
    /// of this, so a crash costs at most that much of it.
    static let distanceSaveStepMeters: Double = 100

    /// Remembers [distance] in the stored recording, which a recovery reads
    /// when HealthKit no longer has the workout.
    func keepDistance(_ distance: Double) {
        guard var recording else { return }
        let step = Self.distanceSaveStepMeters
        let crossedStep = (distance / step).rounded(.down) > ((recording.distanceMeters ?? 0) / step).rounded(.down)
        recording.noteDistance(distance)
        self.recording = recording
        if crossedStep {
            persistRecording()
        }
    }
}
