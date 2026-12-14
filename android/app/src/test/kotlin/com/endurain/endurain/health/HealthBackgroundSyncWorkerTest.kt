package com.endurain.endurain.health

import android.app.Application
import android.content.Context
import androidx.work.Configuration
import androidx.work.ListenableWorker
import androidx.work.NetworkType
import androidx.work.WorkInfo
import androidx.work.WorkManager
import androidx.work.WorkerFactory
import androidx.work.WorkerParameters
import androidx.work.testing.SynchronousExecutor
import androidx.work.testing.TestListenableWorkerBuilder
import androidx.work.testing.WorkManagerTestInitHelper
import java.time.Duration
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.awaitCancellation
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35], application = Application::class)
class HealthBackgroundSyncWorkerTest {
    private val context = RuntimeEnvironment.getApplication()

    @Before
    fun setUp() {
        WorkManagerTestInitHelper.initializeTestWorkManager(
            context,
            Configuration.Builder().setExecutor(SynchronousExecutor()).build(),
        )
    }

    private fun work(): List<WorkInfo> =
        WorkManager.getInstance(context)
            .getWorkInfosForUniqueWork(HealthBackgroundSyncWorker.WORK_NAME)
            .get()

    /** A worker whose import is [run], cut off after [timeout]. */
    private fun worker(timeout: Duration, run: suspend (Context) -> Boolean): HealthBackgroundSyncWorker =
        TestListenableWorkerBuilder<HealthBackgroundSyncWorker>(context)
            .setWorkerFactory(object : WorkerFactory() {
                override fun createWorker(
                    appContext: Context,
                    workerClassName: String,
                    workerParameters: WorkerParameters,
                ): ListenableWorker = HealthBackgroundSyncWorker(appContext, workerParameters, run, timeout)
            })
            .build()

    @Test
    fun schedulingKeepsOneHourlyWorkThatSparesALowBattery() {
        HealthBackgroundSyncWorker.schedule(context, true)
        HealthBackgroundSyncWorker.schedule(context, true)

        val info = work().single()
        assertEquals(WorkInfo.State.ENQUEUED, info.state)
        assertEquals(
            Duration.ofHours(1).toMillis(),
            info.periodicityInfo?.repeatIntervalMillis,
        )
        assertTrue(info.constraints.requiresBatteryNotLow())
    }

    // An import made offline is only uploaded when the app next opens: later
    // runs upload only what they import themselves.
    @Test
    fun theWorkWaitsForANetwork() {
        HealthBackgroundSyncWorker.schedule(context, true)

        assertEquals(NetworkType.CONNECTED, work().single().constraints.requiredNetworkType)
    }

    @Test
    fun anImportThatNeverEndsIsCancelledAtTheTimeout() = runBlocking {
        val cancelled = CompletableDeferred<Unit>()
        val worker = worker(Duration.ofMillis(50)) {
            try {
                awaitCancellation()
            } finally {
                cancelled.complete(Unit)
            }
        }

        assertEquals(ListenableWorker.Result.success(), worker.doWork())
        assertTrue(cancelled.isCompleted)
    }

    @Test
    fun aFailedImportStillSucceedsTheWork() = runBlocking {
        val worker = worker(Duration.ofMinutes(1)) { false }

        assertEquals(ListenableWorker.Result.success(), worker.doWork())
    }

    @Test
    fun cancellingStopsTheWork() {
        HealthBackgroundSyncWorker.schedule(context, true)

        HealthBackgroundSyncWorker.schedule(context, false)

        assertEquals(WorkInfo.State.CANCELLED, work().single().state)
    }
}
