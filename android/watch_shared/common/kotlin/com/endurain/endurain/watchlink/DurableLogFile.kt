package com.endurain.endurain.watchlink

import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.io.RandomAccessFile

/**
 * Appends [payload] to the line-per-record [file] and syncs it to disk before
 * returning. A crash can cut the last line short; it is ended first, or the
 * payload's first record would be glued onto it and lost with it on load.
 * Used by the phone's active-session points log and the Wear OS workout
 * recording.
 *
 * All or nothing: if writing or syncing the payload fails, the file is cut
 * back to its length before the payload (keeping the newline that ended a
 * cut line) and the original error is thrown, so a caller that keeps the
 * batch and retries never writes a line twice. A failure of that cut is
 * attached to the original error as suppressed. [writePayload] is the seam
 * tests use to fail a write part-way.
 */
@Throws(IOException::class)
internal fun appendLogData(
    file: File,
    payload: ByteArray,
    writePayload: (RandomAccessFile, ByteArray) -> Unit = { log, bytes -> log.write(bytes) },
) {
    RandomAccessFile(file, "rw").use { log ->
        val end = log.length()
        if (end > 0) {
            log.seek(end - 1)
            if (log.read() != NEWLINE) {
                log.write(NEWLINE)
            }
        }
        val payloadStart = log.length()
        try {
            log.seek(payloadStart)
            writePayload(log, payload)
            log.fd.sync()
        } catch (error: IOException) {
            try {
                log.setLength(payloadStart)
            } catch (truncateError: IOException) {
                error.addSuppressed(truncateError)
            }
            throw error
        }
    }
}

/**
 * Replaces [file] with [payload]: the bytes go to `<name>.tmp`, are synced to
 * disk, and the temporary file is renamed onto [file]. A crash or power loss
 * leaves either the previous file or the complete new one, never a torn one.
 * On failure the temporary file is deleted and [file] keeps its old content.
 */
@Throws(IOException::class)
internal fun writeFileAtomically(file: File, payload: ByteArray) {
    val temporary = File(file.parentFile, "${file.name}.tmp")
    try {
        FileOutputStream(temporary).use { stream ->
            stream.write(payload)
            stream.fd.sync()
        }
        if (!temporary.renameTo(file)) {
            throw IOException("Could not replace ${file.name}")
        }
    } catch (error: IOException) {
        temporary.delete()
        throw error
    }
}

private const val NEWLINE = '\n'.code
