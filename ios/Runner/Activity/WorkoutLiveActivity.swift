import ActivityKit
import Foundation
import os

/// Keeps the Live Activity of a recording in step with its durable session.
///
/// The session's state (recording, paused, finished) and timing come from
/// the recorder pipeline, which reports every write of the durable session
/// through `sessionDidChange`, so the elapsed time and the paused state stay right
/// even while Flutter is not running. The distance and pace or speed come from
/// Flutter (`updateMetrics`), already formatted the way the recording screen
/// shows them, or from a `LiveActivityCounter` after a relaunch, until Flutter
/// is back. The activity starts with the first metrics of a recording,
/// which arrive while the app is in front, and ends when the recording is
/// stopped or discarded.
///
/// While it records, the activity goes stale [staleAfter] after its last
/// refresh, and the app refreshes it every [refreshInterval] for as long as
/// it runs. An activity left behind by an app that is gone (closed from the
/// app switcher, or stopped by the system) so goes stale, and the widget asks
/// the user to open the app instead of counting on.
@MainActor
final class WorkoutLiveActivity {
    nonisolated private static let log = AppLogger.make(category: "WorkoutLiveActivity")

    nonisolated static let staleAfter: TimeInterval = 120
    nonisolated static let refreshInterval: Duration = .seconds(60)

    /// The latest metrics Flutter sent, and the session they belong to.
    private var metrics: WorkoutActivityAttributes.Metrics?
    private var metricsSessionId: String?

    /// Counts the recording after a relaunch; nil once Flutter sends its metrics.
    private var counter: LiveActivityCounter?

    /// The session last reported, and the update that clears the speed when no
    /// point follows the last one; both only used with [counter].
    private var lastSession: ActiveActivitySessionData?
    private var speedTimeoutTask: Task<Void, Never>?

    /// The state this process last asked of each activity, by ID. A new
    /// state is compared with this rather than with the one shown, which lags
    /// behind while an update is queued. An activity with none here, such as
    /// one shown before a relaunch, is always updated, which also brings its
    /// stale date forward.
    private var requestedStates: [String: WorkoutActivityAttributes.ContentState] = [:]

    /// Refreshes the stale date of the recording activities while one records.
    private var refreshTask: Task<Void, Never>?

    /// The last queued ActivityKit call. Each call waits for the one before,
    /// so they apply in the order they were made and the latest state wins.
    private var lastOperation: Task<Void, Never>?

    /// Shows [metrics] for the recording [localSessionId], given the stored
    /// [session]. Ignored when that recording is no longer the active one.
    func updateMetrics(
        _ metrics: WorkoutActivityAttributes.Metrics,
        localSessionId: String,
        session: ActiveActivitySessionData?
    ) {
        guard let session, session.localSessionId == localSessionId else {
            return
        }
        self.metrics = metrics
        metricsSessionId = localSessionId
        stopCounting()
        sessionDidChange(session)
    }

    /// Takes over from Flutter after a relaunch: goes on from the points of
    /// [session] in [store], when an activity shows it.
    func countAfterRelaunch(_ session: ActiveActivitySessionData?, store: ActiveActivityStore) async {
        guard let session,
              let shown = Activity<WorkoutActivityAttributes>.activities
                  .first(where: { $0.attributes.localSessionId == session.localSessionId })
        else {
            return
        }
        let counter = LiveActivityCounter(
            localSessionId: session.localSessionId,
            sent: shown.content.state.metrics
        )
        await counter.countStoredPoints(in: store)
        self.counter = counter
    }

    /// Counts [point], which was just stored, while Flutter does not.
    func pointStored(_ point: RecordedActivityPointData) {
        guard let counter, let session = lastSession else {
            return
        }
        counter.pointStored(point, now: Date())
        sessionDidChange(session)
        speedTimeoutTask?.cancel()
        speedTimeoutTask = Task { [weak self] in
            guard (try? await Task.sleep(for: .seconds(LiveActivityCounter.speedTimeout))) != nil,
                  let self, let session = self.lastSession else {
                return
            }
            self.sessionDidChange(session)
        }
    }

    private func stopCounting() {
        counter = nil
        speedTimeoutTask?.cancel()
        speedTimeoutTask = nil
    }

    /// Brings the Live Activity in line with [session]: ends it when there is
    /// no recording or it finished, otherwise updates it, or starts it once
    /// metrics for the recording are known. Ends activities left behind by
    /// any other recording.
    func sessionDidChange(_ session: ActiveActivitySessionData?) {
        defer { keepRefreshing() }
        lastSession = session
        if session?.localSessionId != counter?.localSessionId {
            stopCounting()
        }
        if session?.status != ActiveActivitySessionData.statusRecording {
            counter?.paused()
        }
        let activities = Activity<WorkoutActivityAttributes>.activities
        guard let session, session.status != ActiveActivitySessionData.statusCompleted else {
            end(activities)
            return
        }
        let current = activities.first { $0.attributes.localSessionId == session.localSessionId }
        end(activities.filter { $0.id != current?.id })
        // After a relaunch only the activity itself still holds the metrics.
        let latestMetrics = metricsSessionId == session.localSessionId ? metrics : nil
        guard let metrics = latestMetrics ?? counter?.metrics(now: Date()) ?? current?.content.state.metrics else {
            return
        }
        let state = Self.contentState(
            for: session,
            metrics: metrics,
            nowMillis: LocationFixPolicy.nowMillis()
        )
        if let current {
            let activityId = current.id
            guard requestedStates[activityId] != state else {
                return
            }
            requestedStates[activityId] = state
            enqueue {
                await Self.update(activityId: activityId, to: state)
            }
            return
        }
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            return
        }
        do {
            let activity = try Activity.request(
                attributes: WorkoutActivityAttributes(localSessionId: session.localSessionId),
                content: ActivityContent(state: state, staleDate: Self.staleDate(for: state, now: Date()))
            )
            requestedStates[activity.id] = state
        } catch {
            // iOS starts a Live Activity only while the app is in front, for
            // example not after a start countdown that ended on a locked
            // screen. The next metrics update tries again.
            Self.log.info("Live Activity not started: \(error.localizedDescription, privacy: .private)")
        }
    }

    /// The Live Activity content for [session]: its elapsed-time counter
    /// running from the recorded time so far while it records, or stopped at
    /// the pause.
    static func contentState(
        for session: ActiveActivitySessionData,
        metrics: WorkoutActivityAttributes.Metrics,
        nowMillis: Int64
    ) -> WorkoutActivityAttributes.ContentState {
        if let counterStart = SessionTiming.counterStartMillis(session, nowMillis: nowMillis) {
            return WorkoutActivityAttributes.ContentState(
                timerStart: date(counterStart),
                pausedAt: nil,
                metrics: metrics
            )
        }
        let elapsedMillis = Int64(session.elapsedDurationSeconds) * 1000
        let pausedAtMillis = IsoTime.toEpochMillis(session.pausedAt) ?? nowMillis
        return WorkoutActivityAttributes.ContentState(
            timerStart: date(pausedAtMillis - elapsedMillis),
            pausedAt: date(pausedAtMillis),
            metrics: metrics
        )
    }

    /// When the content of [state] goes stale if not refreshed by [now]: never
    /// while paused, since a paused recording shows nothing that changes.
    nonisolated static func staleDate(
        for state: WorkoutActivityAttributes.ContentState,
        now: Date
    ) -> Date? {
        return state.isPaused ? nil : now.addingTimeInterval(staleAfter)
    }

    private static func date(_ millis: Int64) -> Date {
        return Date(timeIntervalSince1970: Double(millis) / 1000)
    }

    private func end(_ activities: [Activity<WorkoutActivityAttributes>]) {
        for activityId in activities.map(\.id) {
            requestedStates[activityId] = nil
            enqueue {
                await Self.end(activityId: activityId)
            }
        }
    }

    /// Runs the refresh while an activity shows a recording, and stops it
    /// once none does.
    private func keepRefreshing() {
        guard requestedStates.values.contains(where: { !$0.isPaused }) else {
            refreshTask?.cancel()
            refreshTask = nil
            return
        }
        guard refreshTask == nil else {
            return
        }
        refreshTask = Task { [weak self] in
            while (try? await Task.sleep(for: Self.refreshInterval)) != nil, let self {
                self.refreshRecordingActivities()
            }
        }
    }

    private func refreshRecordingActivities() {
        for (activityId, state) in requestedStates where !state.isPaused {
            enqueue {
                await Self.update(activityId: activityId, to: state)
            }
        }
    }

    private func enqueue(_ operation: @escaping @Sendable () async -> Void) {
        let previous = lastOperation
        lastOperation = Task {
            await previous?.value
            await operation()
        }
    }

    // `Activity` is not `Sendable`, so these look the activity up again off
    // the main actor instead of handing it over.

    nonisolated private static func update(
        activityId: String,
        to state: WorkoutActivityAttributes.ContentState
    ) async {
        for activity in Activity<WorkoutActivityAttributes>.activities where activity.id == activityId {
            await activity.update(ActivityContent(state: state, staleDate: staleDate(for: state, now: Date())))
        }
    }

    nonisolated private static func end(activityId: String) async {
        for activity in Activity<WorkoutActivityAttributes>.activities where activity.id == activityId {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }
}

extension WorkoutActivityAttributes.Metrics {
    /// Reads the metrics from the `updateLiveActivity` channel arguments, or
    /// returns nil when one is missing.
    init?(channelArguments arguments: [String: Any]?) {
        guard
            let title = arguments?["title"] as? String,
            let distanceLabel = arguments?["distanceLabel"] as? String,
            let distanceValue = arguments?["distanceValue"] as? String,
            let speedLabel = arguments?["speedLabel"] as? String,
            let speedValue = arguments?["speedValue"] as? String,
            let pausedLabel = arguments?["pausedLabel"] as? String,
            let staleLabel = arguments?["staleLabel"] as? String,
            let format = WorkoutActivityAttributes.MetricsFormat(
                channelArguments: arguments?["metricsFormat"] as? [String: Any]
            )
        else {
            return nil
        }
        self.init(
            title: title,
            distanceLabel: distanceLabel,
            distanceValue: distanceValue,
            speedLabel: speedLabel,
            speedValue: speedValue,
            pausedLabel: pausedLabel,
            staleLabel: staleLabel,
            format: format
        )
    }
}
