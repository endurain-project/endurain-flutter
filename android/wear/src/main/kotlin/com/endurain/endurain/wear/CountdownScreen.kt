package com.endurain.endurain.wear

import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableLongStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.wear.compose.material3.Button
import androidx.wear.compose.material3.MaterialTheme
import androidx.wear.compose.material3.SurfaceTransformation
import androidx.wear.compose.material3.Text
import androidx.wear.compose.material3.lazy.transformedHeight
import kotlinx.coroutines.delay

@Composable
internal fun CountdownScreen(
    state: WorkoutUiState,
    ambient: AmbientState,
    endsAtMillis: Long,
    onCancel: () -> Unit,
    onStartNow: () -> Unit,
) {
    var now by remember { mutableLongStateOf(System.currentTimeMillis()) }
    // Ambient mode refreshes once per system update instead of every 200 ms.
    LaunchedEffect(endsAtMillis, ambient) {
        now = System.currentTimeMillis()
        while (!ambient.isAmbient) {
            delay(200)
            now = System.currentTimeMillis()
        }
    }
    val remaining = StartCountdown.remainingSeconds(endsAtMillis, now)
    val remainingDescription = stringResource(R.string.countdown_seconds_left, remaining)
    ScrollingScreen(edgeButton = { CancelEdgeButton(onCancel) }) { spec ->
        state.activityType?.let {
            item {
                OpeningText(stringResource(it.label), spec, style = MaterialTheme.typography.labelMedium)
            }
        }
        item {
            OpeningText(stringResource(R.string.countdown_starts_in), spec, style = MaterialTheme.typography.labelSmall)
        }
        item {
            Text(
                "$remaining",
                style = MaterialTheme.typography.displayLarge,
                modifier =
                    Modifier.transformedListItem(this, spec).semantics {
                        contentDescription = remainingDescription
                        liveRegion = LiveRegionMode.Polite
                    },
            )
        }
        countdownNote(state)?.let { item { FootnoteText(stringResource(it), spec) } }
        item {
            Button(
                onClick = onStartNow,
                modifier = Modifier.fillMaxWidth().transformedHeight(this, spec),
                transformation = SurfaceTransformation(spec),
                label = { ButtonLabel(stringResource(R.string.countdown_start_now)) },
            )
        }
    }
}
