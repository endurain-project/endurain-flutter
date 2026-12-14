package com.endurain.endurain.wear

import android.content.Context
import androidx.core.content.edit

/**
 * Where the watch keeps the phone's settings it follows: the auto-pause
 * choice and the units. Health Services pauses on its own, with no delay to
 * set, so the item's delay is not kept.
 */
interface WatchSettingsStore {
    /** Whether the phone has auto-pause on, or null while it never published its settings. */
    fun autoPauseEnabled(): Boolean?

    /** Whether the phone app shows miles, or null while it never published its units. */
    fun imperialUnits(): Boolean?

    /** Keeps the settings [settings] carries; one it lacks keeps its last value. */
    fun save(settings: PhoneSettings)
}

/** The phone's settings, kept in shared preferences so a workout started out of range uses them. */
class WatchSettingsPreferences(context: Context) : WatchSettingsStore {
    private val preferences =
        context.applicationContext.getSharedPreferences(PREFERENCES_NAME, Context.MODE_PRIVATE)

    override fun autoPauseEnabled(): Boolean? = boolean(KEY_AUTO_PAUSE_ENABLED)

    override fun imperialUnits(): Boolean? = boolean(KEY_IMPERIAL_UNITS)

    override fun save(settings: PhoneSettings) {
        preferences.edit {
            settings.autoPauseEnabled?.let { putBoolean(KEY_AUTO_PAUSE_ENABLED, it) }
            settings.imperialUnits?.let { putBoolean(KEY_IMPERIAL_UNITS, it) }
        }
    }

    private fun boolean(key: String): Boolean? = if (preferences.contains(key)) preferences.getBoolean(key, false) else null

    private companion object {
        const val PREFERENCES_NAME = "endurain_wear_phone_settings"
        const val KEY_AUTO_PAUSE_ENABLED = "auto_pause_enabled"
        const val KEY_IMPERIAL_UNITS = "imperial_units"
    }
}
