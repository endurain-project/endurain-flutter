package com.endurain.endurain.wear

import androidx.wear.protolayout.ActionBuilders
import androidx.wear.protolayout.DeviceParametersBuilders
import androidx.wear.protolayout.LayoutElementBuilders
import androidx.wear.protolayout.ModifiersBuilders
import androidx.wear.protolayout.ResourceBuilders
import androidx.wear.protolayout.TimelineBuilders
import androidx.wear.protolayout.material3.materialScope
import androidx.wear.protolayout.material3.primaryLayout
import androidx.wear.protolayout.material3.text
import androidx.wear.protolayout.material3.textEdgeButton
import androidx.wear.protolayout.material3.titleCard
import androidx.wear.protolayout.types.layoutString
import androidx.wear.tiles.RequestBuilders
import androidx.wear.tiles.TileBuilders
import androidx.wear.tiles.TileService
import com.google.common.util.concurrent.Futures
import com.google.common.util.concurrent.ListenableFuture
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.guava.future

/**
 * A tile with the last workout, how many workouts wait for the phone, and a
 * button that opens the app, so a workout starts a swipe away from the watch
 * face. [WorkoutGlance.requestUpdate] asks for a new one when those change.
 *
 * Built with the Material 3 ProtoLayout components, so it follows the
 * system's dynamic colour theme and the tile's layout margins. The glance is
 * read off the main thread, since it lists the outbox.
 */
class StartWorkoutTileService : TileService() {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)

    override fun onTileRequest(requestParams: RequestBuilders.TileRequest): ListenableFuture<TileBuilders.Tile> =
        scope.future {
            val glance = WorkoutGlance.load(this@StartWorkoutTileService)
            TileBuilders.Tile.Builder()
                .setResourcesVersion(RESOURCES_VERSION)
                .setTileTimeline(
                    TimelineBuilders.Timeline.fromLayoutElement(layout(requestParams.deviceConfiguration, glance)),
                )
                .build()
        }

    override fun onTileResourcesRequest(
        requestParams: RequestBuilders.ResourcesRequest,
    ): ListenableFuture<ResourceBuilders.Resources> =
        Futures.immediateFuture(ResourceBuilders.Resources.Builder().setVersion(RESOURCES_VERSION).build())

    override fun onDestroy() {
        scope.cancel()
        super.onDestroy()
    }

    private fun layout(
        deviceParameters: DeviceParametersBuilders.DeviceParameters,
        glance: WorkoutGlance,
    ): LayoutElementBuilders.LayoutElement {
        val opensApp =
            ModifiersBuilders.Clickable.Builder()
                .setId(CLICKABLE_ID)
                .setOnClick(
                    ActionBuilders.LaunchAction.Builder()
                        .setAndroidActivity(
                            ActionBuilders.AndroidActivity.Builder()
                                .setPackageName(packageName)
                                .setClassName(MainActivity::class.java.name)
                                .build(),
                        )
                        .build(),
                )
                .build()
        val last = glance.lastWorkout
        return materialScope(this, deviceParameters) {
            primaryLayout(
                titleSlot = { text(getString(R.string.app_name).layoutString) },
                mainSlot = {
                    if (last == null) {
                        text(getString(R.string.last_workout_none).layoutString)
                    } else {
                        titleCard(
                            onClick = opensApp,
                            title = { text(getString(last.activityType.label).layoutString) },
                            content = { text(resources.workoutMetrics(last, imperialUnits()).layoutString) },
                            time = { text(workoutDate(last).layoutString) },
                        )
                    }
                },
                labelForBottomSlot =
                    if (glance.waitingCount > 0) {
                        { text(getString(R.string.waiting_to_sync, glance.waitingCount).layoutString) }
                    } else {
                        null
                    },
                bottomSlot = {
                    textEdgeButton(
                        onClick = opensApp,
                        labelContent = { text(getString(R.string.tile_start).layoutString) },
                    )
                },
            )
        }
    }

    private companion object {
        const val RESOURCES_VERSION = "1"
        const val CLICKABLE_ID = "start_workout"
    }
}
