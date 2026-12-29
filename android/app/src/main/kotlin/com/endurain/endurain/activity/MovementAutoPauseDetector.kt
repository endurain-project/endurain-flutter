package com.endurain.endurain.activity

/**
 * The per-recording settings of [MovementAutoPauseDetector]; its movement
 * thresholds are the fixed constants in its companion.
 *
 * Mirrors the Dart `MovementAutoPauseConfig`
 * (test/helpers/movement_auto_pause_detector.dart); keep the
 * two implementations in sync. Dart owns the canonical algorithm doc.
 */
data class MovementAutoPauseConfig(
    val enabled: Boolean = false,
    val pauseDelayMillis: Long = 5_000L,
)

/** The result of feeding a sample into [MovementAutoPauseDetector]. */
enum class MovementAutoPauseTransition {
    /** No pause/resume boundary was crossed. */
    NONE,

    /** Stillness has persisted long enough; the caller should auto-pause. */
    AUTO_PAUSE,

    /** Enough consecutive movement was observed while auto-paused; the caller
     * should auto-resume (starting a new track segment). */
    AUTO_RESUME,
}

/**
 * A single location sample as seen by the detector.
 *
 * Deliberately independent of `android.location.Location` so this class (and
 * [MovementAutoPauseDetector]) stay plain JVM units, testable without
 * Robolectric or any Android framework stub.
 */
data class MovementSample(
    val timestampMillis: Long,
    val latitude: Double,
    val longitude: Double,
    val speedMetersPerSecond: Double? = null,
    val horizontalAccuracyMeters: Double? = null,
)

/**
 * Detects when an active recording should auto-pause due to inactivity, and
 * when it should auto-resume once movement is observed again.
 *
 * Mirrors `MovementAutoPauseDetector` in
 * test/helpers/movement_auto_pause_detector.dart (the Dart
 * reference implementation) and the iOS MovementAutoPauseDetector.swift; keep
 * them in sync via the shared movement_auto_pause_vectors.json.
 *
 * Each fix is one of three things:
 *  - moving: its reported speed reaches the threshold or, without a reported
 *    speed, it is further from an earlier accurate fix (the anchor) than both
 *    fixes' accuracy explains;
 *  - still: its reported speed is below the threshold or, without a reported
 *    speed, somebody walking would have left the anchor's accuracy radius by
 *    now and this fix has not;
 *  - unknown: its accuracy is poor, or it has no speed and it is too early
 *    for its distance from the anchor to tell.
 *
 * Only time known to be still counts towards the pause delay, so poor GPS
 * alone never pauses a recording: unknown time moves the start of the
 * stillness forward. It is given back when a later fix shows that the user
 * stayed near the anchor all along. A gap between accurate fixes is not
 * stillness either when the user moved away during it.
 */
class MovementAutoPauseDetector(private val config: MovementAutoPauseConfig) {

    private enum class Evidence { MOVING, STILL, UNKNOWN }

    /** The accurate fix later ones are compared with. */
    private var anchor: MovementSample? = null

    /**
     * When the current stillness started: the last movement, moved forward by
     * the time nothing is known about. Callers back-date an auto-pause to it
     * so the stillness delay is not counted as recorded time.
     */
    var stillSinceMillis: Long? = null
        private set

    /** The time stillness was last timed to. */
    private var timedToMillis: Long? = null

    /** How far unknown fixes moved [stillSinceMillis] since [anchor]. */
    private var unknownMillisSinceAnchor = 0L
    private var consecutiveMovingSamples = 0

    /**
     * Resets all tracked history. Call this whenever the recording (re)starts
     * or transitions between manual and auto pause/resume, so stale movement
     * history from before the reset can never trigger a spurious transition
     * afterward.
     */
    fun reset(movementAtMillis: Long? = null) {
        anchor = null
        stillSinceMillis = movementAtMillis
        timedToMillis = movementAtMillis
        unknownMillisSinceAnchor = 0L
        consecutiveMovingSamples = 0
    }

    /**
     * Feeds [sample] while the recording is actively collecting (not paused).
     * Returns [MovementAutoPauseTransition.AUTO_PAUSE] on a still fix once
     * stillness has persisted for at least
     * [MovementAutoPauseConfig.pauseDelayMillis]. No-ops (always returns
     * `NONE`) when auto-pause is disabled.
     */
    fun onActivePoint(sample: MovementSample): MovementAutoPauseTransition {
        if (!config.enabled) {
            return MovementAutoPauseTransition.NONE
        }
        val nowMillis = sample.timestampMillis
        val evidence = evidence(sample)
        val unknownMillis = maxOf(0L, nowMillis - (timedToMillis ?: nowMillis))
        timedToMillis = nowMillis
        when (evidence) {
            Evidence.MOVING -> stillSinceMillis = nowMillis
            Evidence.UNKNOWN -> {
                stillSinceMillis = (stillSinceMillis ?: nowMillis) + unknownMillis
                unknownMillisSinceAnchor += unknownMillis
            }
            Evidence.STILL -> {
                val since = stillSinceMillis ?: nowMillis.also { stillSinceMillis = it }
                if (nowMillis - since >= config.pauseDelayMillis) {
                    return MovementAutoPauseTransition.AUTO_PAUSE
                }
            }
        }
        return MovementAutoPauseTransition.NONE
    }

    /**
     * Feeds [sample] while the recording is auto-paused (monitoring continues
     * so movement can be detected without user interaction). Returns
     * [MovementAutoPauseTransition.AUTO_RESUME] once
     * [CONSECUTIVE_MOVING_SAMPLES_TO_RESUME] fixes showed movement with no
     * still one between them.
     */
    fun onAutoPausedPoint(sample: MovementSample): MovementAutoPauseTransition {
        when (evidence(sample)) {
            Evidence.MOVING -> consecutiveMovingSamples += 1
            Evidence.UNKNOWN -> Unit
            Evidence.STILL -> consecutiveMovingSamples = 0
        }
        if (consecutiveMovingSamples < CONSECUTIVE_MOVING_SAMPLES_TO_RESUME) {
            return MovementAutoPauseTransition.NONE
        }
        consecutiveMovingSamples = 0
        stillSinceMillis = sample.timestampMillis
        timedToMillis = sample.timestampMillis
        return MovementAutoPauseTransition.AUTO_RESUME
    }

    /**
     * What [sample] says about movement; a fix that settles it becomes the
     * anchor for the next ones.
     */
    private fun evidence(sample: MovementSample): Evidence {
        val accuracy = sample.horizontalAccuracyMeters ?: 0.0
        if (accuracy > MAX_ACCURACY_METERS) {
            return Evidence.UNKNOWN
        }
        val speed = sample.speedMetersPerSecond
        val from = anchor
        if (from == null) {
            moveAnchor(sample)
            return when {
                speed == null -> Evidence.UNKNOWN
                speed >= MOVING_SPEED_THRESHOLD_METERS_PER_SECOND -> Evidence.MOVING
                else -> Evidence.STILL
            }
        }
        val sinceAnchorMillis = sample.timestampMillis - from.timestampMillis
        val meters = GeoDistance.haversineMeters(
            from.latitude,
            from.longitude,
            sample.latitude,
            sample.longitude,
        )
        // Displacement inside the combined uncertainty radius is jitter, not
        // movement.
        val uncertainty = (from.horizontalAccuracyMeters ?: 0.0) + accuracy
        val walkedMeters = MOVING_SPEED_THRESHOLD_METERS_PER_SECOND * sinceAnchorMillis / 1000.0
        val movedAway = sinceAnchorMillis > 0 && meters > uncertainty && meters >= walkedMeters
        val stayed = !movedAway && walkedMeters > uncertainty

        val moving = when {
            speed != null -> speed >= MOVING_SPEED_THRESHOLD_METERS_PER_SECOND ||
                (movedAway && sinceAnchorMillis >= config.pauseDelayMillis)
            movedAway || stayed -> movedAway
            else -> return Evidence.UNKNOWN
        }
        if (stayed && !moving) {
            stillSinceMillis = stillSinceMillis?.minus(unknownMillisSinceAnchor)
        }
        moveAnchor(sample)
        return if (moving) Evidence.MOVING else Evidence.STILL
    }

    private fun moveAnchor(sample: MovementSample) {
        anchor = sample
        unknownMillisSinceAnchor = 0L
    }

    companion object {
        /** Speed at or above which a sample counts as moving (about 2.2 km/h). */
        const val MOVING_SPEED_THRESHOLD_METERS_PER_SECOND = 0.6

        /**
         * Horizontal accuracy (meters) worse than this says nothing about
         * movement, so coarse fixes cannot drive a pause or resume.
         */
        const val MAX_ACCURACY_METERS = 30.0

        /** Moving samples, with no still one between them, needed to auto-resume. */
        const val CONSECUTIVE_MOVING_SAMPLES_TO_RESUME = 3
    }
}
