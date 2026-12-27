package com.endurain.endurain.wear

import android.content.Context
import androidx.core.content.edit
import com.endurain.endurain.watchlink.WatchAccount
import com.endurain.endurain.watchlink.WatchActivityType
import com.endurain.endurain.watchlink.WatchFavoriteActivityTypes
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

/**
 * Where the watch keeps the phone's settings it follows: the auto-pause
 * choice, the units, the splits, the favorite activity types and the
 * account signed in. Health Services pauses on its own, with no delay to
 * set, so the item's delay is not kept.
 */
interface WatchSettingsStore {
    /** Whether the phone has auto-pause on, or null while it never published its settings. */
    fun autoPauseEnabled(): Boolean?

    /** Whether the phone app shows miles, or null while it never published its units. */
    fun imperialUnits(): Boolean?

    /** The phone's splits as it last published them ([PhoneSettings.splitIntervals]), or null while it never did. */
    fun splitIntervals(): String?

    /**
     * The four activity types the start screen lists first, from the phone's
     * favorites as it last published them ([PhoneSettings.favoriteActivityTypes]);
     * [WatchFavoriteActivityTypes.DEFAULTS] while it never did. Updated by
     * [save], so the start screen follows a change the phone makes.
     */
    val favoriteActivityTypes: StateFlow<List<WatchActivityType>>

    /** The account signed in on the phone as it last published it ([PhoneSettings.account]), or null while none is. */
    fun account(): WatchAccount?

    /**
     * Keeps the settings [settings] carries; an auto-pause choice or units it
     * lacks keep their last value, while splits and favorites it lacks are
     * dropped, so the watch uses the defaults, as the Apple Watch app does. An account
     * it lacks is dropped too: the phone signed out.
     */
    fun save(settings: PhoneSettings)
}

/** The phone's settings, kept in shared preferences so a workout started out of range uses them. */
class WatchSettingsPreferences(context: Context) : WatchSettingsStore {
    private val appContext = context.applicationContext
    private val preferences = appContext.getSharedPreferences(PREFERENCES_NAME, Context.MODE_PRIVATE)

    override fun autoPauseEnabled(): Boolean? = boolean(KEY_AUTO_PAUSE_ENABLED)

    override fun imperialUnits(): Boolean? = boolean(KEY_IMPERIAL_UNITS)

    override fun splitIntervals(): String? = preferences.getString(KEY_SPLIT_INTERVALS, null)

    private val favorites =
        MutableStateFlow(WatchFavoriteActivityTypes.resolve(preferences.getString(KEY_FAVORITE_ACTIVITY_TYPES, null)))

    override val favoriteActivityTypes: StateFlow<List<WatchActivityType>> = favorites.asStateFlow()

    override fun account(): WatchAccount? {
        // Both keys from one snapshot: two reads could fall either side of a
        // save and pair one account's origin with another's profile id.
        val values = preferences.all
        return WatchAccount.of(values[KEY_CONNECTION_ORIGIN], values[KEY_CONNECTION_PROFILE_ID])
    }

    /** Saves [settings] and, when they change the units, asks the tile and complication to show them. */
    override fun save(settings: PhoneSettings) {
        val previousUnits = imperialUnits()
        preferences.edit {
            settings.autoPauseEnabled?.let { putBoolean(KEY_AUTO_PAUSE_ENABLED, it) }
            settings.imperialUnits?.let { putBoolean(KEY_IMPERIAL_UNITS, it) }
            putString(KEY_SPLIT_INTERVALS, settings.splitIntervals)
            putString(KEY_FAVORITE_ACTIVITY_TYPES, settings.favoriteActivityTypes)
            putString(KEY_CONNECTION_ORIGIN, settings.account?.connectionOrigin)
            putString(KEY_CONNECTION_PROFILE_ID, settings.account?.connectionProfileId)
        }
        favorites.value = WatchFavoriteActivityTypes.resolve(settings.favoriteActivityTypes)
        if (imperialUnits() != previousUnits) WorkoutGlance.requestUpdate(appContext)
    }

    private fun boolean(key: String): Boolean? = if (preferences.contains(key)) preferences.getBoolean(key, false) else null

    private companion object {
        const val PREFERENCES_NAME = "endurain_wear_phone_settings"
        const val KEY_AUTO_PAUSE_ENABLED = "auto_pause_enabled"
        const val KEY_IMPERIAL_UNITS = "imperial_units"
        const val KEY_SPLIT_INTERVALS = "split_intervals"
        const val KEY_FAVORITE_ACTIVITY_TYPES = "favorite_activity_types"
        const val KEY_CONNECTION_ORIGIN = "connection_origin"
        const val KEY_CONNECTION_PROFILE_ID = "connection_profile_id"
    }
}
