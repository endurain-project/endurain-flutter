package com.endurain.endurain.activity

import android.os.Handler
import android.os.Looper

/** Runs [task] after [delayMillis]; the returned handle cancels it. */
internal fun interface ReconnectScheduler {
    fun schedule(delayMillis: Long, task: Runnable): () -> Unit
}

/** Runs the tasks on the thread of [looper]. */
internal class LooperReconnectScheduler(looper: Looper) : ReconnectScheduler {
    private val handler = Handler(looper)

    override fun schedule(delayMillis: Long, task: Runnable): () -> Unit {
        handler.postDelayed(task, delayMillis)
        return { handler.removeCallbacks(task) }
    }
}

/**
 * Decides when a failed GATT link is rebuilt: exponential backoff (1 s, 2 s,
 * 4 s ... capped at [maxDelayMillis]). It never gives up, as the app's own
 * sensor connection on the iPhone does not: a sensor can come back at any time
 * of a long recording, and one try per [maxDelayMillis] costs little until then.
 *
 * [onReconnect] runs on the scheduler's thread once the delay has elapsed. A
 * successful link calls [reset], so each outage starts from the short delays.
 */
internal class GattReconnectController(
    private val scheduler: ReconnectScheduler,
    private val onReconnect: () -> Unit,
    private val initialDelayMillis: Long = INITIAL_DELAY_MILLIS,
    private val maxDelayMillis: Long = MAX_DELAY_MILLIS,
) {
    private var attempts = 0
    private var cancelPending: (() -> Unit)? = null

    /** Schedules a reconnect, unless one is already pending. */
    @Synchronized
    fun onFailure() {
        if (cancelPending != null) {
            return
        }
        val delay = delayForAttempt(attempts)
        attempts++
        cancelPending = scheduler.schedule(delay) {
            synchronized(this) { cancelPending = null }
            onReconnect()
        }
    }

    /** Clears the failure count after a link that completed setup. */
    @Synchronized
    fun reset() {
        attempts = 0
    }

    /** Drops any pending reconnect and the failure count. */
    @Synchronized
    fun cancel() {
        cancelPending?.invoke()
        cancelPending = null
        attempts = 0
    }

    private fun delayForAttempt(attempt: Int): Long {
        val shift = attempt.coerceAtMost(MAX_SHIFT)
        return (initialDelayMillis shl shift).coerceAtMost(maxDelayMillis)
    }

    companion object {
        const val INITIAL_DELAY_MILLIS = 1_000L
        const val MAX_DELAY_MILLIS = 30_000L
        private const val MAX_SHIFT = 20
    }
}
