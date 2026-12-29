import Foundation
import CoreLocation

/// Automatic pause and resume of a recording, driven by the fixes
/// `CoreLocationActivityRecorder` receives.
extension CoreLocationActivityRecorder {
    /// Follows the auto-pause setting of [session] from the next fix on, with
    /// no movement history. Fixes are only thinned out by distance with
    /// auto-pause off: it needs every one to tell when the user stands still.
    func applyAutoPauseSetting(_ session: ActiveActivitySessionData?) {
        usesDistanceFilter = session?.autoPauseEnabled != true
        autoPauseDetector = MovementAutoPauseDetector(config: MovementAutoPauseConfig(
            enabled: session?.autoPauseEnabled ?? false,
            pauseDelayMillis: Int64(
                session?.autoPauseDelaySeconds ?? ActiveActivitySessionData.defaultAutoPauseDelaySeconds
            ) * 1000
        ))
    }

    /// Follows the auto-pause setting the user changed during the recording,
    /// now [session]'s. While collection is stopped there is nothing to do:
    /// the next one starts with the stored setting.
    func changeAutoPauseSetting(_ session: ActiveActivitySessionData) async {
        guard isCollecting else {
            return
        }
        applyAutoPauseSetting(session)
        await restartStillness(nowMillis: LocationFixPolicy.nowMillis())
    }

    /// Feeds a fix received while auto-paused. Core Location keeps running
    /// (never stopped for an automatic pause) so movement can resume the
    /// recording without user interaction, but no point is persisted until
    /// hysteresis confirms movement has resumed.
    func handleAutoPausedLocationFix(
        _ session: ActiveActivitySessionData,
        _ location: CLLocation
    ) async {
        guard let detector = autoPauseDetector else {
            return
        }
        let effectiveMillis = LocationFixPolicy.effectiveMillis(location)
        let transition = detector.onAutoPausedPoint(
            MovementSample(location, millis: effectiveMillis)
        )
        guard case .autoResume = transition else {
            return
        }
        let resumed = session.copyWith(
            status: ActiveActivitySessionData.statusRecording,
            resumedAt: .some(IsoTime.format(Date(timeIntervalSince1970: Double(effectiveMillis) / 1000))),
            pausedAt: .some(nil),
            pausedAutomatically: false,
            pauses: SessionTiming.pausesEnded(session, atMillis: effectiveMillis)
        )
        guard await pipeline.saveSession(resumed) else {
            await stopAfterPersistenceFailure()
            return
        }
        segmenter.resumedFromPause = true
        pipeline.events.emitSession(
            type: ActivityRecorderCoordinator.eventAutoResumed,
            session: resumed
        )
        // Queue the state cue before this fix can enqueue a progress update.
        await announcements.speakTransitionCue(autoPaused: false)
        // Persist this same triggering fix as the first point of the new
        // segment, matching the manual resume flow (`resumedFromPause` forces
        // a segment break above).
        await handleActiveLocationFix(resumed, location)
        await announcements.scheduleNextTimeAnnouncement()
    }

    /// Auto-pauses once the stillness reaches the pause delay while the
    /// device stays stationary.
    ///
    /// Core Location stops delivering fixes while the device is stationary,
    /// so no further fix would reach the detector to time the stillness.
    /// Does nothing when one is already pending, auto-pause is off, or the
    /// recording is not active.
    func scheduleStationaryAutoPause() async {
        guard !stationaryAutoPause.isScheduled,
              let dueAtMillis = autoPauseDetector?.autoPauseDueAtMillis,
              await store.loadSession()?.status == ActiveActivitySessionData.statusRecording else {
            return
        }
        let delayMillis = max(0, dueAtMillis - LocationFixPolicy.nowMillis())
        stationaryAutoPause.schedule(afterNanoseconds: UInt64(delayMillis) * 1_000_000) { [weak self] in
            await self?.autoPauseWhileStationary(atMillis: LocationFixPolicy.nowMillis())
        }
    }

    /// Applies a pending stationary auto-pause that came due before
    /// [millis], the time of a fix showing the device moving again.
    ///
    /// iOS can suspend the app while the stream is stopped for a stationary
    /// device, so the scheduled pause may not have run yet when movement
    /// wakes the app. Without this the moving fix would reset the stillness
    /// timer and the stop would count as recorded time.
    func applyOverdueStationaryAutoPause(atMillis millis: Int64) async {
        guard stationaryAutoPause.isScheduled,
              let dueAtMillis = autoPauseDetector?.autoPauseDueAtMillis,
              millis >= dueAtMillis else {
            return
        }
        stationaryAutoPause.cancel()
        await autoPauseWhileStationary(atMillis: millis)
    }

    /// Auto-pauses, back-dated to the start of the stillness, when the stillness
    /// reached the pause delay by [millis].
    private func autoPauseWhileStationary(atMillis millis: Int64) async {
        guard let detector = autoPauseDetector,
              let session = await store.loadSession(),
              session.status == ActiveActivitySessionData.statusRecording else {
            return
        }
        if case .autoPause = detector.onStationary(atMillis: millis) {
            await transitionToAutoPaused(session, nowMillis: millis)
        }
    }

    func transitionToAutoPaused(_ session: ActiveActivitySessionData, nowMillis: Int64) async {
        stationaryAutoPause.cancel()
        // Back-date the pause to when the stillness started so the stillness
        // delay is not counted as recorded time, but not into the pause before
        // it.
        let anchorMillis = IsoTime.toEpochMillisExact(session.resumedAt ?? session.startedAt)
        var pausedAtMillis = min(autoPauseDetector?.stillSinceMillis ?? nowMillis, nowMillis)
        if let anchorMillis = anchorMillis {
            pausedAtMillis = max(pausedAtMillis, min(anchorMillis, nowMillis))
        }
        let paused = session.copyWith(
            status: ActiveActivitySessionData.statusPaused,
            pausedAt: .some(IsoTime.format(Date(timeIntervalSince1970: Double(pausedAtMillis) / 1000))),
            elapsedDurationSeconds: SessionTiming.elapsedSeconds(session, referenceMillis: pausedAtMillis),
            pausedAutomatically: true
        )
        guard await pipeline.saveSession(paused) else {
            await stopAfterPersistenceFailure()
            return
        }
        pipeline.events.emitSession(
            type: ActivityRecorderCoordinator.eventAutoPaused,
            session: paused
        )
        // Cancel queued progress speech before announcing the state change.
        AudioAnnouncer.shared.stop()
        await announcements.speakTransitionCue(autoPaused: true)
        await announcements.flush()
        announcements.cancelTimeAnnouncement()
        // Deliberately does not call `stopCollection()`: an automatic pause
        // must keep monitoring location so movement can resume the recording
        // without user interaction, unlike a manual pause which stops
        // collection entirely (see `stopCollection`).
    }
}
