package com.endurain.endurain.activity

import android.content.Context
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * The recorder channel's speech methods ([ActivityRecorderChannel.METHOD_SPEAK_PREVIEW]
 * and [ActivityRecorderChannel.METHOD_SPEAK_CUE]). They only start speech and
 * never touch the durable store, so they run on the main thread and cannot
 * disturb an in-progress recording.
 */
internal class RecorderSpeechCommands(private val appContext: Context) {
    /**
     * Speaks one sample announcement so the user can verify the device has a
     * working speech engine, at an audible volume, in the expected language.
     */
    fun speakPreview(call: MethodCall, result: MethodChannel.Result) {
        if (!ActivityRecorderChannel.isSupportedVersion(call)) {
            result.error(ActivityRecorderChannel.ERROR_VERSION, "Unsupported payload version", null)
            return
        }
        @Suppress("UNCHECKED_CAST")
        val arguments = call.argument<Map<String, Any?>>("audioAnnouncements")
        val state = AnnouncementStateData.fromStartArguments(arguments)
        if (state == null) {
            result.error(ActivityRecorderChannel.ERROR_ARGS, "Missing audioAnnouncements", null)
            return
        }
        AudioAnnouncer.speak(
            appContext,
            AnnouncementSpeechBuilder.buildPreview(state),
            state.duckOtherAudio,
            state.languageTag,
        )
        result.success(null)
    }

    /** Speaks one short start-countdown cue. */
    fun speakCue(call: MethodCall, result: MethodChannel.Result) {
        if (!ActivityRecorderChannel.isSupportedVersion(call)) {
            result.error(ActivityRecorderChannel.ERROR_VERSION, "Unsupported payload version", null)
            return
        }
        val text = call.argument<String>("text")
        val languageTag = call.argument<String>("languageTag")
        if (text.isNullOrBlank() || languageTag.isNullOrBlank()) {
            result.error(ActivityRecorderChannel.ERROR_ARGS, "Missing text or languageTag", null)
            return
        }
        val duck = call.argument<Boolean>("duckOtherAudio") ?: true
        AudioAnnouncer.speak(appContext, text, duck, languageTag)
        result.success(null)
    }
}
