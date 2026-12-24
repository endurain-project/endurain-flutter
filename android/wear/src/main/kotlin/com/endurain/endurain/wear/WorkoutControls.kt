package com.endurain.endurain.wear

import androidx.annotation.DrawableRes
import androidx.annotation.StringRes
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.size
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.wear.compose.material3.Button
import androidx.wear.compose.material3.FilledTonalIconButton
import androidx.wear.compose.material3.Icon
import androidx.wear.compose.material3.IconButtonDefaults
import androidx.wear.compose.material3.SurfaceTransformation
import androidx.wear.compose.material3.Text
import androidx.wear.compose.material3.lazy.transformedHeight
import androidx.wear.compose.material3.touchTargetAwareSize

/**
 * The workout's controls page: Lap on a row of its own above Pause and End,
 * so a press meant for one does not land on another; End asks first. Pause
 * and End are icons, since no translation of their names fits half the
 * width of a small round screen; TalkBack reads the names.
 */
@Composable
internal fun ControlsPage(
    running: Boolean,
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
                enabled = running,
                modifier = Modifier.fillMaxWidth().transformedHeight(this, spec),
                transformation = SurfaceTransformation(spec),
                label = { ButtonLabel(stringResource(R.string.lap)) },
            )
        }
        item {
            Row(
                horizontalArrangement = Arrangement.spacedBy(16.dp),
                modifier = Modifier.transformedListItem(this, spec),
            ) {
                if (paused) {
                    ControlIconButton(R.drawable.ic_resume, R.string.resume, onResume, enabled = !ending)
                } else {
                    ControlIconButton(R.drawable.ic_pause, R.string.pause, onPause, enabled = !ending)
                }
                ControlIconButton(R.drawable.ic_end, R.string.end, onEnd, enabled = !ending)
            }
        }
    }
}

/** A large round button showing [icon], named [label] for TalkBack. */
@Composable
private fun ControlIconButton(
    @DrawableRes icon: Int,
    @StringRes label: Int,
    onClick: () -> Unit,
    enabled: Boolean,
) {
    FilledTonalIconButton(
        onClick = onClick,
        enabled = enabled,
        modifier = Modifier.touchTargetAwareSize(IconButtonDefaults.LargeButtonSize),
    ) {
        Icon(
            painterResource(icon),
            contentDescription = stringResource(label),
            modifier = Modifier.size(IconButtonDefaults.iconSizeFor(IconButtonDefaults.LargeButtonSize)),
        )
    }
}
