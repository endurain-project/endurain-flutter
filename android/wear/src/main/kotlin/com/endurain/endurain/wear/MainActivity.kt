package com.endurain.endurain.wear

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.view.KeyEvent
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.res.stringResource
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.wear.ambient.AmbientLifecycleObserver
import androidx.wear.compose.material3.AppScaffold
import androidx.wear.compose.material3.MaterialTheme
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.update

/**
 * Whether the watch is in ambient mode. [updateCount] changes with every
 * enter, exit and ambient update, so the ambient layout redraws once per
 * system update instead of on its own timers.
 */
data class AmbientState(
    val isAmbient: Boolean = false,
    val updateCount: Int = 0,
)

class MainActivity : ComponentActivity() {
    private val ambient = MutableStateFlow(AmbientState())

    private val ambientObserver =
        AmbientLifecycleObserver(
            this,
            object : AmbientLifecycleObserver.AmbientLifecycleCallback {
                override fun onEnterAmbient(ambientDetails: AmbientLifecycleObserver.AmbientDetails) {
                    ambient.update { AmbientState(isAmbient = true, updateCount = it.updateCount + 1) }
                }

                override fun onExitAmbient() {
                    ambient.update { AmbientState(isAmbient = false, updateCount = it.updateCount + 1) }
                }

                override fun onUpdateAmbient() {
                    ambient.update { it.copy(updateCount = it.updateCount + 1) }
                }
            },
        )

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        lifecycle.addObserver(ambientObserver)
        val app = application as EndurainWearApplication
        setContent {
            MaterialTheme {
                AppScaffold {
                    EndurainWearScreen(app.recorder, app.phoneLink, app.phoneSettings, ambient)
                }
            }
        }
    }

    override fun onStart() {
        super.onStart()
        (application as EndurainWearApplication).recorder.onAppShown()
    }

    /**
     * The watch's spare button, where it has one free for apps, marks a lap
     * while a workout runs; a held press counts once.
     */
    override fun onKeyDown(
        keyCode: Int,
        event: KeyEvent,
    ): Boolean {
        val recorder = (application as EndurainWearApplication).recorder
        if (keyCode != KeyEvent.KEYCODE_STEM_1 || recorder.state.value.phase != WorkoutPhase.Active(paused = false)) {
            return super.onKeyDown(keyCode, event)
        }
        if (event.repeatCount == 0) recorder.lap()
        return true
    }

    companion object {
        /** Opens the app, or brings it to the front, from a notification or complication. */
        fun openAppIntent(context: Context): PendingIntent =
            PendingIntent.getActivity(
                context,
                0,
                Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
    }
}

@Composable
private fun EndurainWearScreen(
    recorder: WorkoutRecorder,
    phoneLink: PhoneLink,
    phoneSettings: WatchSettingsStore,
    ambientState: StateFlow<AmbientState>,
) {
    val state by recorder.state.collectAsStateWithLifecycle()
    val ambient by ambientState.collectAsStateWithLifecycle()
    val waiting by phoneLink.waiting.collectAsStateWithLifecycle()
    val countdownSeconds by recorder.countdownSeconds.collectAsStateWithLifecycle()
    val favorites by phoneSettings.favoriteActivityTypes.collectAsStateWithLifecycle()
    val error = state.errorMessage
    when {
        error != null -> MessageScreen(stringResource(error)) { recorder.dismissError() }
        else ->
            when (val phase = state.phase) {
                WorkoutPhase.Idle, WorkoutPhase.Starting ->
                    StartScreen(
                        enabled = phase == WorkoutPhase.Idle,
                        waiting = waiting,
                        countdownSeconds = countdownSeconds,
                        favorites = favorites,
                        onStart = recorder::start,
                        onCycleCountdown = recorder::cycleCountdown,
                        onDelete = phoneLink::delete,
                    )
                WorkoutPhase.ConfirmingTakeover ->
                    ConfirmScreen(
                        message = stringResource(R.string.takeover_confirm),
                        confirmLabel = stringResource(R.string.takeover_start),
                        onConfirm = recorder::confirmTakeover,
                        onCancel = recorder::cancelTakeover,
                    )
                is WorkoutPhase.CountingDown ->
                    CountdownScreen(
                        state = state,
                        ambient = ambient,
                        endsAtMillis = phase.endsAtMillis,
                        onCancel = recorder::cancelCountdown,
                        onStartNow = recorder::skipCountdown,
                    )
                is WorkoutPhase.Active, WorkoutPhase.Ending ->
                    ActiveScreen(
                        state = state,
                        ambient = ambient,
                        onPause = recorder::pause,
                        onResume = recorder::resume,
                        onLap = recorder::lap,
                        onEnd = recorder::end,
                    )
                is WorkoutPhase.Finished -> SummaryScreen(phase.summary, recorder::dismissSummary)
            }
    }
}
