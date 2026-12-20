package com.endurain.endurain.wear

import androidx.annotation.StringRes
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableLongStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalResources
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.CustomAccessibilityAction
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.customActions
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.unit.dp
import androidx.wear.compose.foundation.pager.HorizontalPager
import androidx.wear.compose.foundation.pager.rememberPagerState
import androidx.wear.compose.material3.Button
import androidx.wear.compose.material3.ButtonDefaults
import androidx.wear.compose.material3.HorizontalPagerScaffold
import androidx.wear.compose.material3.MaterialTheme
import androidx.wear.compose.material3.SurfaceTransformation
import androidx.wear.compose.material3.Text
import androidx.wear.compose.material3.lazy.transformedHeight
import com.endurain.endurain.watchlink.WatchSplitAlert
import kotlinx.coroutines.delay
import kotlin.math.roundToLong

@Composable
internal fun ActiveScreen(
    state: WorkoutUiState,
    ambient: AmbientState,
    onPause: () -> Unit,
    onResume: () -> Unit,
    onLap: () -> Unit,
    onEnd: () -> Unit,
) {
    val paused = (state.phase as? WorkoutPhase.Active)?.paused == true
    val ending = state.phase == WorkoutPhase.Ending
    var confirmingEnd by remember { mutableStateOf(false) }
    // Kept across the end confirmation, so cancelling returns to the controls.
    val pagerState = rememberPagerState(initialPage = METRICS_PAGE, pageCount = { PAGE_COUNT })
    // Whether the pager last showed the workout paused, so it turns to the
    // metrics on a resume only, not each time it shows again.
    var pagerPaused by remember { mutableStateOf(paused) }
    if (ambient.isAmbient) {
        // Only the elapsed time, dimmed: Health Services batches the other
        // metrics in ambient mode, so they could be stale, and there are no
        // buttons to press with the screen off.
        MetricsPage(state, ambient, paused, ending)
        return
    }
    if (confirmingEnd) {
        ConfirmScreen(
            message = stringResource(R.string.end_confirm),
            confirmLabel = stringResource(R.string.end_workout),
            onConfirm = {
                confirmingEnd = false
                onEnd()
            },
            onCancel = { confirmingEnd = false },
        )
        return
    }
    LaunchedEffect(paused) {
        val resumed = pagerPaused && !paused
        pagerPaused = paused
        if (resumed && pagerState.currentPage == CONTROLS_PAGE) pagerState.animateScrollToPage(METRICS_PAGE)
    }
    // The scaffold adds the page indicator that shows there are other pages.
    // A swipe turns the pages; the crown or bezel scrolls the page shown,
    // which is a list so it fits a small round screen.
    HorizontalPagerScaffold(pagerState = pagerState) {
        HorizontalPager(state = pagerState, modifier = Modifier.fillMaxSize()) { page ->
            when (page) {
                CONTROLS_PAGE ->
                    ControlsPage(
                        state = state,
                        paused = paused,
                        ending = ending,
                        onPause = onPause,
                        onResume = onResume,
                        onLap = onLap,
                        onEnd = { confirmingEnd = true },
                    )
                METRICS_PAGE ->
                    LapOnDoubleTap(state.isRunning, onLap) {
                        val card = state.card
                        if (card != null) {
                            CardPage(card)
                        } else {
                            MetricsPage(state, ambient, paused, ending)
                        }
                    }
                else -> LapOnDoubleTap(state.isRunning, onLap) { LapsPage(state, ambient) }
            }
        }
    }
}

private const val CONTROLS_PAGE = 0
private const val METRICS_PAGE = 1
private const val PAGE_COUNT = 3

/**
 * Lap on a row of its own above Pause and End, so a press meant for one
 * does not land on another; End asks first.
 */
@Composable
private fun ControlsPage(
    state: WorkoutUiState,
    paused: Boolean,
    ending: Boolean,
    onPause: () -> Unit,
    onResume: () -> Unit,
    onLap: () -> Unit,
    onEnd: () -> Unit,
) {
    ScrollingScreen { spec ->
        item {
            Button(
                onClick = onLap,
                enabled = state.isRunning,
                modifier = Modifier.fillMaxWidth().transformedHeight(this, spec),
                transformation = SurfaceTransformation(spec),
                label = { Text(stringResource(R.string.lap)) },
            )
        }
        item {
            Row(
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                modifier = Modifier.transformedHeight(this, spec),
            ) {
                Button(
                    onClick = if (paused) onResume else onPause,
                    enabled = !ending,
                    colors = ButtonDefaults.filledTonalButtonColors(),
                    modifier = Modifier.weight(1f),
                    label = { Text(stringResource(if (paused) R.string.resume else R.string.pause)) },
                )
                Button(
                    onClick = onEnd,
                    enabled = !ending,
                    colors = ButtonDefaults.filledTonalButtonColors(),
                    modifier = Modifier.weight(1f),
                    label = { Text(stringResource(R.string.end)) },
                )
            }
        }
    }
}

/**
 * [content] that marks a lap on a double tap while [enabled], the workout
 * running, as the Apple Watch's Workout app marks a segment; TalkBack offers
 * it as an action instead.
 */
@Composable
private fun LapOnDoubleTap(
    enabled: Boolean,
    onLap: () -> Unit,
    content: @Composable () -> Unit,
) {
    val label = stringResource(R.string.mark_lap)
    val lap by rememberUpdatedState(onLap)
    val modifier =
        if (enabled) {
            Modifier
                .pointerInput(Unit) { detectTapGestures(onDoubleTap = { lap() }) }
                .semantics {
                    customActions =
                        listOf(
                            CustomAccessibilityAction(label) {
                                lap()
                                true
                            },
                        )
                }
        } else {
            Modifier
        }
    Box(Modifier.fillMaxSize().then(modifier)) { content() }
}

/** The wall clock, ticking every second, or once per update in ambient mode. */
@Composable
private fun rememberNow(ambient: AmbientState): Long {
    var now by remember { mutableLongStateOf(System.currentTimeMillis()) }
    LaunchedEffect(ambient) {
        now = System.currentTimeMillis()
        while (!ambient.isAmbient) {
            delay(1_000)
            now = System.currentTimeMillis()
        }
    }
    return now
}

/**
 * Five large lines, in the order the built-in workout apps use: elapsed
 * time, pace or speed, heart rate, distance, calories; then at most one note.
 */
@Composable
private fun MetricsPage(
    state: WorkoutUiState,
    ambient: AmbientState,
    paused: Boolean,
    ending: Boolean,
) {
    val now = rememberNow(ambient)
    val elapsed = WorkoutFormat.duration(state.recording?.elapsedMillis(now) ?: 0)
    val resources = LocalResources.current
    val imperial = imperialUnits()
    ScrollingScreen { spec ->
        state.activityType?.let {
            item {
                Text(
                    stringResource(it.label),
                    style = MaterialTheme.typography.labelSmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    modifier = Modifier.transformedHeight(this, spec),
                )
            }
        }
        item {
            MetricLine(
                MetricText(elapsed, elapsed),
                Modifier.transformedHeight(this, spec),
                style = MaterialTheme.typography.numeralSmall,
                color =
                    when {
                        ambient.isAmbient -> MaterialTheme.colorScheme.onSurfaceVariant
                        paused -> MaterialTheme.colorScheme.tertiary
                        else -> MaterialTheme.colorScheme.primary
                    },
            )
        }
        // Ambient mode shows the elapsed time only: the other metrics Health
        // Services batches there could be stale.
        if (ambient.isAmbient) return@ScrollingScreen
        val missing = state.missingMetrics
        if (WorkoutMetric.SPEED !in missing) {
            state.activityType?.let { type ->
                item {
                    MetricLine(
                        resources.paceOrSpeedMetric(type, shownSpeed(state), imperial),
                        Modifier.transformedHeight(this, spec),
                    )
                }
            }
        }
        if (WorkoutMetric.HEART_RATE !in missing) {
            val bpm = state.heartRateBpm
            item {
                MetricLine(
                    resources.heartRateMetric(bpm),
                    Modifier.transformedHeight(this, spec),
                    description =
                        if (bpm != null) {
                            stringResource(R.string.heart_rate_description, bpm)
                        } else {
                            stringResource(R.string.hr_unavailable)
                        },
                )
            }
        }
        if (WorkoutMetric.DISTANCE !in missing) {
            item { MetricLine(resources.distanceMetric(state.distanceMeters, imperial), Modifier.transformedHeight(this, spec)) }
        }
        if (WorkoutMetric.CALORIES !in missing) {
            item { MetricLine(resources.caloriesMetric(state.caloriesKilocalories), Modifier.transformedHeight(this, spec)) }
        }
        workoutNote(state, ending)?.let {
            item { FootnoteText(stringResource(it), Modifier.transformedHeight(this, spec)) }
        }
    }
}

/**
 * The running lap, as on the Apple Watch's Laps page: its number, moving
 * time and, when the watch measured its distance, the distance and average
 * pace or speed; then the time of the lap before it.
 */
@Composable
private fun LapsPage(
    state: WorkoutUiState,
    ambient: AmbientState,
) {
    val now = rememberNow(ambient)
    val recording = state.recording ?: return
    val end = LapEnd((recording.elapsedMillis(now) / 1000).toInt(), state.distanceMeters)
    val laps = watchLaps(recording.laps, end)
    val lap = laps.last()
    val resources = LocalResources.current
    val imperial = imperialUnits()
    ScrollingScreen { spec ->
        item {
            Text(
                stringResource(R.string.lap_title, lap.number),
                style = MaterialTheme.typography.titleMedium,
                color = MaterialTheme.colorScheme.primary,
                modifier = Modifier.transformedHeight(this, spec),
            )
        }
        val time = WorkoutFormat.duration(lap.seconds * 1000L)
        item {
            MetricLine(
                MetricText(time, time),
                Modifier.transformedHeight(this, spec),
                style = MaterialTheme.typography.numeralSmall,
            )
        }
        lap.meters?.let { meters ->
            state.activityType?.let { type ->
                val speed = if (lap.seconds > 0) meters / lap.seconds else null
                item { MetricLine(resources.paceOrSpeedMetric(type, speed, imperial), Modifier.transformedHeight(this, spec)) }
            }
            item { MetricLine(resources.distanceMetric(meters, imperial), Modifier.transformedHeight(this, spec)) }
        }
        laps.getOrNull(laps.size - 2)?.let {
            item {
                FootnoteText(
                    stringResource(R.string.last_lap, WorkoutFormat.duration(it.seconds * 1000L)),
                    Modifier.transformedHeight(this, spec),
                )
            }
        }
    }
}

/** The card [card] shows: a split just closed or a lap just marked. */
@Composable
private fun CardPage(card: WorkoutCard) {
    when (card) {
        is WorkoutCard.Split -> SplitCard(card.alert)
        is WorkoutCard.Lap -> LapCard(card)
    }
}

/**
 * The split just closed: its number, and the moving time a distance split
 * took or the distance a time split covered.
 */
@Composable
private fun SplitCard(alert: WatchSplitAlert) {
    val value =
        when (alert) {
            is WatchSplitAlert.Distance -> WorkoutFormat.duration(alert.splitSeconds.roundToLong() * 1000)
            is WatchSplitAlert.Time -> distanceText(alert.splitMeters)
        }
    CardLayout(stringResource(R.string.split_title, alert.splitIndex), listOf(value))
}

/** The lap just marked: its number, its moving time and, when the watch measured one, its distance. */
@Composable
private fun LapCard(card: WorkoutCard.Lap) {
    val lap = card.lap
    val values = listOfNotNull(WorkoutFormat.duration(lap.seconds * 1000L), lap.meters?.let { distanceText(it) })
    CardLayout(stringResource(R.string.lap_title, lap.number), values)
}

/** The layout of the cards: a [title] over its [values], one line each. */
@Composable
private fun CardLayout(
    title: String,
    values: List<String>,
) {
    ScrollingScreen { spec ->
        item {
            Text(
                title,
                style = MaterialTheme.typography.titleMedium,
                color = MaterialTheme.colorScheme.primary,
                modifier = Modifier.transformedHeight(this, spec),
            )
        }
        values.forEach {
            item {
                Text(
                    it,
                    style = MaterialTheme.typography.numeralSmall,
                    maxLines = 1,
                    modifier = Modifier.transformedHeight(this, spec),
                )
            }
        }
    }
}

/**
 * One metric on a single line: the number in [style], with tabular figures
 * so it does not shift as it changes, and the unit around it smaller.
 */
@Composable
private fun MetricLine(
    metric: MetricText,
    modifier: Modifier,
    style: TextStyle = MaterialTheme.typography.numeralExtraSmall,
    color: Color = MaterialTheme.colorScheme.onSurface,
    description: String? = null,
) {
    val unit = SpanStyle(fontSize = MaterialTheme.typography.labelMedium.fontSize)
    val text =
        buildAnnotatedString {
            append(metric.text)
            val start = metric.text.indexOf(metric.value)
            if (start >= 0) {
                val end = start + metric.value.length
                if (start > 0) addStyle(unit, 0, start)
                if (end < metric.text.length) addStyle(unit, end, metric.text.length)
            }
        }
    Text(
        text,
        style = style,
        color = color,
        maxLines = 1,
        modifier = if (description != null) modifier.semantics { contentDescription = description } else modifier,
    )
}

private val WorkoutUiState.isRunning: Boolean
    get() = phase == WorkoutPhase.Active(paused = false)

/** The speed the pace or speed line shows: none unless the workout runs, since a paused one is not moving. */
internal fun shownSpeed(state: WorkoutUiState): Double? = if (state.isRunning) state.speedMetersPerSecond else null

/**
 * Whether distance and speed are left out for a missing activity-recognition
 * permission: the Apple Watch's "location off" note, as location itself is
 * required to start on Wear OS.
 */
private val WorkoutUiState.isRouteMetricMissing: Boolean
    get() = WorkoutMetric.DISTANCE in missingMetrics || WorkoutMetric.SPEED in missingMetrics

/**
 * The one note the metrics page has room for, the most pressing first, in
 * the Apple Watch app's order (`test/fixtures/watch_note_vectors.json`):
 * saving, an automatic pause, distance and speed left out for a missing
 * permission, then, only while the workout runs (the sensors stop while
 * paused, so their state says nothing then), the GPS signal, no heart rate
 * for a missing permission, and a heart-rate sensor that fails.
 */
@StringRes
internal fun workoutNote(
    state: WorkoutUiState,
    ending: Boolean,
): Int? =
    when {
        ending -> R.string.saving
        state.recording?.pausedAutomatically == true -> R.string.auto_paused
        state.isRouteMetricMissing -> R.string.distance_not_recorded
        !state.isRunning -> null
        state.locationStatus == SensorStatus.ACQUIRING -> R.string.gps_acquiring
        state.locationStatus == SensorStatus.UNAVAILABLE -> R.string.gps_lost
        WorkoutMetric.HEART_RATE in state.missingMetrics -> R.string.hr_not_recorded
        state.heartRateStatus == SensorStatus.UNAVAILABLE -> R.string.hr_unavailable
        else -> null
    }

/**
 * The note of the start countdown while GPS warms up, as on the Apple Watch
 * (`countdownNotes` in `test/fixtures/watch_note_vectors.json`): distance and
 * speed left out for a missing permission, then the GPS warm-up. No fix yet
 * is not a lost signal, since no workout runs.
 */
@StringRes
internal fun countdownNote(state: WorkoutUiState): Int? =
    when {
        state.isRouteMetricMissing -> R.string.distance_not_recorded
        state.locationStatus == SensorStatus.ACQUIRING -> R.string.gps_acquiring
        else -> null
    }
