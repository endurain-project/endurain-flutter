package com.endurain.endurain.wear

import android.content.Context
import androidx.core.content.edit

/**
 * Where the watch keeps the phone's auto-pause choice, the one setting of the
 * phone's settings item it records with. Health Services pauses on its own,
 * with no delay to set, so the item's delay is not kept.
 */
interface WatchSettingsStore {
    /** Whether the phone has auto-pause on, or null while it never published its settings. */
    fun autoPauseEnabled(): Boolean?

    fun saveAutoPauseEnabled(enabled: Boolean)
}

/** The phone's settings, kept in shared preferences so a workout started out of range uses them. */
class WatchSettingsPreferences(context: Context) : WatchSettingsStore {
    private val preferences =
        context.applicationContext.getSharedPreferences(PREFERENCES_NAME, Context.MODE_PRIVATE)

    override fun autoPauseEnabled(): Boolean? {
        if (!preferences.contains(KEY_AUTO_PAUSE_ENABLED)) return null
        return preferences.getBoolean(KEY_AUTO_PAUSE_ENABLED, false)
    }

    override fun saveAutoPauseEnabled(enabled: Boolean) {
        preferences.edit { putBoolean(KEY_AUTO_PAUSE_ENABLED, enabled) }
    }

    private companion object {
        const val PREFERENCES_NAME = "endurain_wear_phone_settings"
        const val KEY_AUTO_PAUSE_ENABLED = "auto_pause_enabled"
    }
}
