package com.endurain.endurain.wear

import android.app.Application
import androidx.activity.ComponentActivity
import androidx.compose.runtime.Composable
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ExperimentalTestApi
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.filter
import androidx.compose.ui.test.getUnclippedBoundsInRoot
import androidx.compose.ui.test.hasClickAction
import androidx.compose.ui.test.hasContentDescription
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onRoot
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performRotaryScrollInput
import androidx.compose.ui.test.performScrollToNode
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.swipeLeft
import androidx.compose.ui.test.swipeRight
import androidx.compose.ui.test.swipeUp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.height
import androidx.compose.ui.unit.width
import androidx.wear.compose.material3.AppScaffold
import androidx.wear.compose.material3.MaterialTheme
import com.endurain.endurain.activity.LapMarkData
import com.endurain.endurain.watchlink.WatchActivityType
import com.endurain.endurain.watchlink.WatchFavoriteActivityTypes
import com.endurain.endurain.watchlink.WatchRecording
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode
import kotlin.math.abs
import kotlin.math.hypot
import kotlin.math.min

/**
 * The screens on the smallest round watch, at the default font size: every
 * line and button can be scrolled to and then sits whole on the display,
 * as the Wear OS app quality guidelines require. [RoundScreenEdgeTest] checks
 * the curve of the display in every language.
 */
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@RunWith(RobolectricTestRunner::class)
@Config(
    sdk = [35],
    application = Application::class,
    qualifiers = "w192dp-h192dp-small-notlong-round-watch-xhdpi-keyshidden-nonav",
)
class SmallRoundScreensTest {
    @get:Rule
    val compose = createAndroidComposeRule<ComponentActivity>()

    private fun string(id: Int, vararg args: Any): String = compose.activity.getString(id, *args)

    private fun show(content: @Composable () -> Unit) =
        compose.setContent { MaterialTheme { AppScaffold { content() } } }

    private fun activeState() =
        WorkoutUiState(
            phase = WorkoutPhase.Active(paused = false),
            activityType = WatchActivityType.RUN,
            recording = WatchRecording("s", WatchActivityType.RUN, System.currentTimeMillis()),
            distanceMeters = 2_400.0,
            heartRateBpm = 142,
            speed = SpeedSample(3.0, System.currentTimeMillis()),
            caloriesKilocalories = 187.4,
            locationStatus = SensorStatus.ACQUIRING,
        )

    private fun showActive(state: WorkoutUiState) =
        show { ActiveScreen(state, AmbientState(), onPause = {}, onResume = {}, onLap = {}, onEnd = {}) }

    /** Scrolls the list to its end, where the EdgeButton [text] shows whole on the bottom edge of the display. */
    private fun assertEdgeButton(text: String) = assertEdgeButton(hasText(text), text)

    /** Scrolls the list to its end, where the EdgeButton [matcher] finds shows whole on the bottom edge of the display. */
    private fun assertEdgeButton(
        matcher: SemanticsMatcher,
        name: String,
    ) {
        compose.shownList().scrollToEnd()
        val screen = compose.onRoot().getUnclippedBoundsInRoot()
        val bounds = compose.onNode(matcher).getUnclippedBoundsInRoot()
        assertTrue(
            "\"$name\" at $bounds is not on the bottom edge of $screen",
            bounds.bottom <= screen.bottom && bounds.bottom >= screen.bottom - screen.height * 0.03f,
        )
    }

    /** Scrolls the vertical list holding [text] to it, then checks it lies whole within the display. */
    private fun assertFits(text: String) = assertFits(hasText(text), text)

    /** Scrolls the vertical list holding the node [matcher] finds to it, then checks it lies whole within the display. */
    private fun assertFits(
        matcher: SemanticsMatcher,
        name: String,
    ) {
        compose.shownList().performScrollToNode(matcher)
        val screen = compose.onRoot().getUnclippedBoundsInRoot()
        val bounds = compose.onNode(matcher).getUnclippedBoundsInRoot()
        assertTrue(
            "\"$name\" at $bounds runs past the screen $screen",
            bounds.height > 0.dp && bounds.top >= screen.top && bounds.bottom <= screen.bottom,
        )
    }

    /**
     * Checks every button wholly on the screen lies inside the round display:
     * no end of its pill, or edge of its circle, reaches past the screen's
     * edge. The screen's [edgeButton], if it has one, is left out: its shape
     * follows the bottom edge, so its box spans the whole width.
     */
    private fun assertButtonsInsideTheRoundScreen(edgeButton: String? = null) {
        val screen = compose.onRoot().getUnclippedBoundsInRoot()
        val buttons = compose.onAllNodes(if (edgeButton == null) hasClickAction() else hasClickAction() and !hasText(edgeButton) and !hasContentDescription(edgeButton))
        (0 until buttons.fetchSemanticsNodes().size).map { buttons[it].getUnclippedBoundsInRoot() }
            .filter { it.top >= screen.top && it.bottom <= screen.bottom }
            .forEach { button ->
                val capRadius = min(button.width.value, button.height.value) / 2
                val centerX = (screen.left + screen.right).value / 2
                val centerY = (screen.top + screen.bottom).value / 2
                val buttonY = (button.top + button.bottom).value / 2
                listOf(button.left.value + capRadius, button.right.value - capRadius).forEach { capX ->
                    val reach = hypot(capX - centerX, buttonY - centerY) + capRadius
                    assertTrue("the button at $button reaches past the round screen", reach <= screen.width.value / 2 + 0.5f)
                }
            }
    }

    @Test
    fun theStartScreenFits() {
        show { StartScreen(true, waitingWorkouts(1), 5, WatchFavoriteActivityTypes.DEFAULTS, onStart = {}, onCycleCountdown = {}, onDelete = {}) }

        assertFits(string(R.string.app_name))
        assertFits(string(R.string.countdown_setting, string(R.string.countdown_seconds, 5)))
        assertFits(string(R.string.waiting_for_phone, 1))
        assertFits(string(R.string.more_activities))
        compose.onNode(hasText(string(R.string.more_activities))).performClick()

        assertFits(string(R.string.activity_group_running))
        assertFits(string(R.string.activity_inline_skating))
    }

    @Test
    fun theCountdownFits() {
        val endsAt = System.currentTimeMillis() + 5_000
        show {
            CountdownScreen(
                activeState().copy(phase = WorkoutPhase.CountingDown(endsAt)),
                AmbientState(),
                endsAt,
                onCancel = {},
                onStartNow = {},
            )
        }

        assertFits(string(R.string.countdown_starts_in))
        assertFits(string(R.string.gps_acquiring))
        assertFits(string(R.string.countdown_start_now))
        assertEdgeButton(hasContentDescription(string(R.string.cancel)), string(R.string.cancel))
        assertButtonsInsideTheRoundScreen(edgeButton = string(R.string.cancel))
    }

    @Test
    fun theConfirmationFits() {
        show { ConfirmScreen(string(R.string.takeover_confirm), string(R.string.takeover_start), {}, {}) }

        assertFits(string(R.string.takeover_confirm))
        assertFits(string(R.string.takeover_start))
        assertEdgeButton(hasContentDescription(string(R.string.cancel)), string(R.string.cancel))
        assertButtonsInsideTheRoundScreen(edgeButton = string(R.string.cancel))
    }

    @Test
    fun theMessageFits() {
        show { MessageScreen(string(R.string.restore_failed)) {} }

        assertFits(string(R.string.restore_failed))
        assertEdgeButton(string(R.string.ok))
        assertButtonsInsideTheRoundScreen(edgeButton = string(R.string.ok))
    }

    @Test
    fun theMetricsPageFits() {
        showActive(activeState())

        assertFits(string(R.string.activity_run))
        assertFits(string(R.string.calories_kcal, "187"))
        assertFits(string(R.string.gps_acquiring))
    }

    @OptIn(ExperimentalTestApi::class)
    @Test
    fun theCrownScrollsThePageShown() {
        showActive(activeState())
        val list = compose.shownList()
        val scrolled = { list.fetchSemanticsNode().config[SemanticsProperties.VerticalScrollAxisRange].value() }
        val before = scrolled()

        compose.onRoot().performRotaryScrollInput { rotateToScrollVertically(100f) }
        compose.waitForIdle()

        assertTrue("the metrics page did not scroll", scrolled() > before)
        compose.onNode(hasContentDescription(string(R.string.pause))).assertDoesNotExist()
    }

    @Test
    fun theControlsPageFits() {
        showActive(activeState())

        compose.onRoot().performTouchInput { swipeRight() }

        assertFits(string(R.string.lap))
        // Pause and End are icons, so no translation of their names breaks
        // in a half-width button; TalkBack reads the names.
        listOf(R.string.pause, R.string.end).map(::string).forEach {
            assertFits(hasContentDescription(it), it)
            compose.onNode(hasText(it)).assertDoesNotExist()
        }
        assertButtonsInsideTheRoundScreen()
    }

    @Test
    fun theSummaryFits() {
        val laps = (1..4).map { WatchLap(it, 300, 1_000.0) }
        val summary =
            WorkoutSummary(WatchActivityType.RUN, 0, 1_200_000, 4_000.0, hasRoute = true, caloriesKilocalories = 312.0, laps = laps)
        show { SummaryScreen(summary) {} }

        assertFits(string(R.string.workout_saved))
        assertFits(string(R.string.summary_uploads))
        assertEdgeButton(string(R.string.done))
        assertButtonsInsideTheRoundScreen(edgeButton = string(R.string.done))
    }

    @Test
    fun aLineOfTextShrinksWithItsSlotNearTheEdge() {
        val laps = (1..8).map { WatchLap(it, 300, 1_000.0) }
        val summary =
            WorkoutSummary(WatchActivityType.RUN, 0, 2_400_000, 8_000.0, hasRoute = true, caloriesKilocalories = 624.0, laps = laps)
        show { SummaryScreen(summary) {} }
        // Lap lines, all alike, now run from the middle of the screen to its bottom edge.
        compose.onRoot().performTouchInput { swipeUp(startY = centerY + 60f, endY = centerY - 60f) }
        compose.waitForIdle()

        val screen = compose.onRoot().fetchSemanticsNode().boundsInRoot
        // The drawn bounds, scaled by the list's transformation of each line.
        val lapLines =
            compose.onAllNodes(hasText(string(R.string.lap_title, 1).substringBefore("1"), substring = true))
                .fetchSemanticsNodes().map { it.boundsInRoot }
                .filter { it.top >= screen.top && it.bottom <= screen.bottom }
        val middle = lapLines.minBy { abs(it.center.y - screen.center.y) }
        val edge = lapLines.maxBy { it.bottom }
        assertTrue(
            "the line at the edge ($edge) is drawn as tall as the one in the middle ($middle)",
            edge.height < middle.height * 0.9f,
        )
    }

    @Test
    fun theLapsPageFits() {
        val start = System.currentTimeMillis() - 200_000
        val recording =
            WatchRecording("s", WatchActivityType.RUN, start)
                .copy(laps = listOf(LapMarkData("2027-01-15T08:02:05.000Z", 125, 400.0)))
        showActive(activeState().copy(recording = recording, distanceMeters = 700.0))

        compose.onRoot().performTouchInput { swipeLeft() }

        assertFits(string(R.string.lap_title, 2))
        assertFits(string(R.string.last_lap, "02:05"))
    }
}
