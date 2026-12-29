package com.endurain.endurain.wear

import com.endurain.endurain.watchlink.HandoffFileStore
import com.endurain.endurain.watchlink.WatchAccount
import com.endurain.endurain.watchlink.WatchActivityType
import com.endurain.endurain.watchlink.WatchFavoriteActivityTypes
import com.endurain.endurain.watchlink.WatchSplitInterval
import com.endurain.endurain.watchlink.WatchSplitUnit
import kotlinx.coroutines.flow.MutableStateFlow
import java.io.File
import java.util.concurrent.TimeUnit

// Fakes of the recorder's collaborators, shared by the JVM tests.

internal class FakeGateway : ExerciseGateway {
    var supported: Set<WorkoutMetric>? = WorkoutMetric.entries.toSet()
    val ownership = ArrayDeque<Result<Boolean>>()
    var ownershipCalls = 0
    var prepared = 0
    var started = 0
    var paused = 0
    var ended = 0
    var startFailure: Exception? = null
    var registrationFailureOnStart: Exception? = null
    /** What the exercise reports while [prepare] or [start] runs. */
    var updateOnPrepare: ExerciseSnapshot? = null
    var updateOnStart: ExerciseSnapshot? = null
    var endFailure: Exception? = null
    var endReportsEnded = true
    var otherApp = false
    var otherAppFailure: Exception? = null
    var registeredBeforePrepare: Boolean? = null
    var registered: ExerciseListener? = null
    var startedMetrics: Set<WorkoutMetric>? = null

    var autoPauseSupported = true
    var startedAutoPause: Boolean? = null

    var splitMilestones: Set<WatchSplitUnit> = WatchSplitUnit.entries.toSet()
    val addedMilestones = mutableListOf<WatchSplitInterval>()
    var milestoneFailure: Exception? = null

    override suspend fun support(type: WatchActivityType) = supported?.let { ExerciseSupport(it, autoPauseSupported, splitMilestones) }

    override suspend fun prepare(type: WatchActivityType, metrics: Set<WorkoutMetric>) {
        registeredBeforePrepare = registered != null
        prepared++
        updateOnPrepare?.let { registered?.onUpdate(it) }
    }

    override suspend fun start(
        type: WatchActivityType,
        metrics: Set<WorkoutMetric>,
        autoPause: Boolean,
    ) {
        startFailure?.let { throw it }
        registrationFailureOnStart?.let { registered?.onRegistrationFailed(it) }
        started++
        startedMetrics = metrics
        startedAutoPause = autoPause
        updateOnStart?.let { registered?.onUpdate(it) }
    }

    override suspend fun addSplitMilestone(interval: WatchSplitInterval) {
        milestoneFailure?.let { throw it }
        addedMilestones += interval
    }

    override suspend fun pause() {
        paused++
    }

    override suspend fun resume() {}

    override suspend fun end() {
        ended++
        endFailure?.let { throw it }
        if (endReportsEnded) registered?.onUpdate(ExerciseSnapshot(GatewayExerciseState.ENDED, GatewayEndReason.USER))
    }

    override suspend fun ownsRunningExercise(): Boolean {
        ownershipCalls++
        return ownership.removeFirst().getOrThrow()
    }

    override suspend fun otherAppHasExercise(): Boolean {
        otherAppFailure?.let { throw it }
        return otherApp
    }

    override fun setListener(listener: ExerciseListener) {
        registered = listener
    }

    override suspend fun clearListener() {
        registered = null
    }
}

internal class FakePlatform(private val clock: () -> Long) : WorkoutPlatform {
    override val sdkInt = 34
    var services = 0
    var serviceStops = 0
    var ticks = 0
    var startVibrations = 0
    var autoPauseVibrations = 0
    var splitVibrations = 0
    var endedEarlyNotices = 0
    var interruptedNoticesCleared = 0
    var statusUpdates = 0
    var lastStatus: RecordingStatus? = null

    var denied: Set<String> = emptySet()

    override fun isGranted(permission: String) = permission !in denied

    override fun startService(
        countingDown: Boolean,
        status: RecordingStatus?,
    ) {
        services++
        if (status != null) lastStatus = status
    }

    override fun updateStatus(status: RecordingStatus) {
        statusUpdates++
        lastStatus = status
    }

    override fun stopService() {
        serviceStops++
    }

    override fun vibrateTick() {
        ticks++
    }

    override fun vibrateStart() {
        startVibrations++
    }

    override fun vibrateAutoPause() {
        autoPauseVibrations++
    }

    override fun vibrateSplit() {
        splitVibrations++
    }

    override fun notifyWorkoutEndedEarly() {
        endedEarlyNotices++
    }

    override fun clearWorkoutInterrupted() {
        interruptedNoticesCleared++
    }

    override fun nowMillis() = clock()

    override fun imperialUnits() = false
}

internal class FakeCountdownSetting(override var seconds: Int = 0) : CountdownSetting

internal class FakeWatchSettingsStore(
    var autoPauseEnabled: Boolean? = null,
    var imperialUnits: Boolean? = null,
    var splitIntervals: String? = null,
    var account: WatchAccount? = null,
) : WatchSettingsStore {
    override val favoriteActivityTypes = MutableStateFlow(WatchFavoriteActivityTypes.DEFAULTS)

    override fun autoPauseEnabled(): Boolean? = autoPauseEnabled

    override fun imperialUnits(): Boolean? = imperialUnits

    override fun splitIntervals(): String? = splitIntervals

    override fun account(): WatchAccount? = account

    override fun save(settings: PhoneSettings) {
        settings.autoPauseEnabled?.let { autoPauseEnabled = it }
        settings.imperialUnits?.let { imperialUnits = it }
        splitIntervals = settings.splitIntervals
        favoriteActivityTypes.value = WatchFavoriteActivityTypes.resolve(settings.favoriteActivityTypes)
        account = settings.account
    }
}

/** [count] workouts waiting for the phone, queued a day apart from the start of 2027 on. */
internal fun waitingWorkouts(count: Int): List<HandoffFileStore.Entry> =
    (0 until count).map { HandoffFileStore.Entry("w$it", File("w$it"), 1_800_000_000_000L + TimeUnit.DAYS.toMillis(it.toLong())) }
