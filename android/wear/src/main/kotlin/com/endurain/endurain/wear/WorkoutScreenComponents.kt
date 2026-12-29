package com.endurain.endurain.wear

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.platform.LocalConfiguration
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalResources
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.paneTitle
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.style.Hyphens
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.wear.compose.foundation.lazy.TransformingLazyColumn
import androidx.wear.compose.foundation.lazy.TransformingLazyColumnItemScope
import androidx.wear.compose.foundation.lazy.TransformingLazyColumnScope
import androidx.wear.compose.foundation.lazy.rememberTransformingLazyColumnState
import androidx.wear.compose.material3.Button
import androidx.wear.compose.material3.ButtonDefaults
import androidx.wear.compose.material3.EdgeButton
import androidx.wear.compose.material3.EdgeButtonDefaults
import androidx.wear.compose.material3.EdgeButtonSize
import androidx.wear.compose.material3.Icon
import androidx.wear.compose.material3.LocalTextStyle
import androidx.wear.compose.material3.MaterialTheme
import androidx.wear.compose.material3.ScreenScaffold
import androidx.wear.compose.material3.SurfaceTransformation
import androidx.wear.compose.material3.Text
import androidx.wear.compose.material3.TextDefaults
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
        item { MessageText(message, spec) }
        item {
            Button(
                onClick = onConfirm,
                modifier = Modifier.fillMaxWidth().transformedHeight(this, spec),
                transformation = SurfaceTransformation(spec),
                label = { ButtonLabel(confirmLabel) },
            )
        }
    }
}

/**
 * A [message] with a button to dismiss it. It takes the place of another
 * screen, often without the user doing anything, so it is a pane named by
 * the message: TalkBack reads that when the pane appears.
 */
@Composable
internal fun MessageScreen(
    message: String,
    onDismiss: () -> Unit,
) {
    Box(Modifier.semantics { paneTitle = message }) {
        ScrollingScreen(
            edgeButton = { EdgeButton(onClick = onDismiss) { ButtonLabel(stringResource(R.string.ok)) } },
        ) { spec ->
            item { MessageText(message, spec) }
        }
    }
}

/**
 * The [EdgeButton] that cancels a question or the start countdown. It shows
 * a cross, since not every translation of its name fits; TalkBack reads the
 * name.
 */
@Composable
internal fun CancelEdgeButton(onCancel: () -> Unit) {
    EdgeButton(onClick = onCancel, colors = ButtonDefaults.filledTonalButtonColors()) {
        Icon(
            painterResource(R.drawable.ic_cancel),
            contentDescription = stringResource(R.string.cancel),
            modifier = Modifier.size(EdgeButtonDefaults.iconSizeFor(EdgeButtonSize.Small)),
        )
    }
}

/**
 * The text of a button, with a word too long for its line hyphenated. The
 * button grows with it, past the three lines a Material label is cut at.
 */
@Composable
internal fun ButtonLabel(text: String) = Text(text, style = LocalTextStyle.current.hyphenated(), maxLines = Int.MAX_VALUE)

/**
 * Breaks a word too long for a line of its own where its translation marks
 * it with a soft hyphen or, for the languages Android knows, by its rules,
 * and with a hyphen rather than between any two letters.
 */
private fun TextStyle.hyphenated(): TextStyle = copy(hyphens = Hyphens.Auto)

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

/**
 * The short line a screen opens with, such as the activity's name. It rests
 * close to the top of the round display, so a long one wraps within the
 * narrow width there.
 */
@Composable
internal fun TransformingLazyColumnItemScope.OpeningText(
    text: String,
    spec: TransformationSpec,
    style: TextStyle,
    color: Color = Color.Unspecified,
) = CurveText(text, spec, style, color, top = TextDefaults.minimumTopListContentPadding, inset = NARROW_INSET)

/** A question or message of several lines at the top of a screen, low enough for lines of nearly the full width. */
@Composable
private fun TransformingLazyColumnItemScope.MessageText(
    text: String,
    spec: TransformationSpec,
) = CurveText(text, spec, LocalTextStyle.current, top = TextDefaults.minimumBottomListContentPadding, inset = WIDE_INSET)

/** A note, often the last item of a list, high enough there for lines of nearly the full width. */
@Composable
internal fun TransformingLazyColumnItemScope.FootnoteText(
    text: String,
    spec: TransformationSpec,
) = CurveText(
    text,
    spec,
    MaterialTheme.typography.labelSmall,
    MaterialTheme.colorScheme.onSurfaceVariant,
    bottom = TextDefaults.minimumBottomListContentPadding,
    inset = WIDE_INSET,
)

/**
 * Text that stays inside the curve of a round display as the first or last
 * item of its list: it then rests at least [top] or [bottom] from the
 * screen's edge, and wraps [inset], a fraction of the screen's width, short
 * of the list's padding on each side.
 */
@Composable
private fun TransformingLazyColumnItemScope.CurveText(
    text: String,
    spec: TransformationSpec,
    style: TextStyle,
    color: Color = Color.Unspecified,
    top: Dp = 0.dp,
    bottom: Dp = 0.dp,
    inset: Float,
) {
    Text(
        text,
        style = style.hyphenated(),
        color = color,
        textAlign = TextAlign.Center,
        modifier =
            Modifier
                .transformedListItem(this, spec)
                .minimumVerticalContentPadding(top = top, bottom = bottom)
                .padding(horizontal = LocalConfiguration.current.screenWidthDp.dp * inset),
    )
}

// What the circle takes from the list's width on each side, at
// minimumTopListContentPadding and at minimumBottomListContentPadding.
private const val NARROW_INSET = 0.12f
private const val WIDE_INSET = 0.03f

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
