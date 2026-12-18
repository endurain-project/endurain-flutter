package com.endurain.endurain.wear

import androidx.annotation.StringRes
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableLongStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalResources
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.wear.compose.foundation.pager.HorizontalPager
import androidx.wear.compose.foundation.pager.rememberPagerState
import androidx.wear.compose.foundation.rotary.RotaryScrollableDefaults
import androidx.wear.compose.material3.Button
import androidx.wear.compose.material3.ButtonDefaults
import androidx.wear.compose.material3.HorizontalPagerScaffold
import androidx.wear.compose.material3.MaterialTheme
import androidx.wear.compose.material3.ScreenScaffold
import androidx.wear.compose.material3.Text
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
    if (ambient.isAmbient) {
        // Only the elapsed time, dimmed: Health Services batches the other
        // metrics in ambient mode, so they could be stale, and there are no
        // buttons to press with the screen off.
        ScreenScaffold { contentPadding -> MetricsPage(state, ambient, paused, ending, contentPadding) }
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
    state.card?.let { card ->
        ScreenScaffold { contentPadding -> CardPage(card, contentPadding) }
        return
    }
    val pagerState = rememberPagerState(initialPage = 1, pageCount = { 2 })
    LaunchedEffect(paused) {
        if (!paused) pagerState.animateScrollToPage(1)
    }
    // The scaffold adds the page indicator that shows there is a second page.
    HorizontalPagerScaffold(pagerState = pagerState) {
        HorizontalPager(
            state = pagerState,
            modifier = Modifier.fillMaxSize(),
            // A horizontal pager has no rotary input by default: let the crown
            // or bezel turn the pages, one per notch.
            rotaryScrollableBehavior = RotaryScrollableDefaults.snapBehavior(pagerState),
        ) { page ->
            ScreenScaffold { contentPadding ->
                if (page == 0) {
                    CenteredColumn(contentPadding) {
                        Button(
                            onClick = if (paused) onResume else onPause,
                            enabled = !ending,
                            modifier = Modifier.fillMaxWidth(),
                            label = { Text(stringResource(if (paused) R.string.resume else R.string.pause)) },
                        )
                        Button(
                            onClick = onLap,
                            enabled = state.isRunning,
                            colors = ButtonDefaults.filledTonalButtonColors(),
                            modifier = Modifier.fillMaxWidth(),
                            label = { Text(stringResource(R.string.lap)) },
                        )
                        Button(
                            onClick = { confirmingEnd = true },
                            enabled = !ending,
                            colors = ButtonDefaults.filledTonalButtonColors(),
                            modifier = Modifier.fillMaxWidth(),
                            label = { Text(stringResource(R.string.end)) },
                        )
                    }
                } else {
                    MetricsPage(state, ambient, paused, ending, contentPadding)
                }
            }
        }
    }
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
    contentPadding: PaddingValues,
) {
    var now by remember { mutableLongStateOf(System.currentTimeMillis()) }
    // Ambient mode refreshes once per system update instead of every second.
    LaunchedEffect(ambient) {
        now = System.currentTimeMillis()
        while (!ambient.isAmbient) {
            delay(1_000)
            now = System.currentTimeMillis()
        }
    }
    val elapsed = WorkoutFormat.duration(state.recording?.elapsedMillis(now) ?: 0)
    val resources = LocalResources.current
    val imperial = imperialUnits()
    CenteredColumn(contentPadding, Arrangement.Center) {
        state.activityType?.let {
            Text(
                stringResource(it.label),
                style = MaterialTheme.typography.labelSmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
        }
        MetricLine(
            MetricText(elapsed, elapsed),
            style = MaterialTheme.typography.numeralSmall,
            color =
                when {
                    ambient.isAmbient -> MaterialTheme.colorScheme.onSurfaceVariant
                    paused -> MaterialTheme.colorScheme.tertiary
                    else -> MaterialTheme.colorScheme.primary
                },
        )
        // Ambient mode shows the elapsed time only: the other metrics Health
        // Services batches there could be stale.
        if (ambient.isAmbient) return@CenteredColumn
        val missing = state.missingMetrics
        if (WorkoutMetric.SPEED !in missing) {
            state.activityType?.let { MetricLine(resources.paceOrSpeedMetric(it, shownSpeed(state), imperial)) }
        }
        if (WorkoutMetric.HEART_RATE !in missing) {
            val bpm = state.heartRateBpm
            MetricLine(
                resources.heartRateMetric(bpm),
                description =
                    if (bpm != null) {
                        stringResource(R.string.heart_rate_description, bpm)
                    } else {
                        stringResource(R.string.hr_unavailable)
                    },
            )
        }
        if (WorkoutMetric.DISTANCE !in missing) MetricLine(resources.distanceMetric(state.distanceMeters, imperial))
        if (WorkoutMetric.CALORIES !in missing) MetricLine(resources.caloriesMetric(state.caloriesKilocalories))
        workoutNote(state, ending)?.let { FootnoteText(stringResource(it), maxLines = 1) }
    }
}

/** The card [card] shows: a split just closed or a lap just marked. */
@Composable
private fun CardPage(
    card: WorkoutCard,
    contentPadding: PaddingValues,
) {
    when (card) {
        is WorkoutCard.Split -> SplitCard(card.alert, contentPadding)
        is WorkoutCard.Lap -> LapCard(card, contentPadding)
    }
}

/**
 * The split just closed: its number, and the moving time a distance split
 * took or the distance a time split covered.
 */
@Composable
private fun SplitCard(
    alert: WatchSplitAlert,
    contentPadding: PaddingValues,
) {
    val value =
        when (alert) {
            is WatchSplitAlert.Distance -> WorkoutFormat.duration(alert.splitSeconds.roundToLong() * 1000)
            is WatchSplitAlert.Time -> distanceText(alert.splitMeters)
        }
    CardLayout(stringResource(R.string.split_title, alert.splitIndex), listOf(value), contentPadding)
}

/** The lap just marked: its number, its moving time and, when the watch measured one, its distance. */
@Composable
private fun LapCard(
    lap: WorkoutCard.Lap,
    contentPadding: PaddingValues,
) {
    val values = listOfNotNull(WorkoutFormat.duration(lap.seconds * 1000L), lap.meters?.let { distanceText(it) })
    CardLayout(stringResource(R.string.lap_title, lap.number), values, contentPadding)
}

/** The layout of the cards: a [title] over its [values], one line each. */
@Composable
private fun CardLayout(
    title: String,
    values: List<String>,
    contentPadding: PaddingValues,
) {
    CenteredColumn(contentPadding, Arrangement.Center) {
        Text(title, style = MaterialTheme.typography.titleMedium, color = MaterialTheme.colorScheme.primary)
        values.forEach { Text(it, style = MaterialTheme.typography.numeralSmall, maxLines = 1) }
    }
}

/**
 * One metric on a single line: the number in [style], with tabular figures
 * so it does not shift as it changes, and the unit around it smaller.
 */
@Composable
private fun MetricLine(
    metric: MetricText,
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
        modifier = if (description != null) Modifier.semantics { contentDescription = description } else Modifier,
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
