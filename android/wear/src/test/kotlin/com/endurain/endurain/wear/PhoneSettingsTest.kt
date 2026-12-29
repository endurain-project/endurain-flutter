package com.endurain.endurain.wear

import android.app.Application
import android.icu.util.ULocale
import com.endurain.endurain.watchlink.WatchAccount
import com.endurain.endurain.watchlink.WatchActivityType
import com.endurain.endurain.watchlink.WatchFavoriteActivityTypes
import com.endurain.endurain.watchlink.WatchProtocol
import com.google.android.gms.wearable.DataMap
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

private const val ORIGIN = "https://endurain.example.test"
private const val REQUEST_COMPLICATION_UPDATE =
    "android.support.wearable.complications.ACTION_REQUEST_UPDATE_ALL"
private const val PROFILE_ID = "https://endurain.example.test#0b7f1c2e-4d5a-4e6b-8c9d-1f2a3b4c5d6e"

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35], application = Application::class)
class PhoneSettingsTest {
    private fun item(
        version: Int? = WatchProtocol.SETTINGS_VERSION,
        measurementSystem: String? = null,
        splitIntervals: String? = null,
        favoriteActivityTypes: String? = null,
        connectionOrigin: String? = null,
        connectionProfileId: String? = null,
    ) = DataMap().apply {
        version?.let { putInt(WatchProtocol.KEY_VERSION, it) }
        putBoolean(WatchProtocol.KEY_AUTO_PAUSE_ENABLED, true)
        putInt(WatchProtocol.KEY_AUTO_PAUSE_DELAY_SECONDS, 5)
        measurementSystem?.let { putString(WatchProtocol.KEY_MEASUREMENT_SYSTEM, it) }
        splitIntervals?.let { putString(WatchProtocol.KEY_SPLIT_INTERVALS, it) }
        favoriteActivityTypes?.let { putString(WatchProtocol.KEY_FAVORITE_ACTIVITY_TYPES, it) }
        connectionOrigin?.let { putString(WatchProtocol.KEY_CONNECTION_ORIGIN, it) }
        connectionProfileId?.let { putString(WatchProtocol.KEY_CONNECTION_PROFILE_ID, it) }
    }

    private val account = WatchAccount(ORIGIN, PROFILE_ID)

    @Test
    fun theSettingsItemCarriesTheAutoPauseChoiceAndTheUnits() {
        assertEquals(PhoneSettings(autoPauseEnabled = true, imperialUnits = true), item(measurementSystem = "imperial").phoneSettings())
        assertEquals(PhoneSettings(autoPauseEnabled = true, imperialUnits = false), item(measurementSystem = "metric").phoneSettings())
    }

    // Phone apps released before the units were shared send none, and a
    // later one may send a system this build does not know.
    @Test
    fun anItemWithoutKnownUnitsLeavesThemOut() {
        assertNull(item().phoneSettings()?.imperialUnits)
        assertNull(item(measurementSystem = "nautical").phoneSettings()?.imperialUnits)
    }

    @Test
    fun theSettingsItemCarriesTheSplitsAsSent() {
        val splits = """{"run":{"unit":"time","distanceMeters":1000.0,"timeSeconds":600}}"""

        assertEquals(splits, item(splitIntervals = splits).phoneSettings()?.splitIntervals)
        // Phone apps released before the splits were shared send none.
        assertNull(item().phoneSettings()?.splitIntervals)
    }

    @Test
    fun savingFollowsTheSplitsOfTheLatestItem() {
        val store = WatchSettingsPreferences(RuntimeEnvironment.getApplication())
        assertNull(store.splitIntervals())

        store.save(PhoneSettings(autoPauseEnabled = true, imperialUnits = true, splitIntervals = "{}"))
        assertEquals("{}", store.splitIntervals())

        // A phone app released before the splits were shared sends none: back to the defaults.
        store.save(PhoneSettings(autoPauseEnabled = true, imperialUnits = true, splitIntervals = null))
        assertNull(store.splitIntervals())
    }

    @Test
    fun theSettingsItemCarriesTheFavoriteActivityTypesAsSent() {
        val favorites = """["hike","mtb_ride","sailing","run"]"""

        assertEquals(favorites, item(favoriteActivityTypes = favorites).phoneSettings()?.favoriteActivityTypes)
        // Phone apps released before the favorites were shared send none.
        assertNull(item().phoneSettings()?.favoriteActivityTypes)
    }

    @Test
    fun savingFollowsTheFavoriteActivityTypesOfTheLatestItem() {
        val application = RuntimeEnvironment.getApplication()
        val store = WatchSettingsPreferences(application)
        assertEquals(WatchFavoriteActivityTypes.DEFAULTS, store.favoriteActivityTypes.value)
        val favorites =
            listOf(WatchActivityType.HIKE, WatchActivityType.MTB_RIDE, WatchActivityType.SAILING, WatchActivityType.RUN)

        store.save(PhoneSettings(autoPauseEnabled = true, imperialUnits = true, favoriteActivityTypes = """["hike","mtb_ride","sailing","run"]"""))
        assertEquals(favorites, store.favoriteActivityTypes.value)
        // Kept for the next launch.
        assertEquals(favorites, WatchSettingsPreferences(application).favoriteActivityTypes.value)

        // A phone app released before the favorites were shared sends none: back to the defaults.
        store.save(PhoneSettings(autoPauseEnabled = true, imperialUnits = true, favoriteActivityTypes = null))
        assertEquals(WatchFavoriteActivityTypes.DEFAULTS, store.favoriteActivityTypes.value)
        assertEquals(WatchFavoriteActivityTypes.DEFAULTS, WatchSettingsPreferences(application).favoriteActivityTypes.value)
    }

    @Test
    fun theSettingsItemNamesAnAccountOnlyWithBothItsKeys() {
        assertEquals(account, item(connectionOrigin = ORIGIN, connectionProfileId = PROFILE_ID).phoneSettings()?.account)

        assertNull(item(connectionOrigin = ORIGIN).phoneSettings()?.account)
        assertNull(item(connectionProfileId = PROFILE_ID).phoneSettings()?.account)
        assertNull(item(connectionOrigin = "", connectionProfileId = PROFILE_ID).phoneSettings()?.account)
        assertNull(item(connectionOrigin = ORIGIN, connectionProfileId = "").phoneSettings()?.account)
        // Signed out on the phone, or a phone app released before the account was shared.
        assertNull(item().phoneSettings()?.account)
    }

    @Test
    fun savingFollowsTheAccountOfTheLatestItem() {
        val store = WatchSettingsPreferences(RuntimeEnvironment.getApplication())
        assertNull(store.account())

        store.save(PhoneSettings(autoPauseEnabled = true, imperialUnits = true, account = account))
        assertEquals(account, store.account())

        // Signed out on the phone: a workout started now belongs to no account.
        store.save(PhoneSettings(autoPauseEnabled = true, imperialUnits = true, account = null))
        assertNull(store.account())
    }

    @Test
    fun anItemFromANewerPhoneAppIsNotRead() {
        assertNull(item(version = WatchProtocol.SETTINGS_VERSION + 1, measurementSystem = "imperial").phoneSettings())
    }

    @Test
    fun theSettingsKeepTheirOwnVersionSoAnOlderWatchReadsThem() {
        // A phone with newer handoffs still writes settings an older watch reads.
        assertTrue(WatchProtocol.SETTINGS_VERSION < WatchProtocol.PAYLOAD_VERSION)
        assertEquals(true, item(version = WatchProtocol.SETTINGS_VERSION).phoneSettings()?.autoPauseEnabled)
        assertNull(item(version = WatchProtocol.PAYLOAD_VERSION).phoneSettings())
    }

    @Test
    fun savingKeepsASettingTheItemLacks() {
        val store = WatchSettingsPreferences(RuntimeEnvironment.getApplication())
        store.save(PhoneSettings(autoPauseEnabled = true, imperialUnits = true))

        store.save(PhoneSettings(autoPauseEnabled = false, imperialUnits = null))

        assertEquals(false, store.autoPauseEnabled())
        assertEquals(true, store.imperialUnits())
    }

    @Test
    fun thePhoneAppsUnitsWinOverTheWatchsOwn() {
        assertTrue(WorkoutFormat.imperial(phoneChoice = true, locale = ULocale.GERMANY))
        assertFalse(WorkoutFormat.imperial(phoneChoice = false, locale = ULocale.US))
    }

    @Test
    fun beforeThePhoneSendsItsUnitsTheWatchFollowsItsOwnMeasurementSystem() {
        assertTrue(WorkoutFormat.imperial(phoneChoice = null, locale = ULocale.US))
        assertTrue(WorkoutFormat.imperial(phoneChoice = null, locale = ULocale.UK))
        assertFalse(WorkoutFormat.imperial(phoneChoice = null, locale = ULocale.GERMANY))
    }

    /** How often the watch face was asked for a new complication; the tile is asked with it. */
    private fun glanceUpdates(): Int =
        shadowOf(RuntimeEnvironment.getApplication()).broadcastIntents.count { it.action == REQUEST_COMPLICATION_UPDATE }

    // The tile and the complication are never polled, so they would show the
    // old units until the next workout.
    @Test
    fun changedUnitsAskForANewTileAndComplication() {
        val store = WatchSettingsPreferences(RuntimeEnvironment.getApplication())

        store.save(PhoneSettings(autoPauseEnabled = true, imperialUnits = true))
        assertEquals(1, glanceUpdates())

        store.save(PhoneSettings(autoPauseEnabled = true, imperialUnits = false))
        assertEquals(2, glanceUpdates())
    }

    @Test
    fun settingsThatKeepTheUnitsAskForNoNewTileOrComplication() {
        val store = WatchSettingsPreferences(RuntimeEnvironment.getApplication())
        store.save(PhoneSettings(autoPauseEnabled = true, imperialUnits = true))
        val updates = glanceUpdates()

        store.save(PhoneSettings(autoPauseEnabled = false, imperialUnits = true, splitIntervals = "{}"))
        // A phone app released before the units were shared sends none.
        store.save(PhoneSettings(autoPauseEnabled = true, imperialUnits = null))

        assertEquals(updates, glanceUpdates())
    }
}
