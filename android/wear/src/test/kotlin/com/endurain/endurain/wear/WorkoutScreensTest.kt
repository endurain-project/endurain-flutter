package com.endurain.endurain.wear

import android.accessibilityservice.AccessibilityServiceInfo
import android.app.Application
import android.os.Build
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityManager
import androidx.activity.ComponentActivity
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.assertCountEquals
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertIsEnabled
import androidx.compose.ui.test.assertIsNotDisplayed
import androidx.compose.ui.test.assertIsNotEnabled
import androidx.compose.ui.test.doubleClick
import androidx.compose.ui.test.hasContentDescription
import androidx.compose.ui.test.hasScrollAction
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onFirst
import androidx.compose.ui.test.onRoot
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollToNode
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.swipeLeft
import androidx.compose.ui.test.swipeRight
import androidx.wear.compose.material3.AppScaffold
import androidx.wear.compose.material3.MaterialTheme
import com.endurain.endurain.activity.LapMarkData
import com.endurain.endurain.watchlink.WatchActivityType
import com.endurain.endurain.watchlink.WatchActivityTypeGroup
import com.endurain.endurain.watchlink.WatchFavoriteActivityTypes
import com.endurain.endurain.watchlink.WatchRecording
import com.endurain.endurain.watchlink.WatchSplitAlert
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import java.util.Locale

@RunWith(RobolectricTestRunner::class)
@Config(
    sdk = [35],
    application = Application::class,
    qualifiers = "w227dp-h227dp-small-notlong-round-watch-xhdpi-keyshidden-nonav",
)
class WorkoutScreensTest {
    @get:Rule
    val compose = createAndroidComposeRule<ComponentActivity>()

    private fun string(id: Int, vararg args: Any): String = compose.activity.getString(id, *args)

    private fun show(content: @Composable () -> Unit) =
        compose.setContent { MaterialTheme { AppScaffold { content() } } }

    private fun scrollTo(text: String) {
        compose.onNode(hasScrollAction()).performScrollToNode(hasText(text))
    }

    private fun activeState(
        paused: Boolean = false,
        pausedAutomatically: Boolean = false,
        missing: Set<WorkoutMetric> = emptySet(),
    ) = WorkoutUiState(
        phase = WorkoutPhase.Active(paused),
        activityType = WatchActivityType.RUN,
        recording =
            WatchRecording("s", WatchActivityType.RUN, System.currentTimeMillis()).let {
                if (paused) it.paused(System.currentTimeMillis(), pausedAutomatically) else it
            },
        distanceMeters = 2_400.0,
        heartRateBpm = 142,
        speed = SpeedSample(3.0, System.currentTimeMillis()),
        caloriesKilocalories = 187.4,
        missingMetrics = missing,
    )

    private fun showActive(
        state: WorkoutUiState,
        ambient: AmbientState = AmbientState(),
        onPause: () -> Unit = {},
        onLap: () -> Unit = {},
        onEnd: () -> Unit = {},
    ) = show { ActiveScreen(state, ambient, onPause = onPause, onResume = {}, onLap = onLap, onEnd = onEnd) }

    private fun showStart(
        enabled: Boolean = true,
        waitingCount: Int = 0,
        countdownSeconds: Int = 0,
        favorites: List<WatchActivityType> = WatchFavoriteActivityTypes.DEFAULTS,
        onStart: (WatchActivityType) -> Unit = {},
        onCycleCountdown: () -> Unit = {},
    ) = show {
        StartScreen(enabled, waitingWorkouts(waitingCount), countdownSeconds, favorites, onStart, onCycleCountdown, onDelete = {})
    }

    private fun click(text: String) {
        scrollTo(text)
        compose.onNode(hasText(text)).performClick()
    }

    /** Opens the list of [count] waiting workouts, where deleting one takes it off; returns the deleted ids. */
    private fun showWaiting(count: Int): List<String> {
        var waiting by mutableStateOf(waitingWorkouts(count))
        val deleted = mutableListOf<String>()
        show {
            StartScreen(true, waiting, 0, WatchFavoriteActivityTypes.DEFAULTS, onStart = {}, onCycleCountdown = {}) { id ->
                deleted += id
                waiting = waiting.filter { it.sessionId != id }
            }
        }
        click(string(R.string.waiting_for_phone, count))
        return deleted
    }

    private fun queuedTime(index: Int) = compose.activity.queuedTime(waitingWorkouts(index + 1)[index])

    private fun deleteQuestion(index: Int) = hasText(queuedTime(index) + "\n" + string(R.string.delete_workout_confirm))

    /** Location and the rest already allowed, so a start button starts at once. */
    private fun grantStartPermissions() {
        shadowOf(compose.activity.application).grantPermissions(*ExercisePermissions.requestedAtStart(Build.VERSION.SDK_INT))
    }

    @Test
    fun theStartScreenOffersTheFavoritesAndTheWaitingWorkouts() {
        showStart(waitingCount = 2)

        WatchFavoriteActivityTypes.DEFAULTS.forEach {
            scrollTo(string(it.label))
            compose.onNode(hasText(string(it.label))).assertIsEnabled()
        }
        scrollTo(string(R.string.waiting_for_phone, 2))
        compose.onNode(hasText(string(R.string.waiting_for_phone, 2))).assertExists()
    }

    @Test
    fun theStartScreenListsThePhonesFavoritesOnly() {
        val favorites =
            listOf(WatchActivityType.HIKE, WatchActivityType.MTB_RIDE, WatchActivityType.SAILING, WatchActivityType.RUN)
        showStart(favorites = favorites)

        favorites.forEach {
            scrollTo(string(it.label))
            compose.onNode(hasText(string(it.label))).assertExists()
        }
        compose.onNode(hasText(string(R.string.activity_ride))).assertDoesNotExist()
        compose.onNode(hasText(string(R.string.activity_walk))).assertDoesNotExist()
    }

    @Test
    fun theStartScreenIsDisabledWhileAWorkoutStarts() {
        showStart(enabled = false)

        compose.onNode(hasText(string(R.string.activity_run))).assertIsNotEnabled()
        scrollTo(string(R.string.more_activities))
        compose.onNode(hasText(string(R.string.more_activities))).assertIsNotEnabled()
    }

    @Test
    fun aFavoriteStartsItsActivity() {
        grantStartPermissions()
        val started = mutableListOf<WatchActivityType>()
        showStart(favorites = listOf(WatchActivityType.SAILING) + WatchFavoriteActivityTypes.DEFAULTS.take(3), onStart = { started += it })

        compose.onNode(hasText(string(R.string.activity_sailing))).performClick()
        // The launcher hands back a result it has at once on the next main looper turn.
        compose.waitForIdle()

        assertEquals(listOf(WatchActivityType.SAILING), started)
    }

    @Test
    fun moreActivitiesListsEveryTypeUnderItsGroup() {
        showStart()
        scrollTo(string(R.string.more_activities))
        compose.onNode(hasText(string(R.string.more_activities))).performClick()

        WatchActivityTypeGroup.entries.forEach { group ->
            scrollTo(string(group.label))
            compose.onAllNodes(hasText(string(group.label))).onFirst().assertExists()
            WatchActivityType.entries.filter { it.group == group }.forEach { type ->
                scrollTo(string(type.label))
                compose.onAllNodes(hasText(string(type.label))).onFirst().assertIsEnabled()
            }
        }
        // The other types are headed with the Other activity's name, as on the phone.
        compose.onAllNodes(hasText(string(R.string.activity_other))).assertCountEquals(2)
        compose.onNode(hasText(string(R.string.more_activities))).assertDoesNotExist()
    }

    @Test
    fun aTypePickedFromMoreActivitiesStartsItAndReturnsToTheStartList() {
        grantStartPermissions()
        val started = mutableListOf<WatchActivityType>()
        showStart(onStart = { started += it })
        scrollTo(string(R.string.more_activities))
        compose.onNode(hasText(string(R.string.more_activities))).performClick()

        scrollTo(string(R.string.activity_kayaking))
        compose.onNode(hasText(string(R.string.activity_kayaking))).performClick()
        compose.waitForIdle()

        assertEquals(listOf(WatchActivityType.KAYAKING), started)
        compose.onNode(hasText(string(R.string.app_name))).assertExists()
    }

    @Test
    fun backFromMoreActivitiesReturnsToTheStartList() {
        showStart()
        scrollTo(string(R.string.more_activities))
        compose.onNode(hasText(string(R.string.more_activities))).performClick()
        compose.onNode(hasText(string(R.string.activity_group_running))).assertExists()

        compose.runOnUiThread { compose.activity.onBackPressedDispatcher.onBackPressed() }

        compose.onNode(hasText(string(R.string.activity_group_running))).assertDoesNotExist()
        compose.onNode(hasText(string(R.string.app_name))).assertExists()
    }

    @Test
    fun swipingMoreActivitiesAwayReturnsToTheStartList() {
        showStart()
        scrollTo(string(R.string.more_activities))
        compose.onNode(hasText(string(R.string.more_activities))).performClick()

        compose.onRoot().performTouchInput { swipeRight() }

        compose.onNode(hasText(string(R.string.activity_group_running))).assertDoesNotExist()
        compose.onNode(hasText(string(R.string.app_name))).assertExists()
    }

    @Test
    fun aWaitingWorkoutIsDeletedOnlyAfterConfirming() {
        val deleted = showWaiting(2)
        compose.onNode(hasText(string(R.string.waiting_workouts_note))).assertExists()

        click(queuedTime(0))
        compose.onNode(deleteQuestion(0)).assertExists()
        compose.onNode(hasContentDescription(string(R.string.cancel))).performClick()
        assertEquals(emptyList<String>(), deleted)

        click(queuedTime(0))
        click(string(R.string.delete))
        assertEquals(listOf("w0"), deleted)
        compose.onNode(hasText(queuedTime(0))).assertDoesNotExist()
        scrollTo(queuedTime(1))
    }

    @Test
    fun deletingTheLastWaitingWorkoutReturnsToTheStartList() {
        showWaiting(1)

        click(queuedTime(0))
        click(string(R.string.delete))

        compose.onNode(hasText(string(R.string.app_name))).assertExists()
        compose.onNode(hasText(string(R.string.waiting_workouts))).assertDoesNotExist()
    }

    @Test
    fun swipingTheDeleteQuestionAwayReturnsToTheListAndThenToTheStartList() {
        val deleted = showWaiting(1)
        click(queuedTime(0))

        compose.onRoot().performTouchInput { swipeRight() }
        compose.onNode(deleteQuestion(0)).assertDoesNotExist()
        compose.onNode(hasText(string(R.string.waiting_workouts))).assertExists()

        compose.onRoot().performTouchInput { swipeRight() }
        compose.onNode(hasText(string(R.string.waiting_workouts))).assertDoesNotExist()
        compose.onNode(hasText(string(R.string.app_name))).assertExists()
        assertEquals(emptyList<String>(), deleted)
    }

    // The message takes the place of a screen; without a new pane, TalkBack
    // would not say that anything changed.
    @Test
    fun anErrorIsAnnouncedEachTimeItsScreenAppears() {
        val manager = shadowOf(compose.activity.getSystemService(AccessibilityManager::class.java))
        manager.setEnabled(true)
        manager.setTouchExplorationEnabled(true)
        manager.setEnabledAccessibilityServiceList(listOf(AccessibilityServiceInfo()))
        val message = string(R.string.start_failed)
        var shown by mutableStateOf(false)
        show { if (shown) MessageScreen(message) { shown = false } else StartScreen(true, emptyList(), 0, emptyList(), {}, {}, {}) }
        val announced = {
            compose.waitForIdle()
            manager.sentAccessibilityEvents.count {
                it.contentChangeTypes and AccessibilityEvent.CONTENT_CHANGE_TYPE_PANE_APPEARED != 0 && message in it.text
            }
        }
        assertEquals(0, announced())

        shown = true
        assertEquals(1, announced())
        compose.onNode(hasText(string(R.string.ok))).performClick()
        compose.onNode(hasText(string(R.string.app_name))).assertExists()
        shown = true
        assertEquals(2, announced())
    }

    @Test
    fun theCountdownButtonCyclesTheSetting() {
        var cycles = 0
        showStart(countdownSeconds = 5, onCycleCountdown = { cycles++ })
        val label = string(R.string.countdown_setting, string(R.string.countdown_seconds, 5))

        scrollTo(label)
        compose.onNode(hasText(label)).performClick()

        assertEquals(1, cycles)
    }

    @Test
    fun theSummaryShowsTheWorkoutAndCloses() {
        var done = 0
        val summary =
            WorkoutSummary(WatchActivityType.RUN, 0, 65_000, 1_500.0, hasRoute = false, caloriesKilocalories = 98.6)
        show { SummaryScreen(summary) { done++ } }

        compose.onNode(hasText("01:05")).assertExists()
        compose.onNode(hasText(compose.activity.resources.distanceText(1_500.0, imperial()))).assertExists()
        compose.onNode(hasText(string(R.string.calories_kcal, "99"))).assertExists()
        scrollTo(string(R.string.summary_no_route))
        compose.onNode(hasText(string(R.string.summary_no_route))).assertExists()
        compose.onNode(hasText(string(R.string.laps))).assertDoesNotExist()
        compose.onNode(hasText(string(R.string.done))).performClick()

        assertEquals(1, done)
    }

    @Test
    fun theSummaryListsTheLaps() {
        val laps = listOf(WatchLap(1, 125, 410.5), WatchLap(2, 60, null))
        val summary = WorkoutSummary(WatchActivityType.RUN, 0, 185_000, 600.0, hasRoute = true, laps = laps)
        show { SummaryScreen(summary) {} }
        val separator = string(R.string.metric_separator)
        val distance = compose.activity.resources.distanceText(410.5, imperial())

        val lastLap = listOf(string(R.string.lap_title, 2), "01:00").joinToString(separator)
        scrollTo(lastLap)
        compose.onNode(hasText(string(R.string.laps))).assertExists()
        compose.onNode(hasText(listOf(string(R.string.lap_title, 1), "02:05", distance).joinToString(separator))).assertExists()
        compose.onNode(hasText(lastLap)).assertExists()
    }

    private fun top(text: String) = compose.onNode(hasText(text)).fetchSemanticsNode().boundsInRoot.top

    /** The units the screens show, as [imperialUnits] resolves them. */
    private fun imperial() = compose.activity.imperialUnits()

    // The test device's region (US) measures in miles; the phone app's
    // choice of kilometres wins.
    @Test
    fun theScreensShowThePhoneAppsUnits() {
        WatchSettingsPreferences(compose.activity).save(PhoneSettings(autoPauseEnabled = null, imperialUnits = false))
        val summary =
            WorkoutSummary(WatchActivityType.RIDE, 0, 65_000, 1_500.0, hasRoute = true)
        show { SummaryScreen(summary) {} }

        compose.onNode(hasText(string(R.string.distance_km, "1.50"))).assertExists()
    }

    @Test
    fun theMetricsPageShowsTimePaceHeartRateDistanceAndCaloriesInThatOrder() {
        showActive(activeState())
        val resources = compose.activity.resources
        val tops =
            listOf(
                "00:00",
                resources.paceOrSpeedMetric(WatchActivityType.RUN, 3.0, imperial()).text,
                string(R.string.heart_rate_display, 142),
                resources.distanceText(2_400.0, imperial()),
                string(R.string.calories_kcal, "187"),
            ).map { top(it) }

        assertEquals(tops.sorted(), tops)
        assertEquals(tops.size, tops.toSet().size)
        compose.onNode(hasText(string(R.string.calories_kcal, "187"))).assertIsDisplayed()
    }

    /** The words of the Apple Watch's `SpokenDuration`: no unit that is zero, unless all are. */
    @Test
    fun aSpokenDurationLeavesOutTheUnitsThatAreZero() {
        assertEquals("0 seconds", WorkoutFormat.spokenDuration(0, Locale.US))
        assertEquals("1 minute", WorkoutFormat.spokenDuration(60_999, Locale.US))
        assertEquals("1 hour, 5 seconds", WorkoutFormat.spokenDuration(3_605_000, Locale.US))
        assertEquals("2 Minuten, 1 Sekunde", WorkoutFormat.spokenDuration(121_000, Locale.GERMANY))
        assertEquals("0 seconds", WorkoutFormat.spokenDuration(-5_000, Locale.US))
    }

    @Test
    fun aSpokenDistanceNamesItsUnit() {
        assertEquals("1,50 Kilometer", WorkoutFormat.spokenDistance(1_500.0, imperial = false, locale = Locale.GERMANY))
        assertEquals("1.00 miles", WorkoutFormat.spokenDistance(1_609.344, imperial = true, locale = Locale.US))
        assertEquals("0.00 kilometers", WorkoutFormat.spokenDistance(null, imperial = false, locale = Locale.US))
    }

    /** What TalkBack reads for a value: its name first, as VoiceOver does on the Apple Watch. */
    private fun assertRead(
        label: Int,
        value: String,
    ) = compose.onNode(hasContentDescription("${string(label)}, $value")).assertExists()

    @Test
    fun talkBackNamesEveryMetric() {
        val recording = WatchRecording("s", WatchActivityType.RUN, 0).paused(3_725_000, false)
        showActive(activeState().copy(recording = recording))

        assertRead(R.string.elapsed_time, "1 hour, 2 minutes, 5 seconds")
        assertRead(R.string.pace, compose.activity.resources.paceOrSpeedMetric(WatchActivityType.RUN, 3.0, imperial()).text)
        compose.onNode(hasContentDescription(string(R.string.heart_rate_description, 142))).assertExists()
        assertRead(R.string.distance, "1.49 miles")
        assertRead(R.string.calories, "187 kcal")
    }

    @Test
    fun talkBackSaysWhichMetricIsNotKnownYet() {
        showActive(activeState().copy(speed = null, heartRateBpm = null, caloriesKilocalories = null))

        assertRead(R.string.pace, string(R.string.not_available))
        compose.onNode(hasContentDescription(string(R.string.hr_unavailable))).assertExists()
        assertRead(R.string.calories, string(R.string.not_available))
    }

    @Test
    fun talkBackNamesTheSpeedOfARide() {
        showActive(activeState().copy(activityType = WatchActivityType.RIDE))
        assertRead(R.string.speed, "6.7 mph")
    }

    @Test
    fun talkBackNamesTheValuesOfTheLap() {
        val recording =
            WatchRecording("s", WatchActivityType.RUN, 0)
                .paused(225_000, false)
                .copy(laps = listOf(LapMarkData("2027-01-15T08:02:05.000Z", 125, 400.0)))
        showActive(activeState().copy(recording = recording, distanceMeters = 700.0))

        compose.onRoot().performTouchInput { swipeLeft() }

        assertRead(R.string.lap_time, "1 minute, 40 seconds")
        assertRead(R.string.pace, compose.activity.resources.paceOrSpeedMetric(WatchActivityType.RUN, 3.0, imperial()).text)
        assertRead(R.string.distance, "0.19 miles")
    }

    @Test
    @Config(qualifiers = "w192dp-h192dp-small-notlong-round-watch-xhdpi-keyshidden-nonav")
    fun everyLineAndTheNoteFitASmallWatch() {
        showActive(activeState(paused = true, pausedAutomatically = true))
        val height = compose.onRoot().fetchSemanticsNode().boundsInRoot.bottom

        for (text in listOf("00:00", string(R.string.calories_kcal, "187"), string(R.string.auto_paused))) {
            val bounds = compose.onNode(hasText(text)).fetchSemanticsNode().boundsInRoot
            assertTrue(text, bounds.top >= 0f && bounds.bottom <= height)
        }
    }

    @Test
    fun caloriesShowAPlaceholderUntilKnown() {
        showActive(activeState().copy(caloriesKilocalories = null))
        compose.onNode(hasText(string(R.string.calories_kcal, string(R.string.calories_none)))).assertExists()
    }

    @Test
    fun caloriesHideWithoutTheirPermission() {
        showActive(activeState(missing = setOf(WorkoutMetric.CALORIES)))
        compose.onNode(hasText(string(R.string.calories_kcal, "187"))).assertDoesNotExist()
    }

    @Test
    fun aMissingPermissionIsNamedInsteadOfItsMetric() {
        showActive(activeState(missing = setOf(WorkoutMetric.HEART_RATE, WorkoutMetric.DISTANCE, WorkoutMetric.SPEED)))

        // One note fits: the location's comes first.
        compose.onNode(hasText(string(R.string.distance_not_recorded))).assertExists()
        compose.onNode(hasText(string(R.string.hr_not_recorded))).assertDoesNotExist()
        compose.onNode(hasText(string(R.string.heart_rate_display, 142))).assertDoesNotExist()
        compose.onNode(hasText(compose.activity.resources.distanceText(2_400.0, imperial()))).assertDoesNotExist()
    }

    @Test
    fun aPausedWorkoutShowsNoPace() {
        showActive(activeState(paused = true))
        val resources = compose.activity.resources

        compose.onNode(hasText(resources.paceOrSpeedMetric(WatchActivityType.RUN, null, imperial()).text)).assertExists()
        compose.onNode(hasText(resources.paceOrSpeedMetric(WatchActivityType.RUN, 3.0, imperial()).text)).assertDoesNotExist()
    }

    @Test
    fun aRunShowsNoPaceOnceSpeedsStopArriving() {
        showActive(activeState().copy(speed = SpeedSample(3.0, System.currentTimeMillis() - 60_000)))

        compose.onNode(hasText(string(if (imperial()) R.string.pace_mi else R.string.pace_km, "--:--"))).assertExists()
    }

    @Test
    fun aRideShowsNoSpeedOnceSpeedsStopArriving() {
        showActive(
            activeState().copy(
                activityType = WatchActivityType.RIDE,
                speed = SpeedSample(3.0, System.currentTimeMillis() - 60_000),
            ),
        )

        compose.onNode(hasText(string(if (imperial()) R.string.speed_mph else R.string.speed_kmh, "--"))).assertExists()
    }

    @Test
    fun anAutomaticPauseIsLabelled() {
        showActive(activeState(paused = true, pausedAutomatically = true))

        compose.onNode(hasText(string(R.string.auto_paused))).assertExists()
    }

    @Test
    fun theUsersPauseIsNotLabelledAutomatic() {
        showActive(activeState(paused = true))

        compose.onNode(hasText(string(R.string.auto_paused))).assertDoesNotExist()
    }

    @Test
    fun theNoteShowsTheMostPressingStateFirst() {
        val paused = activeState(paused = true, pausedAutomatically = true)
        assertEquals(R.string.saving, workoutNote(paused, ending = true))
        assertEquals(R.string.auto_paused, workoutNote(paused.copy(locationStatus = SensorStatus.UNAVAILABLE), ending = false))
        val running = activeState(missing = setOf(WorkoutMetric.HEART_RATE))
        assertEquals(R.string.gps_lost, workoutNote(running.copy(locationStatus = SensorStatus.UNAVAILABLE), ending = false))
        assertEquals(R.string.hr_not_recorded, workoutNote(running, ending = false))
        assertEquals(
            R.string.hr_unavailable,
            workoutNote(activeState().copy(heartRateStatus = SensorStatus.UNAVAILABLE), ending = false),
        )
        assertEquals(null, workoutNote(activeState(), ending = false))
    }

    @Test
    fun anUnavailableAutoPauseShowsOnlyWithoutAMorePressingNote() {
        val state = activeState().let { it.copy(recording = it.recording!!.copy(autoPauseUnavailable = true)) }
        showActive(state)
        compose.onNode(hasText(string(R.string.auto_pause_unavailable))).assertExists()

        assertEquals(
            R.string.hr_unavailable,
            workoutNote(state.copy(heartRateStatus = SensorStatus.UNAVAILABLE), ending = false),
        )
        val pausedByTheUser = state.copy(recording = state.recording!!.paused(System.currentTimeMillis()))
        assertEquals(null, workoutNote(pausedByTheUser.copy(phase = WorkoutPhase.Active(paused = true)), ending = false))
    }

    @Test
    fun ambientModeShowsOnlyTheElapsedTime() {
        showActive(activeState(), ambient = AmbientState(isAmbient = true))

        compose.onNode(hasText(compose.activity.resources.distanceText(2_400.0, imperial()))).assertDoesNotExist()
        compose.onNode(hasContentDescription(string(R.string.pause))).assertDoesNotExist()
    }

    @Test
    fun aDistanceSplitShowsItsNumberAndTime() {
        showActive(activeState().copy(card = WorkoutCard.Split(WatchSplitAlert.Distance(3, 276.6))))

        compose.onNode(hasText(string(R.string.split_title, 3))).assertIsDisplayed()
        compose.onNode(hasText("04:37")).assertIsDisplayed()
    }

    @Test
    fun theControlsStayAPageAwayWhileACardShows() {
        var pauses = 0
        showActive(activeState().copy(card = WorkoutCard.Lap(WatchLap(1, 60, null))), onPause = { pauses++ })

        compose.onRoot().performTouchInput { swipeRight() }
        compose.onNode(hasContentDescription(string(R.string.pause))).performClick()

        assertEquals(1, pauses)
    }

    @Test
    fun aTimeSplitShowsItsDistance() {
        showActive(activeState().copy(card = WorkoutCard.Split(WatchSplitAlert.Time(2, 677.4))))

        compose.onNode(hasText(string(R.string.split_title, 2))).assertIsDisplayed()
        compose.onNode(hasText(compose.activity.resources.distanceText(677.4, imperial()))).assertIsDisplayed()
    }

    @Test
    fun ambientModeShowsNoSplit() {
        showActive(activeState().copy(card = WorkoutCard.Split(WatchSplitAlert.Distance(1, 300.0))), ambient = AmbientState(isAmbient = true))

        compose.onNode(hasText(string(R.string.split_title, 1))).assertDoesNotExist()
    }

    @Test
    fun aLapCardShowsItsNumberTimeAndDistance() {
        showActive(activeState().copy(card = WorkoutCard.Lap(WatchLap(4, 125, 410.5))))

        compose.onNode(hasText(string(R.string.lap_title, 4))).assertIsDisplayed()
        compose.onNode(hasText("02:05")).assertIsDisplayed()
        compose.onNode(hasText(compose.activity.resources.distanceText(410.5, imperial()))).assertIsDisplayed()
    }

    @Test
    fun aLapCardWithoutADistanceShowsNone() {
        showActive(activeState().copy(card = WorkoutCard.Lap(WatchLap(1, 60, null))))

        compose.onNode(hasText(string(R.string.lap_title, 1))).assertIsDisplayed()
        compose.onNode(hasText(compose.activity.resources.distanceText(410.5, imperial()))).assertDoesNotExist()
    }

    @Test
    fun theLapButtonMarksALapOnlyWhileTheWorkoutRuns() {
        var laps = 0
        showActive(activeState(), onLap = { laps++ })

        compose.onRoot().performTouchInput { swipeRight() }
        compose.onNode(hasText(string(R.string.lap))).assertIsEnabled().performClick()

        assertEquals(1, laps)
    }

    private fun assertLapDisabled(state: WorkoutUiState) {
        showActive(state)
        compose.onRoot().performTouchInput { swipeRight() }
        compose.onNode(hasText(string(R.string.lap))).assertIsNotEnabled()
    }

    @Test
    fun theLapButtonIsDisabledWhilePaused() = assertLapDisabled(activeState(paused = true))

    @Test
    fun theLapButtonIsDisabledWhileAutoPaused() = assertLapDisabled(activeState(paused = true, pausedAutomatically = true))

    @Test
    fun theLapButtonIsDisabledWhileEnding() = assertLapDisabled(activeState().copy(phase = WorkoutPhase.Ending))

    @Test
    fun aDoubleTapOnTheMetricsMarksALapWhileTheWorkoutRuns() {
        var laps = 0
        showActive(activeState(), onLap = { laps++ })

        compose.onRoot().performTouchInput { doubleClick() }

        assertEquals(1, laps)
    }

    @Test
    fun aDoubleTapMarksNoLapWhilePaused() {
        var laps = 0
        showActive(activeState(paused = true), onLap = { laps++ })

        compose.onRoot().performTouchInput { doubleClick() }

        assertEquals(0, laps)
    }

    @Test
    fun talkBackOffersTheLapAsAnAction() {
        var laps = 0
        showActive(activeState(), onLap = { laps++ })

        val label = string(R.string.mark_lap)
        val lapAction =
            SemanticsMatcher("offers $label") { node ->
                node.config.getOrElseNullable(SemanticsActions.CustomActions) { null }.orEmpty().any { it.label == label }
            }
        compose
            .onNode(lapAction)
            .fetchSemanticsNode()
            .config[SemanticsActions.CustomActions]
            .single { it.label == label }
            .action()

        assertEquals(1, laps)
    }

    @Test
    fun theLapsPageShowsTheRunningLapAndTheLastOne() {
        val start = System.currentTimeMillis() - 200_000
        val recording =
            WatchRecording("s", WatchActivityType.RUN, start)
                .copy(laps = listOf(LapMarkData("2027-01-15T08:02:05.000Z", 125, 400.0)))
        showActive(activeState().copy(recording = recording, distanceMeters = 700.0))

        compose.onRoot().performTouchInput { swipeLeft() }

        compose.onNode(hasText(string(R.string.lap_title, 2))).assertIsDisplayed()
        compose.onNode(hasText(compose.activity.resources.distanceText(300.0, imperial()))).assertIsDisplayed()
        compose.onNode(hasText(string(R.string.last_lap, "02:05"))).assertIsDisplayed()
    }

    @Test
    fun theFirstLapRunsFromTheStart() {
        showActive(activeState())

        compose.onRoot().performTouchInput { swipeLeft() }

        compose.onNode(hasText(string(R.string.lap_title, 1))).assertIsDisplayed()
        compose.onNode(hasText(string(R.string.last_lap, "00:00"))).assertDoesNotExist()
    }

    @Test
    fun endingAWorkoutAsksFirst() {
        var ended = 0
        showActive(activeState(), onEnd = { ended++ })

        compose.onRoot().performTouchInput { swipeRight() }
        compose.onNode(hasContentDescription(string(R.string.end))).performClick()
        compose.onNode(hasText(string(R.string.end_confirm))).assertExists()
        compose.onNode(hasText(string(R.string.end_workout))).performClick()

        assertEquals(1, ended)
    }

    @Test
    fun resumingTurnsToTheMetrics() {
        var state by mutableStateOf(activeState(paused = true))
        show { ActiveScreen(state, AmbientState(), onPause = {}, onResume = {}, onLap = {}, onEnd = {}) }

        compose.onRoot().performTouchInput { swipeRight() }
        compose.onNode(hasContentDescription(string(R.string.resume))).assertIsDisplayed()
        state = activeState()
        compose.waitForIdle()

        compose.onNode(hasContentDescription(string(R.string.pause))).assertIsNotDisplayed()
    }

    @Test
    fun cancellingTheEndReturnsToTheControls() {
        showActive(activeState())

        compose.onRoot().performTouchInput { swipeRight() }
        compose.onNode(hasContentDescription(string(R.string.end))).performClick()
        compose.onNode(hasContentDescription(string(R.string.cancel))).performClick()

        compose.onNode(hasContentDescription(string(R.string.pause))).assertIsDisplayed()
    }

    @Test
    fun thePauseButtonPausesTheWorkout() {
        var pauses = 0
        showActive(activeState(), onPause = { pauses++ })

        compose.onRoot().performTouchInput { swipeRight() }
        compose.onNode(hasContentDescription(string(R.string.pause))).performClick()

        assertEquals(1, pauses)
    }
}
