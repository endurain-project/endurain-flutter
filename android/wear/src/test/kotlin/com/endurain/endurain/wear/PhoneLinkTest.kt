package com.endurain.endurain.wear

import com.endurain.endurain.watchlink.HandoffFileStore
import com.endurain.endurain.watchlink.WatchActivityType
import com.endurain.endurain.watchlink.WatchRecordingStore
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import org.json.JSONObject
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import java.io.File
import java.io.IOException
import java.nio.file.Files
import java.util.concurrent.TimeUnit

private const val NOW = 1_800_000_000_000L

private class FakePhoneDataLayer : PhoneDataLayer {
    val published = mutableListOf<String>()
    val deleted = mutableListOf<String>()
    var acknowledged: List<String> = emptyList()
    var publishFailure: Exception? = null
    var whilePublishing: () -> Unit = {}
    var acknowledgementFailure: Exception? = null
    var settings: PhoneSettings? = null

    override suspend fun publishHandoff(
        sessionId: String,
        data: ByteArray,
    ) {
        publishFailure?.let { throw it }
        whilePublishing()
        published += sessionId
    }

    override suspend fun deleteHandoff(sessionId: String) {
        deleted += sessionId
    }

    override suspend fun phoneSettings(): PhoneSettings? = settings

    override suspend fun acknowledgedSessionIds(): List<String> {
        acknowledgementFailure?.let { throw it }
        return acknowledged
    }
}

@OptIn(ExperimentalCoroutinesApi::class)
class PhoneLinkTest {
    private lateinit var root: File
    private lateinit var outbox: HandoffFileStore
    private val dataLayer = FakePhoneDataLayer()
    private var countChanges = 0
    private val phoneSettings = FakeWatchSettingsStore()

    @Before
    fun setUp() {
        root = Files.createTempDirectory("phone-link").toFile()
        outbox = HandoffFileStore(File(root, "outbox"))
    }

    @After
    fun tearDown() {
        root.deleteRecursively()
    }

    private fun TestScope.phoneLink() =
        PhoneLink(
            outbox = outbox,
            dataLayer = dataLayer,
            scope = TestScope(StandardTestDispatcher(testScheduler)),
            settingsStore = phoneSettings,
            onWaitingCountChanged = { countChanges++ },
        )

    @Test
    fun enqueueKeepsTheWorkoutAndPublishesIt() =
        runTest {
            val link = phoneLink()

            link.enqueue(byteArrayOf(1), "a")
            runCurrent()

            assertEquals(listOf("a"), outbox.entries().map { it.sessionId })
            assertEquals(listOf("a"), dataLayer.published)
            assertEquals(1, link.waiting.value.size)
            assertEquals(1, countChanges)
        }

    @Test
    fun aFailedPublishKeepsTheWorkoutForTheNextLaunch() =
        runTest {
            dataLayer.publishFailure = IOException("offline")
            val link = phoneLink()
            link.enqueue(byteArrayOf(1), "a")
            runCurrent()
            assertEquals(1, outbox.entries().size)

            dataLayer.publishFailure = null
            link.republishPending()
            runCurrent()

            assertEquals(listOf("a"), dataLayer.published)
            assertEquals(1, outbox.entries().size)
        }

    @Test
    fun anAcknowledgementDropsTheWorkoutAndItsItem() =
        runTest {
            val link = phoneLink()
            link.enqueue(byteArrayOf(1), "a")
            runCurrent()

            link.acknowledged("a")
            runCurrent()

            assertTrue(outbox.entries().isEmpty())
            assertEquals(listOf("a"), dataLayer.deleted)
            assertEquals(0, link.waiting.value.size)
            assertEquals(2, countChanges)
        }

    @Test
    fun republishingDropsWhatThePhoneAcknowledgedWhileTheAppWasNotRunning() =
        runTest {
            outbox.save(byteArrayOf(1), "a")
            outbox.save(byteArrayOf(2), "b")
            dataLayer.acknowledged = listOf("a")
            val link = phoneLink()

            link.republishPending()
            runCurrent()

            assertEquals(listOf("b"), outbox.entries().map { it.sessionId })
            assertEquals(listOf("a"), dataLayer.deleted)
            assertEquals(listOf("b"), dataLayer.published)
            assertEquals(1, link.waiting.value.size)
        }

    @Test
    fun aWorkoutThePhoneNeverConfirmedIsKeptAndPublishedHoweverOld() =
        runTest {
            outbox.save(byteArrayOf(1), "old")
            outbox.entry("old")!!.file.setLastModified(NOW - TimeUnit.DAYS.toMillis(1_000))
            val link = phoneLink()

            link.republishPending()
            runCurrent()

            assertEquals(listOf("old"), outbox.entries().map { it.sessionId })
            assertEquals(listOf("old"), dataLayer.published)
            assertTrue(dataLayer.deleted.isEmpty())
        }

    @Test
    fun deletingAWorkoutDropsItAndItsItemOnly() =
        runTest {
            outbox.save(byteArrayOf(1), "stuck")
            outbox.save(byteArrayOf(2), "kept")
            val link = phoneLink()
            link.republishPending()
            runCurrent()
            countChanges = 0

            link.delete("stuck")
            runCurrent()

            assertEquals(listOf("kept"), outbox.entries().map { it.sessionId })
            assertEquals(listOf("kept"), link.waiting.value.map { it.sessionId })
            assertEquals(listOf("stuck"), dataLayer.deleted)
            assertEquals(1, countChanges)
        }

    // Its item, put back by the publish, would still bring it to the phone.
    @Test
    fun aWorkoutDeletedWhileItIsPublishedLeavesNoItem() =
        runTest {
            outbox.save(byteArrayOf(1), "a")
            dataLayer.whilePublishing = { outbox.remove("a") }

            phoneLink().republishPending()
            runCurrent()

            assertEquals(listOf("a"), dataLayer.published)
            assertEquals(listOf("a"), dataLayer.deleted)
        }

    @Test
    fun republishingGoesAheadWhenTheAcknowledgementsCannotBeRead() =
        runTest {
            outbox.save(byteArrayOf(1), "a")
            dataLayer.acknowledgementFailure = IOException("no Play Services")
            val link = phoneLink()

            link.republishPending()
            runCurrent()

            assertEquals(listOf("a"), dataLayer.published)
            assertEquals(1, outbox.entries().size)
        }

    @Test
    fun theLaunchPicksUpTheSettingsThePhoneLastPublished() =
        runTest {
            dataLayer.settings =
                PhoneSettings(autoPauseEnabled = true, imperialUnits = true, favoriteActivityTypes = "[\"sailing\"]")
            val link = phoneLink()

            link.republishPending()
            runCurrent()

            assertEquals(true, phoneSettings.autoPauseEnabled)
            assertEquals(true, phoneSettings.imperialUnits)
            assertEquals(WatchActivityType.SAILING, phoneSettings.favoriteActivityTypes.value.first())
        }

    @Test
    fun noPublishedSettingsKeepWhatTheWatchHas() =
        runTest {
            phoneSettings.autoPauseEnabled = true
            val link = phoneLink()

            link.republishPending()
            runCurrent()

            assertEquals(true, phoneSettings.autoPauseEnabled)
        }

    @Test
    fun aRecordedWorkoutTravelsToThePhoneAndLeavesOnceAcknowledged() =
        runTest {
            val link = phoneLink()
            val gateway = FakeGateway()
            val recorder =
                WorkoutRecorder(
                    gateway = gateway,
                    store = WatchRecordingStore(File(root, "recording")),
                    handoffs = link,
                    lastWorkout = LastWorkoutSink {},
                    platform = FakePlatform { NOW + testScheduler.currentTime },
                    countdownSetting = FakeCountdownSetting(),
                    phoneSettings = FakeWatchSettingsStore(),
                    scope = this,
                    ioDispatcher = StandardTestDispatcher(testScheduler),
                )
            recorder.start(WatchActivityType.RUN)
            runCurrent()

            recorder.end()
            runCurrent()

            val entry = outbox.entries().single()
            val envelope = JSONObject(entry.file.readText())
            assertEquals(entry.sessionId, envelope.getJSONObject("session").getString("localSessionId"))
            assertEquals(listOf(entry.sessionId), dataLayer.published)

            link.acknowledged(entry.sessionId)
            runCurrent()
            assertTrue(outbox.entries().isEmpty())
            assertEquals(listOf(entry.sessionId), dataLayer.deleted)
        }
}
