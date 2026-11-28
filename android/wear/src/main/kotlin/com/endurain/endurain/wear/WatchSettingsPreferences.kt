package com.endurain.endurain.wear

import android.content.Context
import androidx.core.content.edit
import com.endurain.endurain.watchlink.WatchSettings

/** Where the watch keeps the [WatchSettings] the phone last published. */
interface WatchSettingsStore {
    /** The phone's settings, or null while it never published any. */
    fun load(): WatchSettings?

    fun save(settings: WatchSettings)
}

/** The phone's settings, kept in shared preferences so a workout started out of range uses them. */
class WatchSettingsPreferences(context: Context) : WatchSettingsStore {
    private val preferences =
        context.applicationContext.getSharedPreferences(PREFERENCES_NAME, Context.MODE_PRIVATE)

    override fun load(): WatchSettings? {
        if (!preferences.contains(KEY_AUTO_PAUSE_ENABLED)) return null
        return WatchSettings(
            autoPauseEnabled = preferences.getBoolean(KEY_AUTO_PAUSE_ENABLED, false),
            autoPauseDelaySeconds = preferences.getInt(KEY_AUTO_PAUSE_DELAY_SECONDS, 0),
        )
    }

    override fun save(settings: WatchSettings) {
        preferences.edit {
            putBoolean(KEY_AUTO_PAUSE_ENABLED, settings.autoPauseEnabled)
            putInt(KEY_AUTO_PAUSE_DELAY_SECONDS, settings.autoPauseDelaySeconds)
        }
    }

    private companion object {
        const val PREFERENCES_NAME = "endurain_wear_phone_settings"
        const val KEY_AUTO_PAUSE_ENABLED = "auto_pause_enabled"
        const val KEY_AUTO_PAUSE_DELAY_SECONDS = "auto_pause_delay_seconds"
    }
}
