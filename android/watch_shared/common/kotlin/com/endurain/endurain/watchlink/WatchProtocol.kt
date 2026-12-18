package com.endurain.endurain.watchlink

import android.net.Uri
import java.io.InputStream
import java.time.Instant
import java.time.ZoneOffset
import java.time.format.DateTimeFormatter
import java.time.format.DateTimeParseException

/**
 * Wire contract between the Endurain phone app and its Wear OS app.
 *
 * Compiled into both apps. The watch publishes each finished session as a
 * Wearable Data Layer item at [handoffPath] whose [KEY_PAYLOAD] asset is
 * exactly the envelope the Dart `WatchSessionHandoff.fromJson` reads. Once
 * Dart has stored the activity, the phone publishes an item at [ackPath];
 * the watch then deletes its copy and its handoff item, and the phone drops
 * the acknowledgement when it sees the handoff item deleted.
 *
 * The phone also keeps one item at [SETTINGS_PATH] with its auto-pause
 * settings ([KEY_AUTO_PAUSE_ENABLED], [KEY_AUTO_PAUSE_DELAY_SECONDS]), the
 * units its app shows ([KEY_MEASUREMENT_SYSTEM]), its splits
 * ([KEY_SPLIT_INTERVALS]), the user's favorite activity types
 * ([KEY_FAVORITE_ACTIVITY_TYPES]) and the account signed in on it
 * ([KEY_CONNECTION_ORIGIN], [KEY_CONNECTION_PROFILE_ID]); the watch reads
 * the latest one.
 */
object WatchProtocol {
    /** Mirrors `WatchSessionHandoff.currentPayloadVersion` in Dart. */
    const val PAYLOAD_VERSION = 3

    /**
     * The version of the settings item, apart from [PAYLOAD_VERSION] so a
     * handoff change leaves an older watch app reading the phone's settings.
     * Bump it only when the settings item changes in a way an older watch
     * cannot read; `settingsVersion` in `WatchProtocol.swift` mirrors it.
     */
    const val SETTINGS_VERSION = 2

    /** Mirrors the Dart `WatchSource.wearOs` name. */
    const val SOURCE = "wearOs"

    /** Mirrors `ActiveActivitySession.currentSchemaVersion` in Dart. */
    const val SESSION_SCHEMA_VERSION = 4

    const val HANDOFF_PATH_PREFIX = "/endurain/handoff/"
    const val ACK_PATH_PREFIX = "/endurain/ack/"
    const val SETTINGS_PATH = "/endurain/settings"

    const val KEY_SESSION_ID = "sessionId"
    const val KEY_VERSION = "version"
    const val KEY_PAYLOAD = "payload"

    /** Mirror the Dart `WatchTransportChannelContract` argument names. */
    const val KEY_AUTO_PAUSE_ENABLED = "autoPauseEnabled"
    const val KEY_AUTO_PAUSE_DELAY_SECONDS = "autoPauseDelaySeconds"

    /**
     * [MEASUREMENT_SYSTEM_METRIC] or [MEASUREMENT_SYSTEM_IMPERIAL]. Optional:
     * a watch app that does not know it reads the rest of the settings.
     */
    const val KEY_MEASUREMENT_SYSTEM = "measurementSystem"
    const val MEASUREMENT_SYSTEM_METRIC = "metric"
    const val MEASUREMENT_SYSTEM_IMPERIAL = "imperial"

    /**
     * The phone's split of each activity type: a JSON object from activity
     * type API value to the Dart `SplitInterval.toJson`, as a string the phone
     * passes on unread. Optional, like [KEY_MEASUREMENT_SYSTEM].
     */
    const val KEY_SPLIT_INTERVALS = "splitIntervals"

    /**
     * The four activity types the user lists first: a JSON array of activity
     * type API values, as a string the phone passes on unread. Optional, like
     * [KEY_MEASUREMENT_SYSTEM].
     */
    const val KEY_FAVORITE_ACTIVITY_TYPES = "favoriteActivityTypes"

    /**
     * The origin and profile id of the account signed in on the phone (the
     * Dart `ConnectionProfile.origin` and `.id`), which a watch workout
     * started now belongs to; the handoff's session names them under the
     * same keys. Both are left out while no account is signed in. Optional,
     * like [KEY_MEASUREMENT_SYSTEM].
     */
    const val KEY_CONNECTION_ORIGIN = "connectionOrigin"
    const val KEY_CONNECTION_PROFILE_ID = "connectionProfileId"

    /** The shortest auto-pause delay a settings payload may carry, as `WatchProtocol.swift` checks. */
    const val MIN_AUTO_PAUSE_DELAY_SECONDS = 1

    /** The Dart `AutoPauseSettingsRepository.defaultDelaySeconds`. */
    const val DEFAULT_AUTO_PAUSE_DELAY_SECONDS = 5

    /** `PutDataRequest.WEAR_URI_SCHEME`, spelled out so the build without Play Services compiles too. */
    private const val DATA_LAYER_SCHEME = "wear"

    /**
     * The largest handoff payload read into memory. A real session (hours of
     * one-second GPS fixes) is a few MB, so anything beyond this is corrupt or
     * hostile and is dropped instead of exhausting the heap.
     */
    const val MAX_PAYLOAD_BYTES = 32 * 1024 * 1024

    /** Capability the watch app advertises (`res/values/wear.xml`). */
    const val WEAR_APP_CAPABILITY = "endurain_wear_app"

    fun handoffPath(sessionId: String): String =
        HANDOFF_PATH_PREFIX + HandoffFileStore.encode(sessionId)

    fun ackPath(sessionId: String): String =
        ACK_PATH_PREFIX + HandoffFileStore.encode(sessionId)

    /** The Data Layer URI of an item at [path], for `getDataItems` and `deleteDataItems`. */
    fun dataLayerUri(path: String): Uri = Uri.Builder().scheme(DATA_LAYER_SCHEME).path(path).build()

    /**
     * Whether a receiver can process an item written with [version], null
     * when the item carries none. Older versions stay readable, and so does a
     * missing one (written before items carried it); a newer one comes from
     * an app this build does not understand yet, so it is neither processed
     * nor acknowledged. Dart and Swift apply the same rule.
     */
    fun isSupportedVersion(version: Int?): Boolean = version == null || version <= PAYLOAD_VERSION

    /** [isSupportedVersion] for the settings item, against [SETTINGS_VERSION]. */
    fun isSupportedSettingsVersion(version: Int?): Boolean = version == null || version <= SETTINGS_VERSION

    /** [value] when it is a measurement system this build knows, otherwise null. */
    fun knownMeasurementSystem(value: Any?): String? =
        (value as? String)?.takeIf { it == MEASUREMENT_SYSTEM_METRIC || it == MEASUREMENT_SYSTEM_IMPERIAL }

    /**
     * Reads [stream] fully, or returns null once it holds more than
     * [maxBytes], without ever buffering more than that.
     */
    fun readCapped(stream: InputStream, maxBytes: Int = MAX_PAYLOAD_BYTES): ByteArray? {
        val buffer = java.io.ByteArrayOutputStream()
        val chunk = ByteArray(8192)
        while (true) {
            val read = stream.read(chunk)
            if (read < 0) return buffer.toByteArray()
            if (buffer.size() + read > maxBytes) return null
            buffer.write(chunk, 0, read)
        }
    }

    /** The session id a handoff or acknowledgement path names, or null. */
    fun sessionIdFromPath(path: String?, prefix: String): String? {
        if (path == null || !path.startsWith(prefix)) return null
        return HandoffFileStore.decode(path.removePrefix(prefix))
    }

    /** UTC ISO-8601 with milliseconds, the format the Dart models write. */
    fun timestamp(epochMillis: Long): String =
        isoFormatter.format(Instant.ofEpochMilli(epochMillis))

    fun parseTimestamp(value: String): Long? =
        try {
            Instant.parse(value).toEpochMilli()
        } catch (_: DateTimeParseException) {
            null
        }

    private val isoFormatter: DateTimeFormatter =
        DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'").withZone(ZoneOffset.UTC)
}

/**
 * The phone account a watch workout belongs to: the one signed in on the
 * phone when the workout started ([WatchProtocol.KEY_CONNECTION_ORIGIN],
 * [WatchProtocol.KEY_CONNECTION_PROFILE_ID]).
 */
data class WatchAccount(
    val connectionOrigin: String,
    val connectionProfileId: String,
) {
    companion object {
        /** The account of [origin] and [profileId], or null unless both are non-empty strings. */
        fun of(
            origin: Any?,
            profileId: Any?,
        ): WatchAccount? {
            val connectionOrigin = (origin as? String)?.takeIf { it.isNotEmpty() } ?: return null
            val connectionProfileId = (profileId as? String)?.takeIf { it.isNotEmpty() } ?: return null
            return WatchAccount(connectionOrigin, connectionProfileId)
        }
    }
}
