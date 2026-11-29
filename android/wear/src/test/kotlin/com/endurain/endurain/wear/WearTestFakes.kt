package com.endurain.endurain.wear

import com.endurain.endurain.watchlink.WatchActivityType
import com.endurain.endurain.watchlink.WatchSettings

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
    var endFailure: Exception? = null
    var endReportsEnded = true
    var otherApp = false
    var otherAppFailure: Exception? = null
    var registeredBeforePrepare: Boolean? = null
    var registered: ExerciseListener? = null
    var startedMetrics: Set<WorkoutMetric>? = null

    var autoPauseSupported = true
    var startedAutoPause: Boolean? = null

    override suspend fun support(type: WatchActivityType) = supported?.let { ExerciseSupport(it, autoPauseSupported) }

    override suspend fun prepare(type: WatchActivityType, metrics: Set<WorkoutMetric>) {
        registeredBeforePrepare = registered != null
        prepared++
    }

    override suspend fun start(
        type: WatchActivityType,
        metrics: Set<WorkoutMetric>,
        autoPause: Boolean,
    ) {
        startFailure?.let { throw it }
        started++
        startedMetrics = metrics
        startedAutoPause = autoPause
    }

    override suspend fun pause() {
        paused++
    }

    override suspend fun resume() {}

    override suspend fun end() {
        ended++
        endFailure?.let { throw it }
        if (endReportsEnded) registered?.onUpdate(ExerciseSnapshot(GatewayExerciseState.ENDED))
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

    override fun nowMillis() = clock()
}

internal class FakeCountdownSetting(override var seconds: Int = 0) : CountdownSetting

internal class FakeWatchSettingsStore(var settings: WatchSettings? = null) : WatchSettingsStore {
    override fun load(): WatchSettings? = settings

    override fun save(settings: WatchSettings) {
        this.settings = settings
    }
}
