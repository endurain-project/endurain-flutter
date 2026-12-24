package com.endurain.endurain.activity

import org.json.JSONArray
import org.json.JSONObject

/** A fix the announcer counts distance from, with the recording time at it. */
data class AnnouncementFix(
    val latitude: Double,
    val longitude: Double,
    val timeMillis: Long,
    val elapsedSeconds: Int,
) {
    fun toJson(): JSONObject = JSONObject().apply {
        put("latitude", latitude)
        put("longitude", longitude)
        put("timeMillis", timeMillis)
        put("elapsedSeconds", elapsedSeconds)
    }

    companion object {
        fun fromJson(json: JSONObject): AnnouncementFix = AnnouncementFix(
            latitude = json.getDouble("latitude"),
            longitude = json.getDouble("longitude"),
            timeMillis = json.getLong("timeMillis"),
            elapsedSeconds = json.getInt("elapsedSeconds"),
        )
    }
}

/**
 * The progress of [AnnouncementDistanceFilter] through one recording, saved
 * with the announcement state so a restarted recorder filters on where it was.
 */
data class AnnouncementFilterState(
    val inSegment: Boolean = false,
    /** The unsettled head of the current segment. */
    val head: List<AnnouncementFix> = emptyList(),
    val headSettled: Boolean = false,
    val lastKept: AnnouncementFix? = null,
    val drops: Int = 0,
) {
    fun toJson(): JSONObject = JSONObject().apply {
        put("inSegment", inSegment)
        put("head", JSONArray().apply { head.forEach { put(it.toJson()) } })
        put("headSettled", headSettled)
        lastKept?.let { put("lastKept", it.toJson()) }
        put("drops", drops)
    }

    companion object {
        fun fromJson(json: JSONObject?): AnnouncementFilterState {
            if (json == null) {
                return AnnouncementFilterState()
            }
            val head = json.optJSONArray("head")
            return AnnouncementFilterState(
                inSegment = json.optBoolean("inSegment", false),
                head = if (head == null) {
                    emptyList()
                } else {
                    (0 until head.length()).map { AnnouncementFix.fromJson(head.getJSONObject(it)) }
                },
                headSettled = json.optBoolean("headSettled", false),
                lastKept = json.optJSONObject("lastKept")?.let(AnnouncementFix::fromJson),
                drops = json.optInt("drops", 0),
            )
        }
    }
}

/** What the filter passes on: a new output segment, or a fix it keeps. */
sealed interface AnnouncementFilterEvent {
    data object StartSegment : AnnouncementFilterEvent
    data class Keep(val fix: AnnouncementFix) : AnnouncementFilterEvent
}

/**
 * Drops fixes that imply a speed the activity cannot reach, the way the Dart
 * `ActivityTrackOutlierFilter` cleans the track the screen measures, so the
 * announcer, and [RecordingTrackMeter], count the same distance. Pinned with
 * it by test/fixtures/track_outlier_filter_vectors.json.
 *
 * A bad first fix of a segment is judged against the two fixes after it, so
 * the head of a segment is held back until those arrive. The track never
 * ends here: fixes still held when the recording stops are never announced.
 */
object AnnouncementDistanceFilter {
    /** Step times shorter than this are counted as this long. */
    private const val MIN_INTERVAL_SECONDS = 1.0

    /** After this many drops in a row the next fix is kept, in a new segment if it still jumps. */
    private const val MAX_CONSECUTIVE_DROPS = 3

    data class Result(val state: AnnouncementFilterState, val events: List<AnnouncementFilterEvent>)

    /** Ends the current segment and opens the next one. */
    fun startSegment(state: AnnouncementFilterState, maxSpeed: Double): Result {
        val events = mutableListOf<AnnouncementFilterEvent>()
        settleHead(state, maxSpeed, events)
        events += AnnouncementFilterEvent.StartSegment
        return Result(AnnouncementFilterState(inSegment = true), events)
    }

    /** Adds the next fix of the current segment, opening one when none is. */
    fun addFix(state: AnnouncementFilterState, fix: AnnouncementFix, maxSpeed: Double): Result {
        val events = mutableListOf<AnnouncementFilterEvent>()
        var current = state
        if (!current.inSegment) {
            val opened = startSegment(current, maxSpeed)
            events += opened.events
            current = opened.state
        }
        if (current.headSettled) {
            return Result(accept(current, fix, maxSpeed, events), events)
        }
        return Result(resolveHead(current.copy(head = current.head + fix), maxSpeed, events), events)
    }

    private fun resolveHead(
        state: AnnouncementFilterState,
        maxSpeed: Double,
        events: MutableList<AnnouncementFilterEvent>,
    ): AnnouncementFilterState {
        var head = state.head
        while (true) {
            if (head.size >= 2 && !exceeds(head[0], head[1], maxSpeed)) {
                break
            }
            if (head.size < 3) {
                return state.copy(head = head)
            }
            if (exceeds(head[1], head[2], maxSpeed)) {
                break
            }
            head = head.drop(1)
        }
        return settleHead(state.copy(head = head), maxSpeed, events)
    }

    private fun settleHead(
        state: AnnouncementFilterState,
        maxSpeed: Double,
        events: MutableList<AnnouncementFilterEvent>,
    ): AnnouncementFilterState {
        if (state.headSettled || state.head.isEmpty()) {
            return state
        }
        val first = state.head.first()
        events += AnnouncementFilterEvent.Keep(first)
        var settled = state.copy(head = emptyList(), headSettled = true, lastKept = first)
        for (fix in state.head.drop(1)) {
            settled = accept(settled, fix, maxSpeed, events)
        }
        return settled
    }

    private fun accept(
        state: AnnouncementFilterState,
        candidate: AnnouncementFix,
        maxSpeed: Double,
        events: MutableList<AnnouncementFilterEvent>,
    ): AnnouncementFilterState {
        val exceeds = exceeds(state.lastKept!!, candidate, maxSpeed)
        if (state.drops < MAX_CONSECUTIVE_DROPS && exceeds) {
            return state.copy(drops = state.drops + 1)
        }
        if (exceeds) {
            events += AnnouncementFilterEvent.StartSegment
        }
        events += AnnouncementFilterEvent.Keep(candidate)
        return state.copy(lastKept = candidate, drops = 0)
    }

    private fun exceeds(from: AnnouncementFix, to: AnnouncementFix, maxSpeed: Double): Boolean {
        val seconds = (to.timeMillis - from.timeMillis) / 1000.0
        if (seconds <= 0) {
            return false
        }
        val meters = GeodesicDistance.meters(from.latitude, from.longitude, to.latitude, to.longitude)
        return meters / maxOf(seconds, MIN_INTERVAL_SECONDS) > maxSpeed
    }
}
