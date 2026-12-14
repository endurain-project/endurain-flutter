package com.endurain.endurain.wear

import android.app.Application
import android.icu.util.ULocale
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
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35], application = Application::class)
class PhoneSettingsTest {
    private fun item(
        version: Int? = WatchProtocol.PAYLOAD_VERSION,
        measurementSystem: String? = null,
    ) = DataMap().apply {
        version?.let { putInt(WatchProtocol.KEY_VERSION, it) }
        putBoolean(WatchProtocol.KEY_AUTO_PAUSE_ENABLED, true)
        putInt(WatchProtocol.KEY_AUTO_PAUSE_DELAY_SECONDS, 5)
        measurementSystem?.let { putString(WatchProtocol.KEY_MEASUREMENT_SYSTEM, it) }
    }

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
    fun anItemFromANewerPhoneAppIsNotRead() {
        assertNull(item(version = WatchProtocol.PAYLOAD_VERSION + 1, measurementSystem = "imperial").phoneSettings())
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
}
