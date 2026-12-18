package com.endurain.endurain.wear

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalResources
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.wear.compose.material3.Button
import androidx.wear.compose.material3.ButtonDefaults
import androidx.wear.compose.material3.MaterialTheme
import androidx.wear.compose.material3.ScreenScaffold
import androidx.wear.compose.material3.Text
import com.endurain.endurain.watchlink.WatchActivityType
import com.endurain.endurain.watchlink.WatchActivityTypeGroup

// Pieces shared by the workout screens.

/** A question with a confirming and a cancelling button. */
@Composable
internal fun ConfirmScreen(
    message: String,
    confirmLabel: String,
    onConfirm: () -> Unit,
    onCancel: () -> Unit,
) {
    ScreenScaffold { contentPadding ->
        CenteredColumn(contentPadding) {
            Text(message, textAlign = TextAlign.Center)
            Button(
                onClick = onConfirm,
                modifier = Modifier.fillMaxWidth(),
                label = { Text(confirmLabel) },
            )
            Button(
                onClick = onCancel,
                colors = ButtonDefaults.filledTonalButtonColors(),
                modifier = Modifier.fillMaxWidth(),
                label = { Text(stringResource(R.string.cancel)) },
            )
        }
    }
}

@Composable
internal fun MessageScreen(
    message: String,
    onDismiss: () -> Unit,
) {
    ScreenScaffold { contentPadding ->
        CenteredColumn(contentPadding) {
            Text(message, textAlign = TextAlign.Center)
            Button(onClick = onDismiss, label = { Text(stringResource(android.R.string.ok)) })
        }
    }
}

/**
 * The full-screen, centered layout of the workout screens, inset by the
 * [ScreenScaffold]'s [contentPadding]: the Material 3 margins, a share of
 * the screen size, that keep the content inside a round display.
 */
@Composable
internal fun CenteredColumn(
    contentPadding: PaddingValues,
    verticalArrangement: Arrangement.Vertical = Arrangement.spacedBy(8.dp, Alignment.CenterVertically),
    content: @Composable ColumnScope.() -> Unit,
) {
    Column(
        modifier = Modifier.fillMaxSize().padding(contentPadding),
        verticalArrangement = verticalArrangement,
        horizontalAlignment = Alignment.CenterHorizontally,
        content = content,
    )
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
