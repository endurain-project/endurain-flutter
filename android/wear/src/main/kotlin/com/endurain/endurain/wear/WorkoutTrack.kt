package com.endurain.endurain.wear

import com.endurain.endurain.watchlink.WatchHeartRateReading
import com.endurain.endurain.watchlink.WatchRecordedPoint
import com.endurain.endurain.watchlink.WatchRecording

/**
 * What the workout being recorded has received so far: the GPS points and the
 * heart-rate readings (which exist without GPS), and those not yet handed to
 * the [RecordingWriter] for the durable store. Only used from the main thread.
 */
internal class WorkoutTrack {
    private val points = mutableListOf<WatchRecordedPoint>()
    private val unsavedPoints = mutableListOf<WatchRecordedPoint>()
    private val heartRate = mutableListOf<WatchHeartRateReading>()
    private val unsavedHeartRate = mutableListOf<WatchHeartRateReading>()
    private var lastHeartRate: Pair<Int, Long>? = null

    /** Starts over with the [savedPoints] and [savedHeartRate], or an empty track. */
    fun reset(
        savedPoints: List<WatchRecordedPoint> = emptyList(),
        savedHeartRate: List<WatchHeartRateReading> = emptyList(),
    ) {
        points.clear()
        points += savedPoints
        unsavedPoints.clear()
        heartRate.clear()
        heartRate += savedHeartRate
        unsavedHeartRate.clear()
        lastHeartRate = savedHeartRate.lastOrNull()?.let { it.bpm to it.timestampMillis }
    }

    fun points(): List<WatchRecordedPoint> = points.toList()

    fun heartRate(): List<WatchHeartRateReading> = heartRate.toList()

    /**
     * Notes a reading: it is attached to the points that follow, and logged
     * for [recording] unless it is not newer than the last one, has no signal,
     * or was taken before the start or during a pause (by when it was taken:
     * Health Services delivers batches late). True when enough are unsaved to
     * [drainUnsavedHeartRate].
     */
    fun noteHeartRate(
        bpm: Int,
        atMillis: Long,
        recording: WatchRecording,
    ): Boolean {
        if (bpm <= 0 || atMillis <= (lastHeartRate?.second ?: Long.MIN_VALUE)) return false
        lastHeartRate = bpm to atMillis
        if (!recording.isRunningAt(atMillis)) return false
        val reading = WatchHeartRateReading(atMillis, bpm)
        heartRate += reading
        unsavedHeartRate += reading
        return unsavedHeartRate.size >= POINT_FLUSH_THRESHOLD
    }

    /**
     * Adds the usable [fixes] taken while the clock of [recording] ran, each
     * in the segment it was taken in (by when it was taken, as
     * [noteHeartRate]). True when enough are unsaved to [drainUnsaved].
     */
    fun add(
        fixes: List<GatewayLocation>,
        recording: WatchRecording,
    ): Boolean {
        val newPoints =
            fixes.mapNotNull { fix ->
                val segmentIndex = recording.segmentIndexAt(fix.timestampMillis) ?: return@mapNotNull null
                LocationSampleMapper.point(
                    timestampMillis = fix.timestampMillis,
                    latitude = fix.latitude,
                    longitude = fix.longitude,
                    altitude = fix.altitude,
                    bearing = fix.bearing,
                    horizontalErrorMeters = fix.horizontalErrorMeters,
                    verticalErrorMeters = fix.verticalErrorMeters,
                    segmentIndex = segmentIndex,
                    lastHeartRate = lastHeartRate,
                )
            }
        points += newPoints
        unsavedPoints += newPoints
        return unsavedPoints.size >= POINT_FLUSH_THRESHOLD
    }

    /** Takes the points not yet handed to the writer, leaving none unsaved. */
    fun drainUnsaved(): List<WatchRecordedPoint> {
        val batch = unsavedPoints.toList()
        unsavedPoints.clear()
        return batch
    }

    /** Takes the readings not yet handed to the writer, leaving none unsaved. */
    fun drainUnsavedHeartRate(): List<WatchHeartRateReading> {
        val batch = unsavedHeartRate.toList()
        unsavedHeartRate.clear()
        return batch
    }

    internal companion object {
        const val POINT_FLUSH_THRESHOLD = 10
    }
}
