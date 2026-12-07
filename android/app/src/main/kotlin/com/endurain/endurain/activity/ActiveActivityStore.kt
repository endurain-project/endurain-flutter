package com.endurain.endurain.activity

import android.content.Context
import android.util.AtomicFile
import java.io.File
import org.json.JSONObject

/**
 * App-private, file-backed store for the single active recording.
 *
 * Mirrors the Dart `FileActiveActivityStore` layout so either recorder can
 * recover state written by the other:
 *
 * ```
 * <filesDir>/activity_records/active/session.json
 * <filesDir>/activity_records/active/points.jsonl
 * ```
 *
 * On Android `path_provider`'s application-support directory resolves to
 * `context.filesDir`, so this path matches the Dart store exactly. All files
 * live in app-private storage; nothing is written to shared/public storage.
 */
class ActiveActivityStore private constructor(appContext: Context) {
    private val rootDir = File(appContext.filesDir, ROOT_DIR)
    private val activeDir = File(rootDir, ACTIVE_DIR)
    private val sessionFile = File(activeDir, SESSION_FILE)
    private val atomicSessionFile = AtomicFile(sessionFile)
    private val pointsFile = File(activeDir, POINTS_FILE)
    private val pointsLog = ActivePointsLog(pointsFile)
    private val announcementFile = File(activeDir, ANNOUNCEMENT_FILE)
    private val atomicAnnouncementFile = AtomicFile(announcementFile)
    private val lock = Any()

    /**
     * The last session parsed from or written to [sessionFile], with the file
     * stamp it corresponds to. Every fix reads the session, so this saves a
     * disk read and JSON parse per fix. All writers go through this store
     * (the service and the channel share this singleton), and a stamp that no
     * longer matches the file (removed or changed behind the store's back)
     * discards the copy. Guarded by [lock].
     */
    private var cachedSession: CachedSession? = null

    private class CachedSession(
        val session: ActiveActivitySessionData,
        val lastModified: Long,
        val length: Long,
    )

    fun saveSession(session: ActiveActivitySessionData) {
        synchronized(lock) {
            ensureDir()
            var output: java.io.FileOutputStream? = null
            try {
                output = atomicSessionFile.startWrite()
                output.write(session.toJson().toString().toByteArray(Charsets.UTF_8))
                output.fd.sync()
                atomicSessionFile.finishWrite(output)
                cachedSession = CachedSession(session, sessionFile.lastModified(), sessionFile.length())
            } catch (error: Exception) {
                cachedSession = null
                output?.let { atomicSessionFile.failWrite(it) }
                throw error
            }
        }
    }

    /**
     * Atomically rewrites the stored session from its current value.
     *
     * The recorder thread, the channel's I/O thread and the service commands
     * all change the session, so a read-modify-write done outside this lock
     * could overwrite another writer's newer status. [transform] sees the
     * latest session and returns the replacement, or `null` to leave it
     * untouched (for example when the status it wanted to change moved on).
     * Returns the saved session, or `null` when nothing was written.
     */
    fun updateSession(
        transform: (ActiveActivitySessionData) -> ActiveActivitySessionData?,
    ): ActiveActivitySessionData? {
        synchronized(lock) {
            val current = loadSession() ?: return null
            val updated = transform(current) ?: return null
            saveSession(updated)
            return updated
        }
    }

    fun loadSession(): ActiveActivitySessionData? {
        synchronized(lock) {
            cachedSession?.let { cached ->
                if (sessionFile.exists() &&
                    sessionFile.lastModified() == cached.lastModified &&
                    sessionFile.length() == cached.length
                ) {
                    return cached.session
                }
                cachedSession = null
            }
            return try {
                val parsed = atomicSessionFile.openRead().bufferedReader().use { reader ->
                    ActiveActivitySessionData.fromJson(JSONObject(reader.readText()))
                }
                if (parsed != null) {
                    cachedSession = CachedSession(
                        parsed,
                        sessionFile.lastModified(),
                        sessionFile.length(),
                    )
                }
                parsed ?: pointsLog.orphanedSession()
            } catch (_: Exception) {
                pointsLog.orphanedSession()
            }
        }
    }

    fun hasRecoverableData(): Boolean {
        synchronized(lock) {
            return activeDir.listFiles()?.isNotEmpty() == true
        }
    }

    /**
     * Appends [points] only while the stored session is still [sessionId], and
     * returns whether it did. The recorder thread reads the session, then
     * appends later; a discard that cleared the store in between must not get
     * its points file (and with it an orphaned session) recreated.
     */
    fun appendPoints(sessionId: String, points: List<RecordedActivityPointData>): Boolean {
        if (points.isEmpty()) {
            return false
        }
        synchronized(lock) {
            if (loadSession()?.localSessionId != sessionId) {
                return false
            }
            ensureDir()
            pointsLog.append(points)
            return true
        }
    }

    /**
     * Reads up to [limit] stored points, skipping the first [sinceOffset]
     * valid points.
     *
     * Malformed lines are ignored and do not advance the offset, matching the
     * iOS store's drain semantics.
     */
    fun readPoints(sinceOffset: Int = 0, limit: Int = Int.MAX_VALUE): List<RecordedActivityPointData> {
        synchronized(lock) {
            return pointsLog.read(sinceOffset, limit)
        }
    }

    /** Counts only valid, parseable points so callers can compute offsets. */
    fun pointCount(): Int {
        synchronized(lock) {
            return pointsLog.count()
        }
    }

    /** Returns the last valid point for segment-gap recovery after restart. */
    fun lastPoint(): RecordedActivityPointData? {
        synchronized(lock) {
            return pointsLog.last()
        }
    }

    /** Removes all active-recording files. */
    fun clear() {
        synchronized(lock) {
            cachedSession = null
            if (activeDir.exists()) {
                activeDir.deleteRecursively()
            }
        }
    }

    /**
     * Persists the audio-announcement config + progress for the active
     * recording. Lives inside the same active-recording directory as the
     * session/points files, so [clear] removes it too and [hasRecoverableData]
     * keeps working unchanged.
     */
    fun saveAnnouncementState(state: AnnouncementStateData) {
        synchronized(lock) {
            // A teardown flush that lands after a discard must not leave an
            // announcement file behind as recoverable data.
            if (!sessionFile.exists()) {
                return
            }
            var output: java.io.FileOutputStream? = null
            try {
                output = atomicAnnouncementFile.startWrite()
                output.write(state.toJson().toString().toByteArray(Charsets.UTF_8))
                output.fd.sync()
                atomicAnnouncementFile.finishWrite(output)
            } catch (error: Exception) {
                output?.let { atomicAnnouncementFile.failWrite(it) }
                throw error
            }
        }
    }

    /** Returns the persisted announcement state, or `null` when absent/corrupt. */
    fun loadAnnouncementState(): AnnouncementStateData? {
        synchronized(lock) {
            return try {
                atomicAnnouncementFile.openRead().bufferedReader().use { reader ->
                    AnnouncementStateData.fromJson(JSONObject(reader.readText()))
                }
            } catch (_: Exception) {
                null
            }
        }
    }

    private fun ensureDir() {
        if (!activeDir.exists()) {
            activeDir.mkdirs()
        }
    }

    companion object {
        const val ROOT_DIR = "activity_records"
        const val ACTIVE_DIR = "active"
        const val SESSION_FILE = "session.json"
        const val POINTS_FILE = "points.jsonl"
        const val ANNOUNCEMENT_FILE = "announcement.json"

        @Volatile
        private var instance: ActiveActivityStore? = null

        /** Process-wide singleton so the service and channel share one lock. */
        fun of(context: Context): ActiveActivityStore {
            return instance ?: synchronized(this) {
                instance ?: ActiveActivityStore(context.applicationContext)
                    .also { instance = it }
            }
        }
    }
}
