import Foundation

/// Spoken progress announcements for the recording `CoreLocationActivityRecorder`
/// collects.
///
/// Advances the announcement schedule on every stored point and on a one-shot
/// timer for time-based announcements, keeps progress in memory between
/// durable checkpoints, and speaks through the shared `AudioAnnouncer`.
/// Checkpoints are timed with `systemUptime`, so a wall-clock change cannot
/// trigger or skip one. Runs inside the recorder's pipeline operations, and
/// the timer runs as one, so the state is read and written in order with the
/// fixes.
@MainActor
final class ActivityAnnouncementController {
    static let minTimeAnnouncementIntervalSeconds = 60
    static let maxTimeAnnouncementIntervalSeconds = 3600

    private let store: ActiveActivityStore
    private let stateCache = AnnouncementStateCache()
    private let timeAnnouncement: PipelineTimer

    /// Whether the recorder is collecting; time announcements only run then.
    var isCollecting: () -> Bool = { false }

    init(pipeline: ActivityRecorderPipeline) {
        self.store = pipeline.store
        self.timeAnnouncement = PipelineTimer(pipeline: pipeline)
    }

    /// Whether a time-based announcement is scheduled. Exposed for tests.
    var isTimeAnnouncementScheduled: Bool {
        return timeAnnouncement.isScheduled
    }

    /// Takes the durable progress [state], for a collection (re)start.
    func restore(_ state: AnnouncementStateData?) {
        stateCache.reset()
        guard let state else {
            return
        }
        stateCache.restore(state, uptime: Self.uptime())
    }

    /// Schedules one pipeline operation at the next elapsed-time threshold.
    /// One-shot scheduling avoids polling and serializes state with GPS fixes.
    func scheduleNextTimeAnnouncement() async {
        cancelTimeAnnouncement()
        guard isCollecting(),
              let announcementState = await currentState(),
              announcementState.enabled,
              announcementState.isTimeBased,
              announcementState.timeIntervalSeconds >= Self.minTimeAnnouncementIntervalSeconds,
              announcementState.timeIntervalSeconds <= Self.maxTimeAnnouncementIntervalSeconds,
              announcementState.lastAnnouncedTimeIndex >= 0,
              announcementState.lastAnnouncedTimeIndex < Int.max,
              let session = await store.loadSession(),
              session.status == ActiveActivitySessionData.statusRecording else {
            return
        }
        let elapsedSeconds = SessionTiming.elapsedSeconds(
            session,
            referenceMillis: LocationFixPolicy.nowMillis()
        )
        let nextIndex = max(1, Int64(announcementState.lastAnnouncedTimeIndex) + 1)
        let thresholdResult = nextIndex.multipliedReportingOverflow(
            by: Int64(announcementState.timeIntervalSeconds)
        )
        guard !thresholdResult.overflow else {
            return
        }
        let remainingResult = thresholdResult.partialValue.subtractingReportingOverflow(
            Int64(elapsedSeconds)
        )
        guard !remainingResult.overflow else {
            return
        }
        let delay = Self.nanoseconds(seconds: max(1, remainingResult.partialValue))
        timeAnnouncement.schedule(afterNanoseconds: delay) { [weak self] in
            guard let self else {
                return
            }
            await self.announceTimeIfDue()
            await self.scheduleNextTimeAnnouncement()
        }
    }

    func cancelTimeAnnouncement() {
        timeAnnouncement.cancel()
    }

    /// Advances announcement progress for a stored point recorded at
    /// `millis` (the fix's own time) and speaks crossings.
    func announce(
        _ point: RecordedActivityPointData,
        atMillis millis: Int64,
        isNewSegment: Bool,
        session: ActiveActivitySessionData
    ) async {
        guard
            let announcementState = await currentState(),
            announcementState.enabled
        else {
            return
        }
        let result = AnnouncementScheduler.onFix(
            state: announcementState,
            latitude: point.latitude,
            longitude: point.longitude,
            timeMillis: millis,
            elapsedSeconds: SessionTiming.elapsedSeconds(session, referenceMillis: millis),
            isNewSegment: isNewSegment
        )
        guard await checkpoint(result.state, persistBeforeSpeech: !result.announcements.isEmpty) else {
            return
        }
        speak(result.announcements, state: announcementState)
    }

    /// Speaks the auto-pause or auto-resume cue, when configured.
    func speakTransitionCue(autoPaused: Bool) async {
        guard
            let announcementState = await currentState(),
            let message = announcementState.transitionMessage(autoPaused: autoPaused)
        else {
            return
        }
        speak([message], state: announcementState)
    }

    /// Speaks the lap a Lap press closed, when announcements are on and a
    /// lap sentence is configured, and starts the next lap at the current
    /// distance and the press's moving seconds. [session] is the session
    /// with the press's mark last in `laps`. Makes the new lap start durable
    /// before the speech, like threshold progress, so a collection restart
    /// (which restores the stored state) measures the next lap from it.
    func announceLap(session: ActiveActivitySessionData) async {
        guard let mark = session.laps.last,
              let announcementState = await currentState() else {
            return
        }
        let distanceMeters = announcementState.cumulativeDistanceMeters
        let lapStarted = announcementState.copyWith(
            lapStartDistanceMeters: distanceMeters,
            lapStartElapsedSeconds: mark.elapsedSeconds
        )
        guard await checkpoint(lapStarted, persistBeforeSpeech: true),
              announcementState.enabled,
              !announcementState.lapMessageTemplate
                .trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        speak([AnnouncementSpeechBuilder.buildLap(
            state: announcementState,
            lap: session.laps.count,
            distanceMeters: max(0, distanceMeters - announcementState.lapStartDistanceMeters),
            elapsedSeconds: max(0, mark.elapsedSeconds - announcementState.lapStartElapsedSeconds)
        )], state: announcementState)
    }

    /// Makes in-memory progress durable, for a collection stop or pause.
    func flush() async {
        let uptime = Self.uptime()
        guard let state = stateCache.stateToPersist(uptime: uptime, force: true),
              await store.saveAnnouncementState(state) else {
            return
        }
        stateCache.markPersisted(uptime: uptime)
    }

    // MARK: - Private

    /// Advances a time-based schedule without waiting for another GPS fix.
    private func announceTimeIfDue() async {
        guard isCollecting(),
              let announcementState = await currentState(),
              announcementState.enabled,
              announcementState.isTimeBased,
              let session = await store.loadSession(),
              session.status == ActiveActivitySessionData.statusRecording else {
            return
        }
        let result = AnnouncementScheduler.onElapsedTime(
            state: announcementState,
            elapsedSeconds: SessionTiming.elapsedSeconds(
                session,
                referenceMillis: LocationFixPolicy.nowMillis()
            )
        )
        guard result.state != announcementState else {
            return
        }
        guard await checkpoint(result.state, persistBeforeSpeech: !result.announcements.isEmpty) else {
            return
        }
        speak(result.announcements, state: announcementState)
    }

    private func speak(_ texts: [String], state: AnnouncementStateData) {
        for text in texts {
            AudioAnnouncer.shared.speak(
                text,
                duck: state.duckOtherAudio,
                languageTag: state.languageTag
            )
        }
    }

    private func currentState() async -> AnnouncementStateData? {
        if let state = stateCache.state {
            return state
        }
        guard let state = await store.loadAnnouncementState() else {
            return nil
        }
        stateCache.restore(state, uptime: Self.uptime())
        return state
    }

    /// Keeps normal GPS progress in memory, checkpoints it periodically, and
    /// makes threshold progress durable before the corresponding speech.
    private func checkpoint(
        _ state: AnnouncementStateData,
        persistBeforeSpeech: Bool
    ) async -> Bool {
        let previousState = stateCache.state
        stateCache.update(state)
        let uptime = Self.uptime()
        guard let stateToPersist = stateCache.stateToPersist(
            uptime: uptime,
            force: persistBeforeSpeech
        ) else {
            return true
        }
        guard await store.saveAnnouncementState(stateToPersist) else {
            if persistBeforeSpeech, let previousState {
                stateCache.update(previousState)
            }
            return !persistBeforeSpeech
        }
        stateCache.markPersisted(uptime: uptime)
        return true
    }

    private static func uptime() -> TimeInterval {
        return ProcessInfo.processInfo.systemUptime
    }

    private static func nanoseconds(seconds: Int64) -> UInt64 {
        let result = UInt64(clamping: seconds).multipliedReportingOverflow(by: 1_000_000_000)
        return result.overflow ? UInt64.max : result.partialValue
    }
}
