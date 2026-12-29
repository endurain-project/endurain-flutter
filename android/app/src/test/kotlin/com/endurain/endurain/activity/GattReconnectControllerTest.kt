package com.endurain.endurain.activity

import org.junit.Assert.assertEquals
import org.junit.Test

class GattReconnectControllerTest {
    private class FakeScheduler : ReconnectScheduler {
        val delays = mutableListOf<Long>()
        var pending: Runnable? = null

        override fun schedule(delayMillis: Long, task: Runnable): () -> Unit {
            delays += delayMillis
            pending = task
            return { pending = null }
        }

        fun fire() {
            val task = pending ?: return
            pending = null
            task.run()
        }
    }

    private fun controller(
        scheduler: FakeScheduler,
        onReconnect: () -> Unit = {},
    ) = GattReconnectController(
        scheduler,
        onReconnect,
        initialDelayMillis = 1_000,
        maxDelayMillis = 5_000,
    )

    @Test
    fun backsOffExponentiallyUpToTheCap() {
        val scheduler = FakeScheduler()
        val controller = controller(scheduler)
        repeat(5) {
            controller.onFailure()
            scheduler.fire()
        }
        assertEquals(listOf(1_000L, 2_000L, 4_000L, 5_000L, 5_000L), scheduler.delays)
    }

    /** As the iPhone app does: a sensor back in range hours later still reconnects. */
    @Test
    fun keepsTryingAtTheCapForAsLongAsTheSensorIsGone() {
        val scheduler = FakeScheduler()
        var reconnects = 0
        val controller = controller(scheduler, { reconnects++ })
        repeat(1_000) {
            controller.onFailure()
            scheduler.fire()
        }
        assertEquals(1_000, reconnects)
        assertEquals(5_000L, scheduler.delays.last())
    }

    @Test
    fun ignoresAFailureWhileOneReconnectIsPending() {
        val scheduler = FakeScheduler()
        val controller = controller(scheduler)
        controller.onFailure()
        controller.onFailure()
        assertEquals(1, scheduler.delays.size)
    }

    @Test
    fun resetRestoresTheInitialDelay() {
        val scheduler = FakeScheduler()
        val controller = controller(scheduler)
        controller.onFailure()
        scheduler.fire()
        controller.reset()
        controller.onFailure()
        assertEquals(listOf(1_000L, 1_000L), scheduler.delays)
    }

    @Test
    fun cancelDropsThePendingReconnect() {
        val scheduler = FakeScheduler()
        var reconnects = 0
        val controller = controller(scheduler, { reconnects++ })
        controller.onFailure()
        controller.cancel()
        scheduler.fire()
        assertEquals(0, reconnects)
        controller.onFailure()
        scheduler.fire()
        assertEquals(1, reconnects)
    }
}
