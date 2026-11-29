package com.endurain.endurain.activity

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * Runs the BLE vectors in test/fixtures/ble_*_vectors.json (wire format and
 * crank cadence derivation), which the Dart tests also run, so both decoders
 * agree.
 */
class BleSharedVectorsTest {

    @Test
    fun heartRateVectors() {
        val cases = SharedFixtures.load("ble_heart_rate_vectors.json").getJSONArray("cases")
        assertTrue(cases.length() > 0)
        for (i in 0 until cases.length()) {
            val spec = cases.getJSONObject(i)
            val actual = HeartRateGattClient.parseHeartRate(
                SharedFixtures.hexToBytes(spec.getString("hex")),
            )
            assertEquals(spec.getString("name"), expectedInt(spec, "bpm"), actual)
        }
    }

    @Test
    fun cyclingSpeedCadenceCrankVectors() {
        val cases = SharedFixtures.load("ble_cycling_speed_cadence_vectors.json")
            .getJSONArray("cases")
        assertTrue(cases.length() > 0)
        for (i in 0 until cases.length()) {
            val spec = cases.getJSONObject(i)
            val name = spec.getString("name")
            val actual = CadenceGattClient.parseCscCrank(
                SharedFixtures.hexToBytes(spec.getString("hex")),
            )
            assertEquals(name, expectedInt(spec, "crankRevolutions"), actual?.first)
            assertEquals(name, expectedInt(spec, "lastCrankEventTime"), actual?.second)
        }
    }

    @Test
    fun crankCadenceSequences() {
        val sequences = SharedFixtures.load("ble_cycling_speed_cadence_vectors.json")
            .getJSONArray("cadenceSequences")
        assertTrue(sequences.length() > 0)
        for (i in 0 until sequences.length()) {
            val sequence = sequences.getJSONObject(i)
            val calculator = CrankCadenceCalculator()
            val steps = sequence.getJSONArray("steps")
            for (j in 0 until steps.length()) {
                val step = steps.getJSONObject(j)
                // What CadenceGattClient does with each CSC notification.
                val actual = CadenceGattClient.parseCscCrank(
                    SharedFixtures.hexToBytes(step.getString("hex")),
                )?.let { (revolutions, eventTime) ->
                    calculator.onMeasurement(revolutions, eventTime, step.getLong("receivedAtMillis"))
                }
                assertEquals(
                    "${sequence.getString("name")} at ${step.getLong("receivedAtMillis")} ms",
                    expectedInt(step, "rpm"),
                    actual,
                )
            }
        }
    }

    @Test
    fun runningSpeedCadenceVectors() {
        val cases = SharedFixtures.load("ble_running_speed_cadence_vectors.json")
            .getJSONArray("cases")
        assertTrue(cases.length() > 0)
        for (i in 0 until cases.length()) {
            val spec = cases.getJSONObject(i)
            val actual = CadenceGattClient.parseRscCadenceSpm(
                SharedFixtures.hexToBytes(spec.getString("hex")),
            )
            assertEquals(spec.getString("name"), expectedInt(spec, "spm"), actual)
        }
    }

    @Test
    fun cyclingPowerVectors() {
        val cases = SharedFixtures.load("ble_cycling_power_vectors.json").getJSONArray("cases")
        assertTrue(cases.length() > 0)
        for (i in 0 until cases.length()) {
            val spec = cases.getJSONObject(i)
            val actual = CyclingPowerGattClient.parsePowerWatts(
                SharedFixtures.hexToBytes(spec.getString("hex")),
            )
            assertEquals(spec.getString("name"), expectedInt(spec, "watts"), actual)
        }
    }

    @Test
    fun heartRateRejectsTruncatedEnergyField() {
        assertNull(HeartRateGattClient.parseHeartRate(SharedFixtures.hexToBytes("083C00")))
    }

    private fun expectedInt(spec: org.json.JSONObject, key: String): Int? =
        if (spec.isNull(key)) null else spec.getInt(key)
}
