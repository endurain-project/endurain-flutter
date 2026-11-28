package com.endurain.endurain.wear

import android.content.res.Resources

// Workout values as localized text, for the screens and for the ongoing
// activity outside the app.

/** [WorkoutFormat.distance] with its localized unit, such as "1.50 km". */
internal fun Resources.distanceText(meters: Double?): String {
    val distance = WorkoutFormat.distance(meters)
    return getString(if (distance.imperial) R.string.distance_mi else R.string.distance_km, distance.value)
}

internal fun Resources.heartRateText(bpm: Int): String = getString(R.string.heart_rate_display, bpm)
