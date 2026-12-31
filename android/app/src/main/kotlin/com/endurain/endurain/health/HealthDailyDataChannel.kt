package com.endurain.endurain.health

import android.content.Context
import android.health.connect.HealthConnectException
import android.os.Build
import android.os.RemoteException
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import java.time.DateTimeException
import java.time.Instant
import java.time.LocalDate
import kotlin.coroutines.cancellation.CancellationException
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/**
 * Reads for Dart what the `health` plugin cannot give for the import of daily
 * health data. Mirrors `health_daily_data_channel.dart`; both are tested
 * against `test/fixtures/health_daily_data.json`.
 *
 * - `stepTotals` replies `{yyyy-mm-dd: steps}` for the local days asked for.
 *   The plugin adds up intervals of a fixed length, which are not days when
 *   the clocks change.
 * - `heartRates` replies, for each night asked for, `{average, lowest,
 *   highest}` or null. The plugin has no aggregate by app.
 * - `earliestSampleStart` replies when the oldest data of the kinds asked for
 *   starts, or null. A kind the app may not read counts as having none.
 *
 * Flutter calls the handler on the main thread; Health Connect is asked on
 * [ioDispatcher].
 */
class HealthDailyDataChannel(
    private val store: HealthDailyDataStore,
    private val scope: CoroutineScope = CoroutineScope(SupervisorJob() + Dispatchers.Main),
    private val ioDispatcher: CoroutineDispatcher = Dispatchers.IO,
) : MethodChannel.MethodCallHandler {
    constructor(context: Context) : this(HealthConnectDailyDataStore(context))

    private var channel: MethodChannel? = null

    fun register(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, CHANNEL_NAME).also {
            it.setMethodCallHandler(this)
        }
    }

    fun unregister() {
        channel?.setMethodCallHandler(null)
        channel = null
        scope.cancel()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            METHOD_STEP_TOTALS -> {
                val start = call.day(KEY_START_DAY)
                val end = call.day(KEY_END_DAY)
                if (start == null || end == null || end < start) return result.invalidArgument()
                reply(result) {
                    store.stepTotals(start, end).mapKeys { (day, _) -> day.toString() }
                }
            }
            METHOD_HEART_RATES -> {
                val nights = call.argument<List<*>>(KEY_NIGHTS)?.map(::night)
                if (nights == null || null in nights) return result.invalidArgument()
                reply(result) { nights.filterNotNull().map { store.heartRate(it)?.toReply() } }
            }
            METHOD_EARLIEST_SAMPLE_START -> {
                val kinds = call.argument<List<*>>(KEY_KINDS)?.filterIsInstance<String>()
                    ?: return result.invalidArgument()
                reply(result) { kinds.mapNotNull { earliestStart(it) }.minOrNull()?.toEpochMilli() }
            }
            else -> result.notImplemented()
        }
    }

    private suspend fun earliestStart(kind: String): Instant? = try {
        store.earliestSampleStart(kind)
    } catch (error: Exception) {
        if (errorCode(error) != ERROR_PERMISSION_DENIED) throw error
        null
    }

    private fun reply(result: MethodChannel.Result, read: suspend () -> Any?) {
        if (!store.isAvailable) {
            result.error(ERROR_NOT_SUPPORTED, null, null)
            return
        }
        scope.launch {
            try {
                result.success(withContext(ioDispatcher) { read() })
            } catch (error: CancellationException) {
                throw error
            } catch (error: Exception) {
                result.error(errorCode(error), error.message, null)
            }
        }
    }

    private fun MethodCall.day(key: String): LocalDate? = try {
        argument<String>(key)?.let(LocalDate::parse)
    } catch (_: DateTimeException) {
        null
    }

    private fun night(raw: Any?): HealthNight? {
        val night = raw as? Map<*, *> ?: return null
        val start = (night[KEY_START_MS] as? Number)?.toLong() ?: return null
        val end = (night[KEY_END_MS] as? Number)?.toLong() ?: return null
        val sources = (night[KEY_SOURCES] as? List<*>)?.filterIsInstance<String>().orEmpty()
        // Without a source Health Connect would answer for every app together.
        if (end <= start || sources.isEmpty()) return null
        return HealthNight(sources.toSet(), Instant.ofEpochMilli(start), Instant.ofEpochMilli(end))
    }

    private fun HealthNightHeartRate.toReply() = mapOf(
        KEY_AVERAGE to average,
        KEY_LOWEST to lowest,
        KEY_HIGHEST to highest,
    )

    private fun MethodChannel.Result.invalidArgument() =
        error(ERROR_INVALID_ARGUMENT, "Malformed arguments", null)

    companion object {
        const val CHANNEL_NAME = "endurain/health_daily_data"
        const val METHOD_STEP_TOTALS = "stepTotals"
        const val METHOD_HEART_RATES = "heartRates"
        const val METHOD_EARLIEST_SAMPLE_START = "earliestSampleStart"
        const val KEY_START_DAY = "startDay"
        const val KEY_END_DAY = "endDay"
        const val KEY_NIGHTS = "nights"
        const val KEY_SOURCES = "sources"
        const val KEY_START_MS = "startMs"
        const val KEY_END_MS = "endMs"
        const val KEY_AVERAGE = "average"
        const val KEY_LOWEST = "lowest"
        const val KEY_HIGHEST = "highest"
        const val KEY_KINDS = "kinds"

        /** The codes the `health` plugin uses, so Dart maps them the same way. */
        const val ERROR_RATE_LIMIT_EXCEEDED = "RATE_LIMIT_EXCEEDED"
        const val ERROR_PERMISSION_DENIED = "PERMISSION_DENIED"
        const val ERROR_INVALID_ARGUMENT = "INVALID_ARGUMENT"
        const val ERROR_NOT_SUPPORTED = "NOT_SUPPORTED"
        const val ERROR_UNAVAILABLE = "UNAVAILABLE"
        const val ERROR_HEALTH = "HEALTH_ERROR"

        /**
         * The code for a failed read. Health Connect reports its reason in a
         * [HealthConnectException] among the causes since Android 14; the app
         * for earlier versions tells a used-up quota only in the message.
         */
        fun errorCode(error: Throwable): String {
            val causes = generateSequence(error) { it.cause }.take(MAX_CAUSES).toList()
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                val code = causes.firstNotNullOfOrNull { (it as? HealthConnectException)?.errorCode }
                if (code != null) return errorCode(code)
            }
            val overQuota = causes.any { cause ->
                val message = cause.message.orEmpty().lowercase()
                "quota exceeded" in message || "rate limit" in message
            }
            return when {
                overQuota -> ERROR_RATE_LIMIT_EXCEEDED
                error is SecurityException -> ERROR_PERMISSION_DENIED
                error is RemoteException || error is IOException -> ERROR_UNAVAILABLE
                else -> ERROR_HEALTH
            }
        }

        private fun errorCode(healthConnectCode: Int): String = when (healthConnectCode) {
            HealthConnectException.ERROR_RATE_LIMIT_EXCEEDED -> ERROR_RATE_LIMIT_EXCEEDED
            HealthConnectException.ERROR_SECURITY -> ERROR_PERMISSION_DENIED
            HealthConnectException.ERROR_IO,
            HealthConnectException.ERROR_REMOTE,
            HealthConnectException.ERROR_DATA_SYNC_IN_PROGRESS,
            -> ERROR_UNAVAILABLE
            else -> ERROR_HEALTH
        }

        private const val MAX_CAUSES = 10
    }
}
