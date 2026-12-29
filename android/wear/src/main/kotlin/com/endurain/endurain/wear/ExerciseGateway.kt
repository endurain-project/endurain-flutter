package com.endurain.endurain.wear

import android.annotation.SuppressLint
import android.content.Context
import android.os.SystemClock
import androidx.core.content.ContextCompat
import androidx.health.services.client.ExerciseClient
import androidx.health.services.client.ExerciseUpdateCallback
import androidx.health.services.client.HealthServices
import androidx.health.services.client.data.AggregateDataType
import androidx.health.services.client.data.Availability
import androidx.health.services.client.data.ComparisonType
import androidx.health.services.client.data.DataType
import androidx.health.services.client.data.DataTypeAvailability
import androidx.health.services.client.data.DataTypeCondition
import androidx.health.services.client.data.DeltaDataType
import androidx.health.services.client.data.ExerciseConfig
import androidx.health.services.client.data.ExerciseEndReason
import androidx.health.services.client.data.ExerciseGoal
import androidx.health.services.client.data.ExerciseLapSummary
import androidx.health.services.client.data.ExerciseState
import androidx.health.services.client.data.ExerciseTrackedStatus
import androidx.health.services.client.data.ExerciseType
import androidx.health.services.client.data.ExerciseTypeCapabilities
import androidx.health.services.client.data.ExerciseUpdate
import androidx.health.services.client.data.LocationAccuracy
import androidx.health.services.client.data.LocationAvailability
import androidx.health.services.client.data.WarmUpConfig
import com.endurain.endurain.watchlink.WatchActivityType
import com.endurain.endurain.watchlink.WatchSplitInterval
import com.endurain.endurain.watchlink.WatchSplitUnit
import kotlinx.coroutines.guava.await
import java.time.Instant
import kotlin.math.roundToInt

/** A GPS fix of an [ExerciseSnapshot], already in wall-clock time. */
data class GatewayLocation(
    val timestampMillis: Long,
    val latitude: Double,
    val longitude: Double,
    val altitude: Double,
    val bearing: Double,
    val horizontalErrorMeters: Double?,
    val verticalErrorMeters: Double?,
)

/**
 * Where the exercise is in its life, reduced to what the recorder acts on.
 * [AUTO_PAUSED] is a pause Health Services made on its own; [PAUSED] is the user's.
 */
enum class GatewayExerciseState { ACTIVE, PAUSED, AUTO_PAUSED, ENDED, OTHER }

/** Why an exercise ended, reduced to what the recorder acts on. [USER] is this app's own request to end it. */
enum class GatewayEndReason { USER, OTHER_APP, PERMISSION_LOST, PAUSED_TOO_LONG, OTHER }

/** One heart-rate reading of an update, with the time it was taken. */
data class HeartRateSample(
    val bpm: Int,
    val atMillis: Long,
)

/** The current speed, with the time it was taken. */
data class SpeedSample(
    val metersPerSecond: Double,
    val atMillis: Long,
)

/** One Health Services update, free of Health Services types so the recorder is testable on the JVM. */
data class ExerciseSnapshot(
    val state: GatewayExerciseState,
    /** Null while the exercise has not ended. */
    val endReason: GatewayEndReason? = null,
    /** Every heart-rate reading of the update, oldest first: Health Services batches them (screen off). */
    val heartRates: List<HeartRateSample> = emptyList(),
    val distanceTotalMeters: Double? = null,
    /** The newest speed of the update; null when it brought none. */
    val speed: SpeedSample? = null,
    /** Kilocalories burned since the exercise started, resting and active. */
    val caloriesTotal: Double? = null,
    /** The moving time Health Services had counted at [activeDurationAtMillis]. */
    val activeDurationMillis: Long? = null,
    /** When Health Services made that active-duration checkpoint, in epoch milliseconds. */
    val activeDurationAtMillis: Long? = null,
    val locations: List<GatewayLocation> = emptyList(),
)

/** What this watch can record for an activity. */
data class ExerciseSupport(
    val metrics: Set<WorkoutMetric>,
    /** Whether Health Services can pause and resume this activity on its own. */
    val autoPause: Boolean,
    /** The splits Health Services can report as they close ([ExerciseGateway.addSplitMilestone]). */
    val splitMilestones: Set<WatchSplitUnit>,
)

/** How well a sensor delivers right now. */
enum class SensorStatus { UNKNOWN, AVAILABLE, ACQUIRING, UNAVAILABLE }

interface ExerciseListener {
    fun onUpdate(snapshot: ExerciseSnapshot)

    fun onAvailabilityChanged(
        metric: WorkoutMetric,
        status: SensorStatus,
    )

    fun onRegistrationFailed(error: Throwable)
}

/**
 * The part of Health Services the recorder depends on. The real
 * implementation wraps [ExerciseClient]; tests use a fake.
 */
interface ExerciseGateway {
    /** What this watch can record for [type], or null when it cannot record it at all. */
    suspend fun support(type: WatchActivityType): ExerciseSupport?

    /** Warms the sensors up for a countdown. */
    suspend fun prepare(
        type: WatchActivityType,
        metrics: Set<WorkoutMetric>,
    )

    /** Starts recording [metrics]; with [autoPause], Health Services pauses while the user stands still. */
    suspend fun start(
        type: WatchActivityType,
        metrics: Set<WorkoutMetric>,
        autoPause: Boolean,
    )

    /**
     * Makes Health Services send an update each time the running exercise
     * completes another [interval], rather than only with the next batch,
     * which can take minutes with the screen off. It keeps doing so when the
     * app is restarted.
     */
    suspend fun addSplitMilestone(interval: WatchSplitInterval)

    suspend fun pause()

    suspend fun resume()

    suspend fun end()

    /** Whether this app owns the exercise Health Services is running. Throws when it cannot tell. */
    suspend fun ownsRunningExercise(): Boolean

    /**
     * Whether another app is recording an exercise, which starting ours
     * would end. Throws when it cannot tell.
     */
    suspend fun otherAppHasExercise(): Boolean

    fun setListener(listener: ExerciseListener)

    suspend fun clearListener()
}

class HealthServicesExerciseGateway(context: Context) : ExerciseGateway {
    // Updates are delivered on the main thread, where the recorder keeps its
    // state; the recorder moves the file writes off it. Passed explicitly so
    // the callback does not depend on the client's default executor.
    private val callbackExecutor = ContextCompat.getMainExecutor(context.applicationContext)
    private val client: ExerciseClient by lazy { HealthServices.getClient(context.applicationContext).exerciseClient }
    private var registered: ExerciseUpdateCallback? = null

    override suspend fun support(type: WatchActivityType): ExerciseSupport? {
        val exerciseType = exerciseType(type)
        val capabilities = client.getCapabilitiesAsync().await()
        if (exerciseType !in capabilities.supportedExerciseTypes) return null
        val typeCapabilities = capabilities.getExerciseTypeCapabilities(exerciseType)
        val supported = typeCapabilities.supportedDataTypes
        return ExerciseSupport(
            metrics = WorkoutMetric.entries.filter { dataType(it) in supported }.toSet(),
            autoPause = typeCapabilities.supportsAutoPauseAndResume,
            splitMilestones = splitMilestones(typeCapabilities),
        )
    }

    override suspend fun prepare(
        type: WatchActivityType,
        metrics: Set<WorkoutMetric>,
    ) {
        // Health Services warms up only heart rate and location; the other
        // metrics (distance, speed) need nothing before the start.
        val warmUpTypes =
            metrics
                .filter { it == WorkoutMetric.HEART_RATE || it == WorkoutMetric.LOCATION }
                .map(Companion::dataType)
                .filterIsInstance<DeltaDataType<*, *>>()
                .toSet()
        client.prepareExerciseAsync(WarmUpConfig(exerciseType(type), warmUpTypes)).await()
    }

    override suspend fun start(
        type: WatchActivityType,
        metrics: Set<WorkoutMetric>,
        autoPause: Boolean,
    ) {
        val dataTypes = metrics.map(Companion::dataType).toSet()
        val config =
            ExerciseConfig.builder(exerciseType(type))
                .setDataTypes(dataTypes)
                .setIsAutoPauseAndResumeEnabled(autoPause)
                .setIsGpsEnabled(DataType.LOCATION in dataTypes)
                .build()
        client.startExerciseAsync(config).await()
    }

    override suspend fun addSplitMilestone(interval: WatchSplitInterval) {
        client.addGoalToActiveExerciseAsync(splitMilestone(interval)).await()
    }

    override suspend fun pause() {
        client.pauseExerciseAsync().await()
    }

    override suspend fun resume() {
        client.resumeExerciseAsync().await()
    }

    override suspend fun end() {
        client.endExerciseAsync().await()
    }

    // The ExerciseTrackedStatus constants are public API; lint misreads the
    // library's restriction on their companion object.
    @SuppressLint("RestrictedApi")
    override suspend fun ownsRunningExercise(): Boolean =
        trackedStatus() == ExerciseTrackedStatus.OWNED_EXERCISE_IN_PROGRESS

    @SuppressLint("RestrictedApi")
    override suspend fun otherAppHasExercise(): Boolean =
        trackedStatus() == ExerciseTrackedStatus.OTHER_APP_IN_PROGRESS

    private suspend fun trackedStatus(): Int = client.getCurrentExerciseInfoAsync().await().exerciseTrackedStatus

    override fun setListener(listener: ExerciseListener) {
        val callback =
            object : ExerciseUpdateCallback {
                override fun onExerciseUpdateReceived(update: ExerciseUpdate) {
                    listener.onUpdate(snapshot(update))
                }

                override fun onLapSummaryReceived(lapSummary: ExerciseLapSummary) {}

                override fun onRegistered() {}

                override fun onRegistrationFailed(throwable: Throwable) {
                    listener.onRegistrationFailed(throwable)
                }

                override fun onAvailabilityChanged(
                    dataType: DataType<*, *>,
                    availability: Availability,
                ) {
                    val metric = metric(dataType) ?: return
                    listener.onAvailabilityChanged(metric, status(availability))
                }
            }
        registered = callback
        client.setUpdateCallback(callbackExecutor, callback)
    }

    override suspend fun clearListener() {
        val callback = registered ?: return
        registered = null
        client.clearUpdateCallbackAsync(callback).await()
    }

    private fun snapshot(update: ExerciseUpdate): ExerciseSnapshot {
        val bootInstant = Instant.ofEpochMilli(System.currentTimeMillis() - SystemClock.elapsedRealtime())
        val metrics = update.latestMetrics
        val state = update.exerciseStateInfo.state
        return ExerciseSnapshot(
            state =
                when {
                    state.isEnded -> GatewayExerciseState.ENDED
                    state == ExerciseState.AUTO_PAUSED -> GatewayExerciseState.AUTO_PAUSED
                    state.isPaused -> GatewayExerciseState.PAUSED
                    state == ExerciseState.ACTIVE -> GatewayExerciseState.ACTIVE
                    else -> GatewayExerciseState.OTHER
                },
            endReason = if (state.isEnded) endReason(update.exerciseStateInfo.endReason) else null,
            heartRates =
                metrics.getData(DataType.HEART_RATE_BPM).map { sample ->
                    HeartRateSample(sample.value.roundToInt(), sample.getTimeInstant(bootInstant).toEpochMilli())
                },
            distanceTotalMeters = metrics.getData(DataType.DISTANCE_TOTAL)?.total,
            speed =
                metrics.getData(DataType.SPEED).lastOrNull()?.let { sample ->
                    SpeedSample(sample.value, sample.getTimeInstant(bootInstant).toEpochMilli())
                },
            caloriesTotal = metrics.getData(DataType.CALORIES_TOTAL)?.total,
            activeDurationMillis = update.activeDurationCheckpoint?.activeDuration?.toMillis(),
            activeDurationAtMillis = update.activeDurationCheckpoint?.time?.toEpochMilli(),
            locations =
                metrics.getData(DataType.LOCATION).map { sample ->
                    val accuracy = sample.accuracy as? LocationAccuracy
                    GatewayLocation(
                        timestampMillis = sample.getTimeInstant(bootInstant).toEpochMilli(),
                        latitude = sample.value.latitude,
                        longitude = sample.value.longitude,
                        // Unavailable values are NaN, which the mapper drops.
                        altitude = sample.value.altitude,
                        bearing = sample.value.bearing,
                        horizontalErrorMeters = accuracy?.horizontalPositionErrorMeters,
                        verticalErrorMeters = accuracy?.verticalPositionErrorMeters,
                    )
                },
        )
    }

    private fun status(availability: Availability): SensorStatus =
        when (availability) {
            DataTypeAvailability.AVAILABLE,
            LocationAvailability.ACQUIRED_TETHERED,
            LocationAvailability.ACQUIRED_UNTETHERED,
            -> SensorStatus.AVAILABLE
            DataTypeAvailability.ACQUIRING, LocationAvailability.ACQUIRING -> SensorStatus.ACQUIRING
            DataTypeAvailability.UNAVAILABLE,
            DataTypeAvailability.UNAVAILABLE_DEVICE_OFF_BODY,
            LocationAvailability.NO_GNSS,
            LocationAvailability.UNAVAILABLE,
            -> SensorStatus.UNAVAILABLE
            else -> SensorStatus.UNKNOWN
        }

    private fun metric(dataType: DataType<*, *>): WorkoutMetric? =
        when (dataType) {
            DataType.HEART_RATE_BPM -> WorkoutMetric.HEART_RATE
            DataType.LOCATION -> WorkoutMetric.LOCATION
            DataType.DISTANCE_TOTAL -> WorkoutMetric.DISTANCE
            DataType.SPEED -> WorkoutMetric.SPEED
            DataType.CALORIES_TOTAL -> WorkoutMetric.CALORIES
            else -> null
        }

    companion object {
        fun dataType(metric: WorkoutMetric): DataType<*, *> =
            when (metric) {
                WorkoutMetric.HEART_RATE -> DataType.HEART_RATE_BPM
                WorkoutMetric.LOCATION -> DataType.LOCATION
                WorkoutMetric.DISTANCE -> DataType.DISTANCE_TOTAL
                WorkoutMetric.SPEED -> DataType.SPEED
                WorkoutMetric.CALORIES -> DataType.CALORIES_TOTAL
            }

        private fun splitDataType(unit: WatchSplitUnit): AggregateDataType<out Number, *> =
            when (unit) {
                WatchSplitUnit.DISTANCE -> DataType.DISTANCE_TOTAL
                WatchSplitUnit.TIME -> DataType.ACTIVE_EXERCISE_DURATION_TOTAL
            }

        /** The splits a watch with [capabilities] can report as milestones. */
        fun splitMilestones(capabilities: ExerciseTypeCapabilities): Set<WatchSplitUnit> =
            WatchSplitUnit.entries
                .filter {
                    val comparisons = capabilities.supportedMilestones[splitDataType(it)].orEmpty()
                    ComparisonType.GREATER_THAN_OR_EQUAL in comparisons
                }.toSet()

        /** The milestone reached at each multiple of [interval]. */
        fun splitMilestone(interval: WatchSplitInterval): ExerciseGoal<out Number> =
            when (interval.unit) {
                WatchSplitUnit.DISTANCE -> milestone(DataType.DISTANCE_TOTAL, interval.distanceMeters)
                WatchSplitUnit.TIME -> milestone(DataType.ACTIVE_EXERCISE_DURATION_TOTAL, interval.timeSeconds.toLong())
            }

        private fun <T : Number> milestone(
            dataType: AggregateDataType<T, *>,
            every: T,
        ): ExerciseGoal<T> =
            ExerciseGoal.createMilestone(DataTypeCondition(dataType, every, ComparisonType.GREATER_THAN_OR_EQUAL), every)

        // The ExerciseEndReason constants are public API; lint misreads the
        // library's restriction on their companion object.
        @SuppressLint("RestrictedApi")
        fun endReason(reason: Int): GatewayEndReason =
            when (reason) {
                ExerciseEndReason.USER_END -> GatewayEndReason.USER
                ExerciseEndReason.AUTO_END_SUPERSEDED -> GatewayEndReason.OTHER_APP
                ExerciseEndReason.AUTO_END_PERMISSION_LOST -> GatewayEndReason.PERMISSION_LOST
                ExerciseEndReason.AUTO_END_PAUSE_EXPIRED -> GatewayEndReason.PAUSED_TOO_LONG
                else -> GatewayEndReason.OTHER
            }

        /**
         * The exercise Health Services records [type] as: the closest one it
         * has, so several types share one. A watch that lacks it reports it
         * unsupported ([support]).
         */
        fun exerciseType(type: WatchActivityType): ExerciseType =
            when (type) {
                WatchActivityType.RUN, WatchActivityType.TRAIL_RUN, WatchActivityType.TRACK_RUN -> ExerciseType.RUNNING
                WatchActivityType.RIDE,
                WatchActivityType.GRAVEL_RIDE,
                WatchActivityType.COMMUTING_RIDE,
                WatchActivityType.EBIKE_RIDE,
                -> ExerciseType.BIKING
                WatchActivityType.MTB_RIDE, WatchActivityType.EBIKE_MOUNTAIN_RIDE -> ExerciseType.MOUNTAIN_BIKING
                WatchActivityType.WALK -> ExerciseType.WALKING
                WatchActivityType.HIKE -> ExerciseType.HIKING
                WatchActivityType.SNOW_SHOEING -> ExerciseType.SNOWSHOEING
                WatchActivityType.SAILING -> ExerciseType.SAILING
                WatchActivityType.ROWING -> ExerciseType.ROWING
                WatchActivityType.KAYAKING, WatchActivityType.STAND_UP_PADDLING -> ExerciseType.PADDLING
                WatchActivityType.SURF, WatchActivityType.WINDSURF -> ExerciseType.SURFING
                WatchActivityType.OPEN_WATER_SWIMMING -> ExerciseType.SWIMMING_OPEN_WATER
                WatchActivityType.ALPINE_SKI -> ExerciseType.ALPINE_SKIING
                WatchActivityType.NORDIC_SKI -> ExerciseType.CROSS_COUNTRY_SKIING
                WatchActivityType.SNOWBOARD -> ExerciseType.SNOWBOARDING
                WatchActivityType.ICE_SKATE -> ExerciseType.ICE_SKATING
                WatchActivityType.INLINE_SKATING -> ExerciseType.INLINE_SKATING
                WatchActivityType.OTHER -> ExerciseType.WORKOUT
            }
    }
}
