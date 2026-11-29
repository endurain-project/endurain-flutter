package com.endurain.endurain.wear

import org.json.JSONArray
import org.json.JSONObject
import java.io.File

/**
 * Loads the cross-platform JSON vectors in `test/fixtures/` that the Dart,
 * Kotlin and Swift tests all run, so the duplicated logic cannot drift.
 */
internal object SharedFixtures {
    /** Gradle's working directory is android/wear; walk up to the repo root. */
    fun load(name: String): JSONObject {
        var dir: File? = File(System.getProperty("user.dir")!!).absoluteFile
        while (dir != null) {
            val candidate = File(dir, "test/fixtures/$name")
            if (candidate.isFile) return JSONObject(candidate.readText())
            dir = dir.parentFile
        }
        throw AssertionError("$name not found under test/fixtures")
    }
}

/** The objects of the array at [key]. */
internal fun JSONObject.objects(key: String): List<JSONObject> {
    val array = getJSONArray(key)
    return (0 until array.length()).map { array.getJSONObject(it) }
}

/** The value at [key], or null when it is missing or JSON null. */
internal fun JSONObject.optionalString(key: String): String? = if (isNull(key)) null else getString(key)

internal fun JSONObject.optionalDouble(key: String): Double? = if (isNull(key)) null else getDouble(key)

/**
 * [json] as plain maps, lists and values with every number as a Double, so
 * two documents compare equal when they hold the same values, however each
 * writer spelled a number (4 or 4.0).
 */
internal fun plainJson(json: Any?): Any? =
    when (json) {
        null, JSONObject.NULL -> null
        is JSONObject -> json.keys().asSequence().associateWith { plainJson(json.get(it)) }
        is JSONArray -> (0 until json.length()).map { plainJson(json.get(it)) }
        is Number -> json.toDouble()
        else -> json
    }
