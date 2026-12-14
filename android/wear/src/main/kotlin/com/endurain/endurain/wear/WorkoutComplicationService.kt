package com.endurain.endurain.wear

import android.graphics.drawable.Icon
import androidx.wear.watchface.complications.data.ComplicationData
import androidx.wear.watchface.complications.data.ComplicationText
import androidx.wear.watchface.complications.data.ComplicationType
import androidx.wear.watchface.complications.data.LongTextComplicationData
import androidx.wear.watchface.complications.data.MonochromaticImage
import androidx.wear.watchface.complications.data.PlainComplicationText
import androidx.wear.watchface.complications.data.ShortTextComplicationData
import androidx.wear.watchface.complications.datasource.ComplicationRequest
import androidx.wear.watchface.complications.datasource.SuspendingComplicationDataSourceService
import com.endurain.endurain.watchlink.WatchActivityType
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.text.NumberFormat

/**
 * Complication with the number of workouts waiting for the phone when there
 * are any, otherwise the last workout; a tap opens the app. Pushed by
 * [WorkoutGlance.requestUpdate] instead of polled.
 */
class WorkoutComplicationService : SuspendingComplicationDataSourceService() {
    override suspend fun onComplicationRequest(request: ComplicationRequest): ComplicationData? {
        val glance = withContext(Dispatchers.IO) { WorkoutGlance.load(this@WorkoutComplicationService) }
        return complicationData(request.complicationType, glance)
    }

    override fun getPreviewData(type: ComplicationType): ComplicationData? =
        complicationData(
            type,
            WorkoutGlance(
                WorkoutSummary(
                    activityType = WatchActivityType.RUN,
                    endedAtMillis = System.currentTimeMillis(),
                    elapsedMillis = PREVIEW_ELAPSED_MILLIS,
                    distanceMeters = PREVIEW_DISTANCE_METERS,
                    hasRoute = true,
                ),
                waitingCount = 0,
            ),
        )

    private fun complicationData(
        type: ComplicationType,
        glance: WorkoutGlance,
    ): ComplicationData? =
        when (type) {
            ComplicationType.SHORT_TEXT -> shortText(glance)
            ComplicationType.LONG_TEXT -> longText(glance)
            else -> null
        }

    /** "3" titled "To sync", "5.20 km" titled "Run", or "Start". */
    private fun shortText(glance: WorkoutGlance): ShortTextComplicationData {
        val last = glance.lastWorkout
        val text: String
        val title: String?
        val description: String
        when {
            glance.waitingCount > 0 -> {
                text = NumberFormat.getIntegerInstance().format(glance.waitingCount)
                title = getString(R.string.complication_to_sync)
                description = getString(R.string.waiting_to_sync, glance.waitingCount)
            }
            last != null -> {
                text = last.distanceMeters?.let { resources.distanceText(it, imperialUnits()) }
                    ?: WorkoutFormat.duration(last.elapsedMillis)
                title = getString(last.activityType.label)
                description = resources.workoutLine(last, imperialUnits())
            }
            else -> {
                text = getString(R.string.tile_start)
                title = null
                description = getString(R.string.tile_label)
            }
        }
        return ShortTextComplicationData.Builder(plain(text), plain(description))
            .setTitle(title?.let(::plain))
            .setMonochromaticImage(icon())
            .setTapAction(MainActivity.openAppIntent(this))
            .build()
    }

    /** "Run · 5.20 km · 32:10", titled with the waiting count or the date. */
    private fun longText(glance: WorkoutGlance): LongTextComplicationData {
        val last = glance.lastWorkout
        val text = last?.let { resources.workoutLine(it, imperialUnits()) } ?: getString(R.string.tile_label)
        val title =
            when {
                glance.waitingCount > 0 -> getString(R.string.waiting_to_sync, glance.waitingCount)
                last != null -> workoutDate(last)
                else -> null
            }
        val description = listOfNotNull(title, text).joinToString(getString(R.string.metric_separator))
        return LongTextComplicationData.Builder(plain(text), plain(description))
            .setTitle(title?.let(::plain))
            .setMonochromaticImage(icon())
            .setTapAction(MainActivity.openAppIntent(this))
            .build()
    }

    private fun icon(): MonochromaticImage =
        MonochromaticImage.Builder(Icon.createWithResource(this, R.drawable.ic_workout)).build()

    private fun plain(text: String): ComplicationText = PlainComplicationText.Builder(text).build()

    private companion object {
        const val PREVIEW_ELAPSED_MILLIS = 32 * 60_000L + 10_000L
        const val PREVIEW_DISTANCE_METERS = 5_200.0
    }
}
