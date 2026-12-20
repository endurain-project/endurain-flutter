package com.endurain.endurain.wear

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalResources
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.wear.compose.foundation.lazy.TransformingLazyColumn
import androidx.wear.compose.foundation.lazy.TransformingLazyColumnItemScope
import androidx.wear.compose.foundation.lazy.TransformingLazyColumnScope
import androidx.wear.compose.foundation.lazy.rememberTransformingLazyColumnState
import androidx.wear.compose.material3.Button
import androidx.wear.compose.material3.ButtonDefaults
import androidx.wear.compose.material3.EdgeButton
import androidx.wear.compose.material3.MaterialTheme
import androidx.wear.compose.material3.ScreenScaffold
import androidx.wear.compose.material3.SurfaceTransformation
import androidx.wear.compose.material3.Text
import androidx.wear.compose.material3.lazy.TransformationSpec
import androidx.wear.compose.material3.lazy.rememberTransformationSpec
import androidx.wear.compose.material3.lazy.transformedHeight
import com.endurain.endurain.watchlink.WatchActivityType
import com.endurain.endurain.watchlink.WatchActivityTypeGroup

// Pieces shared by the workout screens.

/**
 * A question with a confirming button and, in the [EdgeButton] at the
 * bottom of the screen, a cancelling one: the safe choice is the easiest
 * to reach, and the confirming label of any length fits the list.
 */
@Composable
internal fun ConfirmScreen(
    message: String,
    confirmLabel: String,
    onConfirm: () -> Unit,
    onCancel: () -> Unit,
) {
    ScrollingScreen(edgeButton = { CancelEdgeButton(onCancel) }) { spec ->
        item { Text(message, textAlign = TextAlign.Center, modifier = Modifier.transformedListItem(this, spec)) }
        item {
            Button(
                onClick = onConfirm,
                modifier = Modifier.fillMaxWidth().transformedHeight(this, spec),
                transformation = SurfaceTransformation(spec),
                label = { Text(confirmLabel) },
            )
        }
    }
}

@Composable
internal fun MessageScreen(
    message: String,
    onDismiss: () -> Unit,
) {
    ScrollingScreen(
        edgeButton = { EdgeButton(onClick = onDismiss) { Text(stringResource(android.R.string.ok)) } },
    ) { spec ->
        item { Text(message, textAlign = TextAlign.Center, modifier = Modifier.transformedListItem(this, spec)) }
    }
}

/** The [EdgeButton] that cancels a question or the start countdown. */
@Composable
internal fun CancelEdgeButton(onCancel: () -> Unit) {
    EdgeButton(onClick = onCancel, colors = ButtonDefaults.filledTonalButtonColors()) {
        Text(stringResource(R.string.cancel))
    }
}

/**
 * A workout screen as a scrolling list in a [ScreenScaffold], so its
 * content never runs past the edges of a round display: the scaffold's
 * padding keeps it inside the screen, and what does not fit scrolls, with
 * the crown too. Content shorter than the screen sits in the middle. The
 * screen's last action goes in [edgeButton], which follows the curve of
 * the screen's bottom edge, where a full-width button would be clipped.
 */
@Composable
internal fun ScrollingScreen(
    edgeButton: (@Composable BoxScope.() -> Unit)? = null,
    content: TransformingLazyColumnScope.(TransformationSpec) -> Unit,
) {
    val listState = rememberTransformingLazyColumnState()
    val transformationSpec = rememberTransformationSpec()
    val list: @Composable BoxScope.(PaddingValues) -> Unit = { contentPadding ->
        TransformingLazyColumn(
            state = listState,
            contentPadding = contentPadding,
            verticalArrangement = Arrangement.spacedBy(4.dp, Alignment.CenterVertically),
            modifier = Modifier.fillMaxSize(),
        ) { content(transformationSpec) }
    }
    if (edgeButton != null) {
        ScreenScaffold(scrollState = listState, edgeButton = edgeButton, content = list)
    } else {
        ScreenScaffold(scrollState = listState, content = list)
    }
}

/**
 * [transformedHeight] for a list item that is not a Material surface, such
 * as a line of text: near the screen's edge the list shrinks the item's
 * slot, and this scales and fades the item with it, as a
 * [SurfaceTransformation] does for a button, so it does not crowd the next.
 */
internal fun Modifier.transformedListItem(
    scope: TransformingLazyColumnItemScope,
    spec: TransformationSpec,
): Modifier =
    transformedHeight(scope, spec).graphicsLayer {
        with(scope) {
            with(spec) {
                applyContainerTransformation(scrollProgress)
                applyContentTransformation(scrollProgress)
            }
        }
    }

@Composable
internal fun FootnoteText(
    text: String,
    modifier: Modifier = Modifier,
    maxLines: Int = Int.MAX_VALUE,
) {
    Text(
        text,
        style = MaterialTheme.typography.labelSmall,
        color = MaterialTheme.colorScheme.onSurfaceVariant,
        textAlign = TextAlign.Center,
        maxLines = maxLines,
        overflow = TextOverflow.Ellipsis,
        modifier = modifier.fillMaxWidth(),
    )
}

/** [WorkoutFormat.distance] with its localized unit, such as "1.50 km". */
@Composable
internal fun distanceText(meters: Double?): String = LocalResources.current.distanceText(meters, imperialUnits())

/** Whether the screens show miles ([Context.imperialUnits]). */
@Composable
internal fun imperialUnits(): Boolean = LocalContext.current.imperialUnits()

internal val WatchActivityType.label: Int
    get() =
        when (this) {
            WatchActivityType.RUN -> R.string.activity_run
            WatchActivityType.TRAIL_RUN -> R.string.activity_trail_run
            WatchActivityType.TRACK_RUN -> R.string.activity_track_run
            WatchActivityType.RIDE -> R.string.activity_ride
            WatchActivityType.GRAVEL_RIDE -> R.string.activity_gravel_ride
            WatchActivityType.MTB_RIDE -> R.string.activity_mtb_ride
            WatchActivityType.COMMUTING_RIDE -> R.string.activity_commuting_ride
            WatchActivityType.EBIKE_RIDE -> R.string.activity_ebike_ride
            WatchActivityType.EBIKE_MOUNTAIN_RIDE -> R.string.activity_ebike_mountain_ride
            WatchActivityType.WALK -> R.string.activity_walk
            WatchActivityType.HIKE -> R.string.activity_hike
            WatchActivityType.SNOW_SHOEING -> R.string.activity_snow_shoeing
            WatchActivityType.SAILING -> R.string.activity_sailing
            WatchActivityType.ROWING -> R.string.activity_rowing
            WatchActivityType.KAYAKING -> R.string.activity_kayaking
            WatchActivityType.STAND_UP_PADDLING -> R.string.activity_stand_up_paddling
            WatchActivityType.SURF -> R.string.activity_surf
            WatchActivityType.WINDSURF -> R.string.activity_windsurf
            WatchActivityType.OPEN_WATER_SWIMMING -> R.string.activity_open_water_swimming
            WatchActivityType.ALPINE_SKI -> R.string.activity_alpine_ski
            WatchActivityType.NORDIC_SKI -> R.string.activity_nordic_ski
            WatchActivityType.SNOWBOARD -> R.string.activity_snowboard
            WatchActivityType.ICE_SKATE -> R.string.activity_ice_skate
            WatchActivityType.INLINE_SKATING -> R.string.activity_inline_skating
            WatchActivityType.OTHER -> R.string.activity_other
        }

/**
 * The header of [WatchActivityTypeGroup] in the list of every activity; the
 * other types are headed with the Other activity's name, as on the phone.
 */
internal val WatchActivityTypeGroup.label: Int
    get() =
        when (this) {
            WatchActivityTypeGroup.RUNNING -> R.string.activity_group_running
            WatchActivityTypeGroup.CYCLING -> R.string.activity_group_cycling
            WatchActivityTypeGroup.WALKING -> R.string.activity_group_walking
            WatchActivityTypeGroup.WATER -> R.string.activity_group_water
            WatchActivityTypeGroup.WINTER -> R.string.activity_group_winter
            WatchActivityTypeGroup.OTHER -> R.string.activity_other
        }
