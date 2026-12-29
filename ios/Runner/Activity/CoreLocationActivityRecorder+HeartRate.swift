import Foundation

/// Heart rate from Apple Health during a recording, read by
/// `HealthKitHeartRateMonitor`.
extension CoreLocationActivityRecorder {
    /// HealthKit readings join the sensor log, so Dart matches the nearest
    /// reading to each point, and go to Dart as they arrive, so it shows them
    /// live while standing still.
    func observeHeartRateMonitor() {
        heartRateMonitor.onSample = { [weak self] bpm, date in
            self?.pipeline.enqueue { [weak self] in
                await self?.storeHeartRate(bpm, at: date)
            }
        }
        heartRateMonitor.onTakenOver = { [weak self] in
            self?.pipeline.enqueue { [weak self] in
                await self?.leaveHeartRateToTheOtherApp()
            }
        }
    }

    /// Stores a HealthKit reading and reports it. A write that fails stops
    /// the recording, as it does for a point or a BLE reading.
    private func storeHeartRate(_ bpm: Int, at date: Date) async {
        guard isCollecting, let sessionId = await store.loadSession()?.localSessionId else {
            return
        }
        let sample = RecordedSensorSampleData(
            kind: "heartRate",
            timestamp: IsoTime.format(date),
            value: bpm
        )
        do {
            try await store.appendSensorSample(sample, localSessionId: sessionId)
        } catch ActiveActivityStore.SensorError.invalidSession {
            // Paused: the reading belongs to no point.
            return
        } catch {
            await stopAfterPersistenceFailure()
            return
        }
        pipeline.events.emitSensorReading(sample, localSessionId: sessionId)
    }

    /// Records without Apple Health's heart rate from here on, also after a
    /// pause or a relaunch: another app started a workout, and reading heart
    /// rate again would end it.
    private func leaveHeartRateToTheOtherApp() async {
        guard let session = await store.loadSession(), session.isActive else {
            return
        }
        guard await pipeline.saveSession(session.copyWith(healthHeartRateEnabled: false)) else {
            await stopAfterPersistenceFailure()
            return
        }
    }
}
