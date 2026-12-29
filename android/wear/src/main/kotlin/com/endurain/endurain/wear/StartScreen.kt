package com.endurain.endurain.wear

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.activity.compose.BackHandler
import androidx.activity.compose.LocalActivity
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.lifecycle.compose.LifecycleResumeEffect
import androidx.wear.compose.foundation.lazy.TransformingLazyColumn
import androidx.wear.compose.foundation.lazy.TransformingLazyColumnItemScope
import androidx.wear.compose.foundation.lazy.items
import androidx.wear.compose.foundation.lazy.rememberTransformingLazyColumnState
import androidx.wear.compose.material3.Button
import androidx.wear.compose.material3.ButtonDefaults
import androidx.wear.compose.material3.ListHeader
import androidx.wear.compose.material3.ScreenScaffold
import androidx.wear.compose.material3.SurfaceTransformation
import androidx.wear.compose.material3.SwipeToDismissBox
import androidx.wear.compose.material3.Text
import androidx.wear.compose.material3.lazy.TransformationSpec
import androidx.wear.compose.material3.lazy.rememberTransformationSpec
import androidx.wear.compose.material3.lazy.transformedHeight
import com.endurain.endurain.watchlink.HandoffFileStore
import com.endurain.endurain.watchlink.WatchActivityType

/**
 * The start of a workout: the user's [favorites] and the countdown, with a
 * "More activities" button that opens the list of every type; a type picked
 * from it starts the same way a favorite does. While workouts are [waiting]
 * for the phone, a button opens their list, where [onDelete] drops one by
 * its session id. Swiping a page away, or going back, returns to the one
 * before it ([StartPage]).
 */
@Composable
internal fun StartScreen(
    enabled: Boolean,
    waiting: List<HandoffFileStore.Entry>,
    countdownSeconds: Int,
    favorites: List<WatchActivityType>,
    onStart: (WatchActivityType) -> Unit,
    onCycleCountdown: () -> Unit,
    onDelete: (String) -> Unit,
) {
    val context = LocalContext.current
    val activity = LocalActivity.current
    var pendingType by remember { mutableStateOf<WatchActivityType?>(null) }
    var locationDenial by remember { mutableStateOf<LocationDenial?>(null) }
    var page by remember { mutableStateOf<StartPage>(StartPage.Start) }
    val launcher =
        rememberLauncherForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) { results ->
            val type = pendingType
            pendingType = null
            // Location is required for a route; the rest only adds data, and
            // the workout screen names what a declined permission leaves out.
            if (results[Manifest.permission.ACCESS_FINE_LOCATION] == true && type != null) {
                locationDenial = null
                onStart(type)
            } else {
                val showRationale =
                    activity == null ||
                        ActivityCompat.shouldShowRequestPermissionRationale(
                            activity,
                            Manifest.permission.ACCESS_FINE_LOCATION,
                        )
                locationDenial = ExercisePermissions.locationDenial(showRationale)
            }
        }
    // Back from the system settings with location allowed: drop the message.
    LifecycleResumeEffect(Unit) {
        val granted =
            ContextCompat.checkSelfPermission(context, Manifest.permission.ACCESS_FINE_LOCATION) ==
                PackageManager.PERMISSION_GRANTED
        if (granted) locationDenial = null
        onPauseOrDispose {}
    }
    // Back on the start list first, where a declined location shows its message.
    val start: (WatchActivityType) -> Unit = { type ->
        page = StartPage.Start
        pendingType = type
        launcher.launch(ExercisePermissions.requestedAtStart(Build.VERSION.SDK_INT))
    }
    // The last waiting workout was deleted, or the phone confirmed it.
    LaunchedEffect(waiting.isEmpty()) {
        if (waiting.isEmpty() && (page == StartPage.Waiting || page is StartPage.ConfirmDelete)) page = StartPage.Start
    }
    BackHandler(enabled = page != StartPage.Start) { page = page.previous }
    SwipeToDismissBox(
        onDismissed = { page = page.previous },
        userSwipeEnabled = page != StartPage.Start,
    ) { isBackground ->
        when (val shown = if (isBackground) page.previous else page) {
            StartPage.Start ->
                StartList(
                    enabled = enabled,
                    waitingCount = waiting.size,
                    countdownSeconds = countdownSeconds,
                    favorites = favorites,
                    locationDenial = locationDenial,
                    onPick = start,
                    onShowAll = { page = StartPage.AllActivities },
                    onCycleCountdown = onCycleCountdown,
                    onShowWaiting = { page = StartPage.Waiting },
                )
            StartPage.AllActivities -> AllActivitiesList(enabled = enabled, onPick = start)
            StartPage.Waiting -> WaitingWorkoutsList(waiting) { page = StartPage.ConfirmDelete(it) }
            is StartPage.ConfirmDelete ->
                ConfirmScreen(
                    message = context.queuedTime(shown.workout) + "\n" + stringResource(R.string.delete_workout_confirm),
                    confirmLabel = stringResource(R.string.delete),
                    onConfirm = {
                        onDelete(shown.workout.sessionId)
                        page = StartPage.Waiting
                    },
                    onCancel = { page = StartPage.Waiting },
                )
        }
    }
}

/** A page of the [StartScreen]; going back from it leads to [previous]. */
private sealed interface StartPage {
    val previous: StartPage get() = Start

    data object Start : StartPage

    data object AllActivities : StartPage

    data object Waiting : StartPage

    data class ConfirmDelete(val workout: HandoffFileStore.Entry) : StartPage {
        override val previous: StartPage get() = Waiting
    }
}

@Composable
private fun StartList(
    enabled: Boolean,
    waitingCount: Int,
    countdownSeconds: Int,
    favorites: List<WatchActivityType>,
    locationDenial: LocationDenial?,
    onPick: (WatchActivityType) -> Unit,
    onShowAll: () -> Unit,
    onCycleCountdown: () -> Unit,
    onShowWaiting: () -> Unit,
) {
    val context = LocalContext.current
    val listState = rememberTransformingLazyColumnState()
    val transformationSpec = rememberTransformationSpec()
    ScreenScaffold(scrollState = listState) { contentPadding ->
        TransformingLazyColumn(
            state = listState,
            contentPadding = contentPadding,
            modifier = Modifier.fillMaxSize(),
        ) {
            item {
                ListHeader(
                    modifier = Modifier.fillMaxWidth().transformedHeight(this, transformationSpec),
                    transformation = SurfaceTransformation(transformationSpec),
                ) { Text(stringResource(R.string.app_name)) }
            }
            favorites.forEach { type ->
                item { ActivityTypeButton(type, enabled, transformationSpec, onPick) }
            }
            item {
                Button(
                    onClick = onShowAll,
                    enabled = enabled,
                    colors = ButtonDefaults.filledTonalButtonColors(),
                    modifier = Modifier.listButton(this, transformationSpec),
                    transformation = SurfaceTransformation(transformationSpec),
                    label = { ButtonLabel(stringResource(R.string.more_activities)) },
                )
            }
            item {
                val value =
                    if (countdownSeconds == 0) {
                        stringResource(R.string.countdown_off)
                    } else {
                        stringResource(R.string.countdown_seconds, countdownSeconds)
                    }
                Button(
                    onClick = onCycleCountdown,
                    enabled = enabled,
                    colors = ButtonDefaults.filledTonalButtonColors(),
                    modifier = Modifier.listButton(this, transformationSpec),
                    transformation = SurfaceTransformation(transformationSpec),
                    label = { ButtonLabel(stringResource(R.string.countdown_setting, value)) },
                )
            }
            when (locationDenial) {
                LocationDenial.ASK_AGAIN ->
                    item {
                        FootnoteText(stringResource(R.string.permissions_needed), transformationSpec)
                    }
                LocationDenial.OPEN_SETTINGS -> {
                    item {
                        FootnoteText(stringResource(R.string.permissions_blocked), transformationSpec)
                    }
                    item {
                        Button(
                            onClick = { context.startActivity(appSettingsIntent(context)) },
                            colors = ButtonDefaults.filledTonalButtonColors(),
                            modifier = Modifier.listButton(this, transformationSpec),
                            transformation = SurfaceTransformation(transformationSpec),
                            label = { ButtonLabel(stringResource(R.string.open_settings)) },
                        )
                    }
                }
                null -> Unit
            }
            if (waitingCount > 0) {
                item {
                    Button(
                        onClick = onShowWaiting,
                        enabled = enabled,
                        colors = ButtonDefaults.filledTonalButtonColors(),
                        modifier = Modifier.listButton(this, transformationSpec),
                        transformation = SurfaceTransformation(transformationSpec),
                        label = { ButtonLabel(stringResource(R.string.waiting_for_phone, waitingCount)) },
                    )
                }
            }
        }
    }
}

/** Every activity type, under the header of its group, in the phone's order. */
@Composable
private fun AllActivitiesList(
    enabled: Boolean,
    onPick: (WatchActivityType) -> Unit,
) {
    val listState = rememberTransformingLazyColumnState()
    val transformationSpec = rememberTransformationSpec()
    ScreenScaffold(scrollState = listState) { contentPadding ->
        TransformingLazyColumn(
            state = listState,
            contentPadding = contentPadding,
            modifier = Modifier.fillMaxSize(),
        ) {
            WatchActivityType.entries.groupBy { it.group }.forEach { (group, types) ->
                item {
                    ListHeader(
                        modifier = Modifier.fillMaxWidth().transformedHeight(this, transformationSpec),
                        transformation = SurfaceTransformation(transformationSpec),
                    ) { Text(stringResource(group.label)) }
                }
                types.forEach { type ->
                    item { ActivityTypeButton(type, enabled, transformationSpec, onPick) }
                }
            }
        }
    }
}

/** The workouts [waiting] for the phone, by when they were queued, with a note on what that means. */
@Composable
private fun WaitingWorkoutsList(
    waiting: List<HandoffFileStore.Entry>,
    onPick: (HandoffFileStore.Entry) -> Unit,
) {
    val context = LocalContext.current
    ScrollingScreen { transformationSpec ->
        item {
            ListHeader(
                modifier = Modifier.fillMaxWidth().transformedHeight(this, transformationSpec),
                transformation = SurfaceTransformation(transformationSpec),
            ) { Text(stringResource(R.string.waiting_workouts)) }
        }
        item { FootnoteText(stringResource(R.string.waiting_workouts_note), transformationSpec) }
        items(waiting) { workout ->
            Button(
                onClick = { onPick(workout) },
                colors = ButtonDefaults.filledTonalButtonColors(),
                modifier = Modifier.listButton(this, transformationSpec),
                transformation = SurfaceTransformation(transformationSpec),
                label = { ButtonLabel(context.queuedTime(workout)) },
            )
        }
    }
}

/** The button that starts a workout of [type]. */
@Composable
private fun TransformingLazyColumnItemScope.ActivityTypeButton(
    type: WatchActivityType,
    enabled: Boolean,
    transformationSpec: TransformationSpec,
    onPick: (WatchActivityType) -> Unit,
) {
    Button(
        onClick = { onPick(type) },
        enabled = enabled,
        modifier = Modifier.listButton(this, transformationSpec),
        transformation = SurfaceTransformation(transformationSpec),
        label = { ButtonLabel(stringResource(type.label)) },
    )
}

/**
 * A full-width button of a list. Where it is the last item, the list ends
 * with room below it, so it rests where the round display is wide enough
 * for its ends; the scaffold's own padding leaves them cut off.
 */
@Composable
private fun Modifier.listButton(
    scope: TransformingLazyColumnItemScope,
    spec: TransformationSpec,
): Modifier {
    val padding = ButtonDefaults.minimumVerticalListContentPadding
    return with(scope) { fillMaxWidth().transformedHeight(this, spec).minimumVerticalContentPadding(padding) }
}

/** The app's page in the system settings, where a permission Android no longer asks for can be allowed. */
private fun appSettingsIntent(context: Context): Intent =
    Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", context.packageName, null))
