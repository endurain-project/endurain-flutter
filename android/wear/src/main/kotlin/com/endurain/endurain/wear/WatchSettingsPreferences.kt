package com.endurain.endurain.wear

import android.content.Context
import androidx.core.content.edit

/**
 * Where the watch keeps the phone's settings it follows: the auto-pause
 * choice, the units and the splits. Health Services pauses on its own, with
 * no delay to set, so the item's delay is not kept.
 */
interface WatchSettingsStore {
    /** Whether the phone has auto-pause on, or null while it never published its settings. */
    fun autoPauseEnabled(): Boolean?

    /** Whether the phone app shows miles, or null while it never published its units. */
    fun imperialUnits(): Boolean?

    /** The phone's splits as it last published them ([PhoneSettings.splitIntervals]), or null while it never did. */
    fun splitIntervals(): String?

    /**
     * Keeps the settings [settings] carries; an auto-pause choice or units it
     * lacks keep their last value, while splits it lacks are dropped, so the
     * watch uses the default splits, as the Apple Watch app does.
     */
    fun save(settings: PhoneSettings)
}

/** The phone's settings, kept in shared preferences so a workout started out of range uses them. */
class WatchSettingsPreferences(context: Context) : WatchSettingsStore {
    private val preferences =
        context.applicationContext.getSharedPreferences(PREFERENCES_NAME, Context.MODE_PRIVATE)

    override fun autoPauseEnabled(): Boolean? = boolean(KEY_AUTO_PAUSE_ENABLED)

    override fun imperialUnits(): Boolean? = boolean(KEY_IMPERIAL_UNITS)

    override fun splitIntervals(): String? = preferences.getString(KEY_SPLIT_INTERVALS, null)

    override fun save(settings: PhoneSettings) {
        preferences.edit {
            settings.autoPauseEnabled?.let { putBoolean(KEY_AUTO_PAUSE_ENABLED, it) }
            settings.imperialUnits?.let { putBoolean(KEY_IMPERIAL_UNITS, it) }
            putString(KEY_SPLIT_INTERVALS, settings.splitIntervals)
        }
    }

    private fun boolean(key: String): Boolean? = if (preferences.contains(key)) preferences.getBoolean(key, false) else null

    private companion object {
        const val PREFERENCES_NAME = "endurain_wear_phone_settings"
        const val KEY_AUTO_PAUSE_ENABLED = "auto_pause_enabled"
        const val KEY_IMPERIAL_UNITS = "imperial_units"
        const val KEY_SPLIT_INTERVALS = "split_intervals"
    }
}
