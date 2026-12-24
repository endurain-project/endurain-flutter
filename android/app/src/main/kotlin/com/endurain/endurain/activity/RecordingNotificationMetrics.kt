package com.endurain.endurain.activity

/**
 * What the recording notification shows for the recording [localSessionId]:
 * the activity type's name and the distance and pace or speed, localized and
 * formatted by Flutter as the recording screen shows them. The same content
 * as the iPhone Live Activity; the elapsed time and the paused state come
 * from the stored session. [LiveRecordingNotification] replaces the two values
 * while Flutter is not running.
 */
internal data class RecordingNotificationMetrics(
    val localSessionId: String,
    val title: String,
    val distanceLabel: String,
    val distanceValue: String,
    val speedLabel: String,
    val speedValue: String,
    /** Shown next to the title while the recording is paused. */
    val pausedLabel: String,
    /** How to go on with the distance and speed without Flutter. */
    val format: RecordingMetricsFormat,
) {
    companion object {
        /** Reads the `updateLiveActivity` channel arguments; null when one is missing. */
        fun fromArguments(arguments: Map<*, *>?): RecordingNotificationMetrics? {
            fun text(key: String) = arguments?.get(key) as? String
            return RecordingNotificationMetrics(
                localSessionId = text("localSessionId") ?: return null,
                title = text("title") ?: return null,
                distanceLabel = text("distanceLabel") ?: return null,
                distanceValue = text("distanceValue") ?: return null,
                speedLabel = text("speedLabel") ?: return null,
                speedValue = text("speedValue") ?: return null,
                pausedLabel = text("pausedLabel") ?: return null,
                format = RecordingMetricsFormat.fromArguments(arguments?.get("metricsFormat") as? Map<*, *>)
                    ?: return null,
            )
        }
    }
}
