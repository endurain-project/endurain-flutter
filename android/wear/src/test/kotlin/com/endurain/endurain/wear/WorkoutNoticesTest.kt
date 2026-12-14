package com.endurain.endurain.wear

import android.Manifest
import android.app.Application
import android.app.Notification
import android.app.NotificationManager
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

/** The alerts the watch posts when a workout stopped while the user was not looking at it. */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35], application = Application::class)
class WorkoutNoticesTest {
    private val context: Application = RuntimeEnvironment.getApplication()
    private val manager = context.getSystemService(NotificationManager::class.java)
    private val notices = WorkoutNotices(context)

    @Before
    fun grantNotifications() {
        shadowOf(context).grantPermissions(Manifest.permission.POST_NOTIFICATIONS)
    }

    private fun shown(): List<Notification> = shadowOf(manager).allNotifications

    private fun Notification.title() = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString()

    private fun Notification.text() = extras.getCharSequence(Notification.EXTRA_TEXT)?.toString()

    @Test
    fun anInterruptedWorkoutOpensTheAppToReturnToIt() {
        notices.postInterrupted()

        val notification = shown().single()
        assertEquals(context.getString(R.string.workout_interrupted_title), notification.title())
        assertEquals(context.getString(R.string.workout_interrupted_text), notification.text())
        assertNotNull(notification.contentIntent)
        assertTrue(notification.flags and Notification.FLAG_AUTO_CANCEL != 0)
        assertEquals(NotificationManager.IMPORTANCE_HIGH, manager.getNotificationChannel(notification.channelId).importance)
    }

    @Test
    fun aWorkoutThatEndedEarlyOpensTheApp() {
        notices.postEndedEarly()

        val notification = shown().single()
        assertEquals(context.getString(R.string.workout_ended_early_title), notification.title())
        assertEquals(context.getString(R.string.workout_ended_early_text), notification.text())
        assertNotNull(notification.contentIntent)
        assertTrue(notification.flags and Notification.FLAG_AUTO_CANCEL != 0)
    }

    @Test
    fun aRunningWorkoutClearsOnlyTheInterruptedNotice() {
        notices.postInterrupted()
        notices.cancelInterrupted()
        assertTrue(shown().isEmpty())

        notices.postEndedEarly()
        notices.cancelInterrupted()
        assertEquals(context.getString(R.string.workout_ended_early_title), shown().single().title())
    }

    @Test
    fun nothingIsPostedWithoutTheNotificationPermission() {
        shadowOf(context).denyPermissions(Manifest.permission.POST_NOTIFICATIONS)

        notices.postInterrupted()
        notices.postEndedEarly()

        assertTrue(shown().isEmpty())
        assertNull(manager.getNotificationChannel(WorkoutNotices.ALERT_CHANNEL_ID))
    }
}
