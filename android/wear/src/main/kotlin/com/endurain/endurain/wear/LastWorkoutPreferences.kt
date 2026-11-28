package com.endurain.endurain.wear

import android.content.Context
import androidx.core.content.edit
import com.endurain.endurain.watchlink.WatchActivityType

/** The last workout queued for the phone, kept in shared preferences for the tile and complication. */
class LastWorkoutPreferences(context: Context) : LastWorkoutSink {
    private val appContext = context.applicationContext
    private val preferences = appContext.getSharedPreferences(PREFERENCES_NAME, Context.MODE_PRIVATE)

    /** Saves [summary] and asks the tile and complication to show it. */
    override fun save(summary: WorkoutSummary) {
        preferences.edit {
            putString(KEY_ACTIVITY_TYPE, summary.activityType.apiValue)
            putLong(KEY_ENDED_AT, summary.endedAtMillis)
            putLong(KEY_ELAPSED, summary.elapsedMillis)
            val distance = summary.distanceMeters
            if (distance != null) putLong(KEY_DISTANCE_BITS, distance.toRawBits()) else remove(KEY_DISTANCE_BITS)
            putBoolean(KEY_HAS_ROUTE, summary.hasRoute)
        }
        WorkoutGlance.requestUpdate(appContext)
    }

    /** The saved summary, or null before the first workout. */
    fun load(): WorkoutSummary? {
        val type = WatchActivityType.fromApiValue(preferences.getString(KEY_ACTIVITY_TYPE, null)) ?: return null
        return WorkoutSummary(
            activityType = type,
            endedAtMillis = preferences.getLong(KEY_ENDED_AT, 0),
            elapsedMillis = preferences.getLong(KEY_ELAPSED, 0),
            distanceMeters =
                if (preferences.contains(KEY_DISTANCE_BITS)) {
                    Double.fromBits(preferences.getLong(KEY_DISTANCE_BITS, 0))
                } else {
                    null
                },
            hasRoute = preferences.getBoolean(KEY_HAS_ROUTE, false),
        )
    }

    private companion object {
        const val PREFERENCES_NAME = "endurain_wear_last_workout"
        const val KEY_ACTIVITY_TYPE = "activity_type"
        const val KEY_ENDED_AT = "ended_at_millis"
        const val KEY_ELAPSED = "elapsed_millis"
        const val KEY_DISTANCE_BITS = "distance_meters_bits"
        const val KEY_HAS_ROUTE = "has_route"
    }
}
