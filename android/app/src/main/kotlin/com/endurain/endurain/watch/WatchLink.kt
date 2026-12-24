package com.endurain.endurain.watch

import android.content.Context
import com.endurain.endurain.watchlink.HandoffFileStore
import com.endurain.endurain.watchlink.WatchAccount
import java.io.File

/**
 * Phone end of the link to the Endurain Wear OS app.
 *
 * Two implementations exist, picked at build time by the `endurain.wearable`
 * Gradle property (see `android/app/build.gradle.kts`): the Wearable Data
 * Layer one (`src/watchLinkPlay`, play-services-wearable) and an inert one
 * (`src/watchLinkNone`) for builds published without the Wear OS link.
 *
 * Every method may block; call them off the main thread.
 */
interface WatchLink {
    /** A Dart `WatchLinkStatus` name. */
    fun linkStatus(): String

    /**
     * Copies every session the watch published, and the phone has not
     * acknowledged yet, into [inbox]. Covers sessions whose delivery the
     * phone missed (for example while the app was being updated).
     */
    fun pullPendingHandoffs(inbox: HandoffFileStore)

    /**
     * Every session the watch still publishes, whether or not this app can
     * store it. Null when this phone has no Wear service, and so no watch to
     * tell anything.
     */
    fun publishedSessionIds(): List<String>?

    /** Tells the watch it may delete its copy of [sessionId]. */
    fun acknowledge(sessionId: String)

    /** Replaces the settings the watch records with; it reads them when it next connects. */
    fun publishSettings(settings: WatchSettings)

    /** Starts reporting link changes to [onLinkStatusChanged]. */
    fun startObserving(onLinkStatusChanged: (String) -> Unit)

    fun stopObserving()
}

/**
 * The settings the phone shares with the watch (the Dart `WatchSettings`).
 * The Wear OS app reads [autoPauseEnabled] but not the delay: Health
 * Services pauses on its own, with no delay to set. The delay stays in the
 * item, which Wear OS apps released before this one require.
 */
data class WatchSettings(
    val autoPauseEnabled: Boolean,
    val autoPauseDelaySeconds: Int,
    /** The units the phone app shows, `metric` or `imperial`; null when unknown. */
    val measurementSystem: String?,
    /** [WatchProtocol.KEY_SPLIT_INTERVALS] as Dart sent it; null when it sent none. */
    val splitIntervals: String? = null,
    /** [WatchProtocol.KEY_FAVORITE_ACTIVITY_TYPES] as Dart sent it; null when it sent none. */
    val favoriteActivityTypes: String? = null,
    /** The account signed in on the phone, which a watch workout started now belongs to; null while none is. */
    val account: WatchAccount? = null,
)

/** Maps the link state to a Dart `WatchLinkStatus` name. */
object WatchLinkState {
    fun status(
        isAvailable: Boolean,
        appNodesKnown: Boolean,
        appNodeReachable: Boolean,
        anyNodeConnected: Boolean,
    ): String =
        when {
            !isAvailable -> "unavailable"
            appNodeReachable -> "connected"
            appNodesKnown -> "disconnected"
            anyNodeConnected -> "appNotInstalled"
            else -> "unpaired"
        }
}

/**
 * Process-wide signal that a session landed in the inbox. The Data Layer
 * listener service may run without any Flutter engine; when one is attached
 * the channel registers here to forward the event to Dart.
 */
object WatchHandoffEvents {
    @Volatile
    var listener: (() -> Unit)? = null

    fun notifyHandoffReceived() {
        listener?.invoke()
    }

    /** Clears [expected] if it is still the registered listener (another engine's stays). */
    fun clearListener(expected: () -> Unit) {
        if (listener === expected) {
            listener = null
        }
    }
}

object WatchInbox {
    /** `noBackupFilesDir` keeps workout routes out of device backups. */
    fun create(context: Context): HandoffFileStore =
        HandoffFileStore(File(context.noBackupFilesDir, "watch_inbox"))
}

/**
 * Which published sessions a pull still has to download.
 *
 * A session over [com.endurain.endurain.watchlink.WatchProtocol.MAX_PAYLOAD_BYTES]
 * can never be stored, and the watch keeps publishing it until the phone
 * acknowledges it, so it is recorded as rejected instead of being read again
 * on every pull.
 */
object PendingHandoffs {
    /** An empty marker per rejected session, beside the inbox. */
    fun rejectedStore(context: Context): HandoffFileStore =
        HandoffFileStore(File(context.noBackupFilesDir, "watch_rejected"))

    fun reject(rejected: HandoffFileStore, sessionId: String) {
        rejected.save(ByteArray(0), sessionId)
    }

    /**
     * The [published] sessions that are neither [acknowledged], already in
     * [inbox], nor [rejected]. Forgets the rejection of a session the watch
     * no longer publishes.
     */
    fun select(
        published: List<String>,
        acknowledged: Set<String>,
        inbox: HandoffFileStore,
        rejected: HandoffFileStore,
    ): List<String> {
        val rejectedIds = rejected.entries().map { it.sessionId }.toSet()
        rejectedIds.filterNot { it in published }.forEach(rejected::remove)
        val stored = inbox.entries().map { it.sessionId }.toSet()
        return published.filter { it !in acknowledged && it !in stored && it !in rejectedIds }
    }
}
