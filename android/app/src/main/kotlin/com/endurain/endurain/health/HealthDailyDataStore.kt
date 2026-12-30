package com.endurain.endurain.health

import android.content.Context
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.records.HeartRateRecord
import androidx.health.connect.client.records.HydrationRecord
import androidx.health.connect.client.records.Record
import androidx.health.connect.client.records.SleepSessionRecord
import androidx.health.connect.client.records.StepsRecord
import androidx.health.connect.client.records.WeightRecord
import androidx.health.connect.client.records.metadata.DataOrigin
import androidx.health.connect.client.request.AggregateGroupByPeriodRequest
import androidx.health.connect.client.request.AggregateRequest
import androidx.health.connect.client.request.ReadRecordsRequest
import androidx.health.connect.client.time.TimeRangeFilter
import java.time.Instant
import java.time.LocalDate
import java.time.Period
import kotlin.reflect.KClass

/** A night whose heart rate is asked for, as the apps in [sources] measured it. */
data class HealthNight(val sources: Set<String>, val start: Instant, val end: Instant)

/** The heart rate of a night, in beats per minute. */
data class HealthNightHeartRate(val average: Long, val lowest: Long, val highest: Long)

/** The daily health data [HealthDailyDataChannel] reads. */
interface HealthDailyDataStore {
    val isAvailable: Boolean

    /**
     * The step total of each local day from [start] to [end], both included,
     * as Health Connect counts it: once where several apps counted the same
     * steps. A day without steps is left out.
     */
    suspend fun stepTotals(start: LocalDate, end: LocalDate): Map<LocalDate, Long>

    /** The heart rate of [night], or null when its apps measured none. */
    suspend fun heartRate(night: HealthNight): HealthNightHeartRate?

    /** When the oldest record of [kind] starts, or null when there is none. */
    suspend fun earliestSampleStart(kind: String): Instant?
}

/** [HealthDailyDataStore] over Health Connect. */
class HealthConnectDailyDataStore(private val context: Context) : HealthDailyDataStore {
    private val client get() = HealthConnectClient.getOrCreate(context)

    override val isAvailable
        get() = HealthConnectClient.getSdkStatus(context) == HealthConnectClient.SDK_AVAILABLE

    override suspend fun stepTotals(start: LocalDate, end: LocalDate): Map<LocalDate, Long> =
        client.aggregateGroupByPeriod(
            AggregateGroupByPeriodRequest(
                metrics = setOf(StepsRecord.COUNT_TOTAL),
                timeRangeFilter = TimeRangeFilter.between(
                    start.atStartOfDay(),
                    end.plusDays(1).atStartOfDay(),
                ),
                timeRangeSlicer = Period.ofDays(1),
            ),
        ).mapNotNull { day ->
            day.result[StepsRecord.COUNT_TOTAL]?.let { day.startTime.toLocalDate() to it }
        }.toMap()

    override suspend fun heartRate(night: HealthNight): HealthNightHeartRate? {
        val result = client.aggregate(
            AggregateRequest(
                metrics = setOf(HeartRateRecord.BPM_AVG, HeartRateRecord.BPM_MIN, HeartRateRecord.BPM_MAX),
                timeRangeFilter = TimeRangeFilter.between(night.start, night.end),
                dataOriginFilter = night.sources.map(::DataOrigin).toSet(),
            ),
        )
        return HealthNightHeartRate(
            average = result[HeartRateRecord.BPM_AVG] ?: return null,
            lowest = result[HeartRateRecord.BPM_MIN] ?: return null,
            highest = result[HeartRateRecord.BPM_MAX] ?: return null,
        )
    }

    override suspend fun earliestSampleStart(kind: String): Instant? {
        val type = RECORD_TYPES[kind] ?: return null
        val oldest = client.readRecords(
            ReadRecordsRequest(
                recordType = type,
                timeRangeFilter = TimeRangeFilter.after(Instant.EPOCH),
                ascendingOrder = true,
                pageSize = 1,
            ),
        ).records.firstOrNull()
        return when (oldest) {
            is StepsRecord -> oldest.startTime
            is SleepSessionRecord -> oldest.startTime
            is HydrationRecord -> oldest.startTime
            is WeightRecord -> oldest.time
            else -> null
        }
    }

    companion object {
        /** The record that makes a day of each kind, by the names Dart uses. */
        val RECORD_TYPES: Map<String, KClass<out Record>> = mapOf(
            "steps" to StepsRecord::class,
            "sleep" to SleepSessionRecord::class,
            "weight" to WeightRecord::class,
            "water" to HydrationRecord::class,
        )
    }
}
