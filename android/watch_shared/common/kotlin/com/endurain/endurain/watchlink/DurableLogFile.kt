package com.endurain.endurain.watchlink

import java.io.File
import java.io.IOException
import java.io.RandomAccessFile

/**
 * Appends [payload] to the line-per-record [file] and syncs it to disk before
 * returning. A crash can cut the last line short; it is ended first, or the
 * payload's first record would be glued onto it and lost with it on load.
 * Used by the phone's active-session points log and the Wear OS workout
 * recording.
 */
@Throws(IOException::class)
internal fun appendLogData(file: File, payload: ByteArray) {
    RandomAccessFile(file, "rw").use { log ->
        val end = log.length()
        if (end > 0) {
            log.seek(end - 1)
            if (log.read() != NEWLINE) {
                log.write(NEWLINE)
            }
        }
        log.seek(log.length())
        log.write(payload)
        log.fd.sync()
    }
}

private const val NEWLINE = '\n'.code
