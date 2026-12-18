package com.endurain.endurain.activity

import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * JVM unit tests for [AnnouncementStateData] serialization: the durability
 * contract between scheduler callbacks (and across a foreground service
 * restart), so a regression here would silently reset the
 * "already announced" bookkeeping and cause duplicate announcements.
 */
class AnnouncementModelsTest {

    private fun sampleState() = AnnouncementStateData(
        enabled = true,
        duckOtherAudio = false,
        intervalUnit = AnnouncementStateData.UNIT_TIME,
        distanceIntervalMeters = 2500.0,
        timeIntervalSeconds = 600,
        useImperialUnits = true,
        metric = AnnouncementStateData.METRIC_SPEED,
        languageTag = "fr-FR",
        distanceUnitTemplate = "{value} mi",
        metricUnitTemplate = "{value} mph",
        metricLabel = "Vitesse",
        messageTemplate =
            "Distance {distance}. Temps {duration}. " +
                "Tour {lapMetric}. Total {overallMetric}.",
        autoPausedMessage = "Enregistrement en pause",
        autoResumedMessage = "Enregistrement repris",
        noPaceMessage = "Pas d'allure",
        maxSpeedMetersPerSecond = 35.0,
        lapMessageTemplate = "Tour {lap}. {distance} en {duration}. {lapMetric}.",
        cumulativeDistanceMeters = 4321.5,
        lastAnnouncedDistanceIndex = 4,
        lastAnnouncedTimeIndex = 2,
        lastLatitude = 38.7169,
        lastLongitude = -9.1399,
        lastElapsedSeconds = 1234,
        lastAnnouncementDistanceMeters = 2500.0,
        lastAnnouncementElapsedSeconds = 600,
        filter = AnnouncementFilterState(
            inSegment = true,
            head = listOf(
                AnnouncementFix(38.7169, -9.1399, 1_767_225_601_000L, 1233),
                AnnouncementFix(38.7170, -9.1399, 1_767_225_602_000L, 1234),
            ),
            headSettled = false,
            lastKept = AnnouncementFix(38.7168, -9.1399, 1_767_225_600_000L, 1232),
            drops = 2,
        ),
        lapStartDistanceMeters = 3200.25,
        lapStartElapsedSeconds = 960,
    )

    @Test
    fun roundTripsThroughJsonPreservingEveryField() {
        val state = sampleState()

        val decoded = AnnouncementStateData.fromJson(state.toJson())

        assertEquals(state, decoded)
    }

    @Test
    fun isTimeBasedReflectsTheIntervalUnit() {
        assertTrue(sampleState().isTimeBased)
        assertEquals(false, sampleState().copy(intervalUnit = "distance").isTimeBased)
    }

    @Test
    fun fromJsonReturnsNullWithoutALanguageTag() {
        val json = sampleState().toJson()
        json.remove("languageTag")

        assertNull(AnnouncementStateData.fromJson(json))
    }

    @Test
    fun fromJsonToleratesAMissingOptionalLastPoint() {
        val json = sampleState().toJson()
        json.remove("lastLatitude")
        json.remove("lastLongitude")

        val decoded = AnnouncementStateData.fromJson(json)

        assertEquals(null, decoded?.lastLatitude)
        assertEquals(null, decoded?.lastLongitude)
    }

    @Test
    fun fromStartArgumentsParsesTheDartChannelPayload() {
        val args = mapOf<String, Any?>(
            "enabled" to true,
            "duckOtherAudio" to false,
            "intervalUnit" to "distance",
            "distanceIntervalMeters" to 1000.0,
            "timeIntervalSeconds" to 300,
            "useImperialUnits" to false,
            "metric" to "pace",
            "languageTag" to "en-US",
            "distanceUnitTemplate" to "{value} km",
            "metricUnitTemplate" to "{value} min/km",
            "metricLabel" to "Pace",
            "messageTemplate" to
                "Distance {distance}. Time {duration}. " +
                "Lap {lapMetric}. Overall {overallMetric}.",
            "autoPausedMessage" to "Recording paused",
            "autoResumedMessage" to "Recording resumed",
            "noPaceMessage" to "No pace",
            "maxSpeedMetersPerSecond" to 12,
            "lapMessageTemplate" to "Lap {lap}. {distance} in {duration}. {lapMetric}.",
        )

        val state = AnnouncementStateData.fromStartArguments(args)

        assertEquals(true, state?.enabled)
        assertEquals(false, state?.duckOtherAudio)
        assertEquals("en-US", state?.languageTag)
        assertEquals(AnnouncementStateData.METRIC_PACE, state?.metric)
        assertEquals("Recording paused", state?.transitionMessage(autoPaused = true))
        assertEquals("Recording resumed", state?.transitionMessage(autoPaused = false))
        assertEquals("No pace", state?.noPaceMessage)
        assertEquals(12.0, state?.maxSpeedMetersPerSecond ?: -1.0, 0.0)
        assertEquals("Lap {lap}. {distance} in {duration}. {lapMetric}.", state?.lapMessageTemplate)
        // Progress fields always start clean for a brand-new recording.
        assertEquals(0.0, state?.cumulativeDistanceMeters ?: -1.0, 0.0)
        assertEquals(0, state?.lastAnnouncedDistanceIndex)
        assertEquals(0.0, state?.lapStartDistanceMeters ?: -1.0, 0.0)
        assertEquals(0, state?.lapStartElapsedSeconds)
    }

    @Test
    fun fromStartArgumentsReturnsNullWithoutArguments() {
        assertNull(AnnouncementStateData.fromStartArguments(null))
    }

    @Test
    fun fromStartArgumentsReturnsNullWithoutALanguageTag() {
        assertNull(AnnouncementStateData.fromStartArguments(mapOf("enabled" to true)))
    }

    @Test
    fun transitionMessagesRequireEnabledAnnouncementsAndNonBlankText() {
        assertNull(sampleState().copy(enabled = false).transitionMessage(autoPaused = true))
        assertNull(sampleState().copy(autoPausedMessage = "").transitionMessage(autoPaused = true))
        assertNull(sampleState().copy(autoResumedMessage = " ").transitionMessage(autoPaused = false))
    }

    @Test
    fun legacyStateWithoutTransitionMessagesRemainsSilent() {
        val json = sampleState().toJson()
        json.remove("autoPausedMessage")
        json.remove("autoResumedMessage")

        val state = AnnouncementStateData.fromJson(json)

        assertNull(state?.transitionMessage(autoPaused = true))
        assertNull(state?.transitionMessage(autoPaused = false))
    }

    @Test
    fun stateSavedBeforeTheNoPacePhraseLoadsWithoutOne() {
        val json = sampleState().toJson()
        json.remove("noPaceMessage")

        assertEquals("", AnnouncementStateData.fromJson(json)?.noPaceMessage)
    }

    @Test
    fun stateSavedBeforeTheFilterCapsNothingAndStartsTheFilterAfresh() {
        val json = sampleState().toJson()
        json.remove("maxSpeedMetersPerSecond")
        json.remove("filter")

        val state = AnnouncementStateData.fromJson(json)

        assertEquals(
            AnnouncementStateData.NO_SPEED_CAP,
            state?.maxSpeedMetersPerSecond ?: -1.0,
            0.0,
        )
        assertEquals(AnnouncementFilterState(), state?.filter)
    }

    @Test
    fun stateSavedBeforeLapsSpeaksNoLapAndStartsTheLapAtTheStart() {
        val json = sampleState().toJson()
        json.remove("lapMessageTemplate")
        json.remove("lapStartDistanceMeters")
        json.remove("lapStartElapsedSeconds")

        val state = AnnouncementStateData.fromJson(json)

        assertEquals("", state?.lapMessageTemplate)
        assertEquals(0.0, state?.lapStartDistanceMeters ?: -1.0, 0.0)
        assertEquals(0, state?.lapStartElapsedSeconds)
    }

    @Test
    fun startArgumentsWithoutALapTemplateSpeakNoLap() {
        val state = AnnouncementStateData.fromStartArguments(mapOf("languageTag" to "en-US"))

        assertEquals("", state?.lapMessageTemplate)
    }

    @Test
    fun toJsonOmitsAbsentOptionalLastPoint() {
        val json = sampleState().copy(lastLatitude = null, lastLongitude = null).toJson()

        assertEquals(false, json.has("lastLatitude"))
        assertEquals(false, json.has("lastLongitude"))
    }

    @Test
    fun handlesIntegerJsonNumbersForDoubleFields() {
        // org.json may hand back an Int for a whole-number value; the parser
        // must not throw a ClassCastException on that.
        val json = JSONObject()
            .put("enabled", true)
            .put("duckOtherAudio", true)
            .put("intervalUnit", "distance")
            .put("distanceIntervalMeters", 1000)
            .put("timeIntervalSeconds", 300)
            .put("useImperialUnits", false)
            .put("metric", "pace")
            .put("languageTag", "en-US")
            .put("distanceUnitTemplate", "{value} km")
            .put("metricUnitTemplate", "{value} min/km")
            .put("metricLabel", "Pace")
            .put("messageTemplate", "{distance} {duration} {lapMetric} {overallMetric}")
            .put("cumulativeDistanceMeters", 500)

        val decoded = AnnouncementStateData.fromJson(json)

        assertEquals(1000.0, decoded?.distanceIntervalMeters ?: -1.0, 0.0001)
        assertEquals(500.0, decoded?.cumulativeDistanceMeters ?: -1.0, 0.0001)
    }
}
