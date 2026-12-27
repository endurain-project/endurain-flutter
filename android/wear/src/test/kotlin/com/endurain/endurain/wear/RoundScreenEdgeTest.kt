package com.endurain.endurain.wear

import android.app.Application
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.content.res.Resources
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import androidx.activity.ComponentActivity
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.platform.LocalResources
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.semantics.getOrNull
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onRoot
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollToNode
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.swipeLeft
import androidx.compose.ui.test.swipeRight
import androidx.compose.ui.text.TextLayoutResult
import androidx.wear.compose.material3.AppScaffold
import androidx.wear.compose.material3.MaterialTheme
import com.endurain.endurain.activity.LapMarkData
import com.endurain.endurain.watchlink.WatchActivityType
import com.endurain.endurain.watchlink.WatchFavoriteActivityTypes
import com.endurain.endurain.watchlink.WatchRecording
import com.endurain.endurain.watchlink.WatchSplitAlert
import org.junit.Assert.assertEquals
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode
import java.io.File
import java.util.Locale
import kotlin.math.hypot

/**
 * No text or button is cut off by the curve of a small round display, in any
 * language of the app, as the Wear OS app quality guidelines require. The
 * screens are drawn with the real fonts and checked where their list rests:
 * at its top, scrolling brings nothing in the upper half further in, and at
 * its end nothing in the lower half. No line of text is cut short either, and
 * no word is split between two letters without a hyphen.
 */
@GraphicsMode(GraphicsMode.Mode.NATIVE)
@RunWith(RobolectricTestRunner::class)
@Config(
    sdk = [35],
    application = Application::class,
    qualifiers = "w192dp-h192dp-small-notlong-round-watch-xhdpi-keyshidden-nonav",
)
open class RoundScreenEdgeTest {
    @get:Rule
    val compose = createAndroidComposeRule<ComponentActivity>()

    private val languages: List<Resources> by lazy {
        val base = compose.activity.resources.configuration
        File("src/main/res").listFiles { dir -> dir.name.startsWith("values") && File(dir, "strings.xml").exists() }!!
            .map { it.name.removePrefix("values").removePrefix("-").removePrefix("b+").replace("-r", "-").replace("+", "-").ifEmpty { "en" } }
            .sorted()
            .map { tag ->
                val configuration = Configuration(base).apply { setLocale(Locale.forLanguageTag(tag)) }
                compose.activity.createConfigurationContext(configuration).resources
            }
    }

    private var language by mutableStateOf<Resources?>(null)

    /** Shows [content] in the first language, given the resources of the one shown. */
    private fun show(content: @Composable (Resources) -> Unit) {
        assertEquals("the languages of the app", 30, languages.size)
        language = languages.first()
        compose.setContent {
            val resources = language!!
            CompositionLocalProvider(LocalConfiguration provides resources.configuration, LocalResources provides resources) {
                MaterialTheme { AppScaffold { content(resources) } }
            }
        }
    }

    /** Checks the screen shown in every language. */
    private fun assertNothingIsCutOff() {
        val problems = mutableListOf<String>()
        languages.forEach { resources ->
            compose.runOnUiThread { language = resources }
            compose.waitForIdle()
            val tag = resources.configuration.locales[0].toLanguageTag()
            val list = compose.shownList()
            list.scrollToTop()
            problems += problemsAt("$tag top", upperHalf = true)
            list.scrollToEnd()
            problems += problemsAt("$tag end", upperHalf = false)
        }
        assertEquals("cut off", "", problems.joinToString("\n"))
    }

    private fun problemsAt(
        position: String,
        upperHalf: Boolean,
    ): List<String> {
        compose.waitForIdle()
        val problems = mutableListOf<String>()
        compose.onAllNodes(SemanticsMatcher.keyIsDefined(SemanticsActions.GetTextLayoutResult), useUnmergedTree = true)
            .fetchSemanticsNodes()
            .forEach { node ->
                val layouts = mutableListOf<TextLayoutResult>()
                compose.runOnUiThread { node.config.getOrNull(SemanticsActions.GetTextLayoutResult)?.action?.invoke(layouts) }
                layouts.forEach { layout ->
                    val text = layout.layoutInput.text.text
                    if (layout.hasVisualOverflow) problems += "$position: \"$text\" is cut short"
                    (1 until layout.lineCount).map(layout::getLineStart).filter { splitsAWord(text, it) }.forEach {
                        problems += "$position: \"${text.take(it)}|${text.drop(it)}\" is split"
                    }
                }
            }
        val past = pixelsPastTheEdge(upperHalf)
        if (past > 0) problems += "$position: $past pixels past the edge"
        return problems
    }

    /** Whether a line of [text] starting at [index] splits a word where nothing allows a hyphen; Chinese breaks anywhere. */
    private fun splitsAWord(
        text: String,
        index: Int,
    ): Boolean =
        text[index - 1].isLetter() && !text[index].isWhitespace() && !Character.isIdeographic(text[index].code) &&
            !Character.isIdeographic(text[index - 1].code)

    /** How many lit pixels of the screen's upper or lower half lie outside the round display. */
    private fun pixelsPastTheEdge(upperHalf: Boolean): Int {
        val size = compose.onRoot().fetchSemanticsNode().size
        val bitmap = Bitmap.createBitmap(size.width, size.height, Bitmap.Config.ARGB_8888)
        compose.runOnUiThread { compose.activity.window.decorView.draw(Canvas(bitmap)) }
        val radius = size.width / 2f
        val rows = if (upperHalf) 0 until size.height / 2 else size.height / 2 until size.height
        val pixels = IntArray(size.width * size.height)
        bitmap.getPixels(pixels, 0, size.width, 0, 0, size.width, size.height)
        return rows.sumOf { y ->
            (0 until size.width).count { x ->
                // One pixel of slack for the antialiased edge of the EdgeButton.
                hypot(x + 0.5f - radius, y + 0.5f - radius) > radius + 1 && isLit(pixels[y * size.width + x])
            }
        }
    }

    private fun isLit(pixel: Int): Boolean = maxOf(Color.red(pixel), Color.green(pixel), Color.blue(pixel)) > 40

    /** The activity types with the longest name and with the longest words in the language of [resources]. */
    private fun longestTypes(resources: Resources): List<WatchActivityType> {
        val name = { type: WatchActivityType -> resources.getString(type.label) }
        val longestName = WatchActivityType.entries.maxBy { name(it).length }
        val longestWords =
            WatchActivityType.entries.sortedByDescending { type -> name(type).split(' ', '-').maxOf { it.length } }
        return (listOf(longestName) + longestWords).distinct().take(WatchFavoriteActivityTypes.COUNT)
    }

    private fun showStart(waitingCount: Int = 0) =
        show { StartScreen(true, waitingWorkouts(waitingCount), 5, longestTypes(it), onStart = {}, onCycleCountdown = {}, onDelete = {}) }

    private fun click(text: String) {
        compose.shownList().performScrollToNode(hasText(text))
        compose.onNode(hasText(text)).performClick()
    }

    /** Shows a workout of the activity at [type] in [longestTypes]. */
    private fun showActive(
        type: Int = 0,
        change: (WorkoutUiState) -> WorkoutUiState = { it },
    ) {
        val now = System.currentTimeMillis()
        show { resources ->
            val activityType = longestTypes(resources)[type]
            val state =
                WorkoutUiState(
                    phase = WorkoutPhase.Active(paused = false),
                    activityType = activityType,
                    recording =
                        WatchRecording("s", activityType, now - 12_000_000)
                            .copy(laps = listOf(LapMarkData("2027-01-15T09:02:05.000Z", 3_725, 10_400.0))),
                    distanceMeters = 123_450.0,
                    heartRateBpm = 188,
                    caloriesKilocalories = 3_187.0,
                    locationStatus = SensorStatus.ACQUIRING,
                )
            ActiveScreen(change(state), AmbientState(), onPause = {}, onResume = {}, onLap = {}, onEnd = {})
        }
    }

    @Test
    fun theStartScreen() {
        showStart()
        assertNothingIsCutOff()
    }

    @Test
    fun theStartScreenWithAWaitingWorkout() {
        showStart(waitingCount = 12)
        assertNothingIsCutOff()
    }

    @Test
    fun theStartScreenWithLocationBlocked() {
        showStart()
        click(languages.first().getString(longestTypes(languages.first()).first().label))
        val request = shadowOf(compose.activity).lastRequestedPermission
        compose.runOnUiThread {
            compose.activity.onRequestPermissionsResult(
                request.requestCode,
                request.requestedPermissions,
                IntArray(request.requestedPermissions.size) { PackageManager.PERMISSION_DENIED },
            )
        }
        compose.shownList().performScrollToNode(hasText(languages.first().getString(R.string.open_settings)))
        assertNothingIsCutOff()
    }

    @Test
    fun theListOfEveryActivity() {
        showStart()
        click(languages.first().getString(R.string.more_activities))
        compose.shownList().performScrollToNode(hasText(languages.first().getString(R.string.activity_group_running)))
        assertNothingIsCutOff()
    }

    @Test
    fun theWaitingWorkouts() {
        showStart(waitingCount = 12)
        click(languages.first().getString(R.string.waiting_for_phone, 12))
        assertNothingIsCutOff()
    }

    @Test
    fun theQuestionBeforeDeletingAWaitingWorkout() {
        showStart(waitingCount = 1)
        click(languages.first().getString(R.string.waiting_for_phone, 1))
        click(compose.activity.queuedTime(waitingWorkouts(1).first()))
        assertNothingIsCutOff()
    }

    @Test
    fun theCountdown() {
        val endsAt = System.currentTimeMillis() + 10_000_000
        show {
            val state = WorkoutUiState(activityType = longestTypes(it)[1], missingMetrics = setOf(WorkoutMetric.SPEED))
            CountdownScreen(state, AmbientState(), endsAt, onCancel = {}, onStartNow = {})
        }
        assertNothingIsCutOff()
    }

    @Test
    fun theMetricsPage() {
        showActive()
        assertNothingIsCutOff()
    }

    @Test
    fun theMetricsPageWithALongNote() {
        showActive(type = 1) { it.copy(missingMetrics = setOf(WorkoutMetric.SPEED)) }
        assertNothingIsCutOff()
    }

    @Test
    fun theMetricsPageWithoutAutoPause() {
        showActive(type = 1) {
            it.copy(recording = it.recording!!.copy(autoPauseUnavailable = true), locationStatus = SensorStatus.AVAILABLE)
        }
        assertNothingIsCutOff()
    }

    @Test
    fun theControlsPage() {
        showActive()
        compose.onRoot().performTouchInput { swipeRight() }
        assertNothingIsCutOff()
    }

    @Test
    fun theLapsPage() {
        showActive()
        compose.onRoot().performTouchInput { swipeLeft() }
        assertNothingIsCutOff()
    }

    @Test
    fun theLapCard() {
        showActive { it.copy(card = WorkoutCard.Lap(WatchLap(12, 3_725, 10_400.0))) }
        assertNothingIsCutOff()
    }

    @Test
    fun theSplitCard() {
        showActive { it.copy(card = WorkoutCard.Split(WatchSplitAlert.Time(12, 10_400.0))) }
        assertNothingIsCutOff()
    }

    @Test
    fun theEndConfirmation() {
        show { ConfirmScreen(it.getString(R.string.end_confirm), it.getString(R.string.end_workout), {}, {}) }
        assertNothingIsCutOff()
    }

    @Test
    fun theTakeoverConfirmation() {
        show { ConfirmScreen(it.getString(R.string.takeover_confirm), it.getString(R.string.takeover_start), {}, {}) }
        assertNothingIsCutOff()
    }

    @Test
    fun theMessage() {
        show { MessageScreen(it.getString(R.string.restore_failed)) {} }
        assertNothingIsCutOff()
    }

    @Test
    fun theMessageOfAWorkoutAnotherAppEnded() {
        show { MessageScreen(it.getString(R.string.workout_ended_by_other_app)) {} }
        assertNothingIsCutOff()
    }

    @Test
    fun theMessageOfAWorkoutThatLostAPermission() {
        show { MessageScreen(it.getString(R.string.workout_ended_permission_lost)) {} }
        assertNothingIsCutOff()
    }

    @Test
    fun theMessageOfAWorkoutPausedForTooLong() {
        show { MessageScreen(it.getString(R.string.workout_ended_paused_too_long)) {} }
        assertNothingIsCutOff()
    }

    private fun showSummary(hasRoute: Boolean) {
        val laps = (10..12).map { WatchLap(it, 3_725, 10_400.0) }
        show {
            val summary =
                WorkoutSummary(WatchActivityType.RUN, 0, 12_345_000, 123_450.0, hasRoute, caloriesKilocalories = 3_312.0, laps = laps)
            SummaryScreen(summary) {}
        }
    }

    @Test
    fun theSummary() {
        showSummary(hasRoute = true)
        assertNothingIsCutOff()
    }

    @Test
    fun theSummaryWithoutARoute() {
        showSummary(hasRoute = false)
        assertNothingIsCutOff()
    }
}

/** The same on a larger round display, where the lines break elsewhere. */
@Config(qualifiers = "w227dp-h227dp-small-notlong-round-watch-xhdpi-keyshidden-nonav")
class LargeRoundScreenEdgeTest : RoundScreenEdgeTest()

/** The same at the largest font size a watch offers. */
@Config(fontScale = 1.24f)
class LargeTextRoundScreenEdgeTest : RoundScreenEdgeTest()
