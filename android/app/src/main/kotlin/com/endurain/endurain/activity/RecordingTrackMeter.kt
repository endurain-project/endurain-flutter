package com.endurain.endurain.activity

/**
 * Counts the distance and live speed of a recording from its stored points,
 * as the Dart `RecordedTrack` does for the recording screen: the points pass
 * [AnnouncementDistanceFilter] with [maxSpeedMetersPerSecond], and the speed
 * is the distance covered over the last ten seconds.
 *
 * Pinned by test/fixtures/recording_notification_vectors.json. Each point
 * costs a constant amount of work and memory. Not thread-safe; used only on
 * the recorder thread.
 */
internal class RecordingTrackMeter(private val maxSpeedMetersPerSecond: Double) {
    /** Distance and moving time at a counted point. */
    private data class Step(val meters: Double, val seconds: Double)

    private data class Progress(
        val meters: Double = 0.0,
        val seconds: Double = 0.0,
        val speedSum: Double = 0.0,
        val pointCount: Int = 0,
        val currentSpeed: Double? = null,
        /** The current segment's steps within the speed's window and the one before it, oldest first. */
        val recent: List<Step> = emptyList(),
        /** The last counted point of the current segment. */
        val previous: AnnouncementFix? = null,
    )

    private var filter = AnnouncementFilterState()
    private var progress = Progress()
    private var segmentIndex: Int? = null

    /** [progress] with the points the filter still holds back counted, as if the track ended here. */
    private var settled = progress

    val distanceMeters: Double
        get() = settled.meters

    /** The current speed, or the average before there is one; null without a point. */
    val speedMetersPerSecond: Double?
        get() = settled.currentSpeed
            ?: if (settled.pointCount > 0) settled.speedSum / settled.pointCount else null

    /** Counts the next stored [point]. */
    fun add(point: RecordedActivityPointData) {
        val timeMillis = IsoTime.toEpochMillisExact(point.timestamp) ?: return
        if (point.segmentIndex != segmentIndex) {
            segmentIndex = point.segmentIndex
            val started = AnnouncementDistanceFilter.startSegment(filter, maxSpeedMetersPerSecond)
            filter = started.state
            progress = progress.after(started.events)
        }
        // The filter carries the recording time for the announcer only.
        val fix = AnnouncementFix(point.latitude, point.longitude, timeMillis, elapsedSeconds = 0)
        val added = AnnouncementDistanceFilter.addFix(filter, fix, maxSpeedMetersPerSecond)
        filter = added.state
        progress = progress.after(added.events)
        settled = progress.after(AnnouncementDistanceFilter.startSegment(filter, maxSpeedMetersPerSecond).events)
    }

    private fun Progress.after(events: List<AnnouncementFilterEvent>): Progress =
        events.fold(this) { progress, event ->
            when (event) {
                AnnouncementFilterEvent.StartSegment -> progress.copy(previous = null)
                is AnnouncementFilterEvent.Keep -> progress.counting(event.fix)
            }
        }

    private fun Progress.counting(fix: AnnouncementFix): Progress {
        val from = previous ?: return copy(
            pointCount = pointCount + 1,
            currentSpeed = null,
            recent = listOf(Step(meters, seconds)),
            previous = fix,
        )
        val stepMeters = GeodesicDistance.meters(from.latitude, from.longitude, fix.latitude, fix.longitude)
        val stepSeconds = (fix.timeMillis - from.timeMillis) / 1000.0
        val moved = copy(meters = meters + stepMeters, pointCount = pointCount + 1, previous = fix)
        if (stepSeconds <= 0) {
            return moved
        }
        val end = Step(moved.meters, seconds + stepSeconds)
        val steps = recent + end
        val windowStart = end.seconds - SPEED_WINDOW_SECONDS
        // The last step at or before the window opens, and everything after it.
        val inWindow = steps.drop(maxOf(0, steps.indexOfLast { it.seconds <= windowStart }))
        return moved.copy(
            seconds = end.seconds,
            speedSum = speedSum + stepMeters / maxOf(stepSeconds, MIN_INTERVAL_SECONDS),
            currentSpeed = speedOver(inWindow, windowStart),
            recent = inWindow,
        )
    }

    /** The distance per second over [steps], counting only the part of the first step inside the window. */
    private fun speedOver(steps: List<Step>, windowStart: Double): Double {
        val end = steps.last()
        var start = steps.first()
        if (start.seconds < windowStart) {
            val next = steps[1]
            val share = (windowStart - start.seconds) / (next.seconds - start.seconds)
            start = Step(start.meters + (next.meters - start.meters) * share, windowStart)
        }
        return (end.meters - start.meters) / maxOf(end.seconds - start.seconds, MIN_INTERVAL_SECONDS)
    }

    private companion object {
        const val SPEED_WINDOW_SECONDS = 10.0

        /** Step times shorter than this are counted as this long, as the filter does. */
        const val MIN_INTERVAL_SECONDS = 1.0
    }
}
