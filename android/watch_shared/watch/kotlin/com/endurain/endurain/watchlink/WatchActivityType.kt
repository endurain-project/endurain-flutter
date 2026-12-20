package com.endurain.endurain.watchlink

import org.json.JSONArray
import org.json.JSONException

/** The section an activity type is listed under, mirroring the Dart `ActivityTypeGroup`. */
enum class WatchActivityTypeGroup {
    RUNNING,
    CYCLING,
    WALKING,
    WATER,
    WINTER,
    OTHER,
}

/**
 * Activity types the watch can record, by their Endurain API value: every
 * type of the Dart `ActivityType`, in its declaration order, which is the
 * order the lists show them in, grouped as [group] says.
 */
enum class WatchActivityType(val apiValue: String, val group: WatchActivityTypeGroup) {
    RUN("run", WatchActivityTypeGroup.RUNNING),
    TRAIL_RUN("trail_run", WatchActivityTypeGroup.RUNNING),
    TRACK_RUN("track_run", WatchActivityTypeGroup.RUNNING),
    RIDE("ride", WatchActivityTypeGroup.CYCLING),
    GRAVEL_RIDE("gravel_ride", WatchActivityTypeGroup.CYCLING),
    MTB_RIDE("mtb_ride", WatchActivityTypeGroup.CYCLING),
    COMMUTING_RIDE("commuting_ride", WatchActivityTypeGroup.CYCLING),
    EBIKE_RIDE("ebike_ride", WatchActivityTypeGroup.CYCLING),
    EBIKE_MOUNTAIN_RIDE("ebike_mountain_ride", WatchActivityTypeGroup.CYCLING),
    WALK("walk", WatchActivityTypeGroup.WALKING),
    HIKE("hike", WatchActivityTypeGroup.WALKING),
    SNOW_SHOEING("snow_shoeing", WatchActivityTypeGroup.WALKING),
    SAILING("sailing", WatchActivityTypeGroup.WATER),
    ROWING("rowing", WatchActivityTypeGroup.WATER),
    KAYAKING("kayaking", WatchActivityTypeGroup.WATER),
    STAND_UP_PADDLING("stand_up_paddling", WatchActivityTypeGroup.WATER),
    SURF("surf", WatchActivityTypeGroup.WATER),
    WINDSURF("windsurf", WatchActivityTypeGroup.WATER),
    OPEN_WATER_SWIMMING("open_water_swimming", WatchActivityTypeGroup.WATER),
    ALPINE_SKI("alpine_ski", WatchActivityTypeGroup.WINTER),
    NORDIC_SKI("nordic_ski", WatchActivityTypeGroup.WINTER),
    SNOWBOARD("snowboard", WatchActivityTypeGroup.WINTER),
    ICE_SKATE("ice_skate", WatchActivityTypeGroup.WINTER),
    INLINE_SKATING("inline_skating", WatchActivityTypeGroup.OTHER),
    OTHER("other", WatchActivityTypeGroup.OTHER),
    ;

    /**
     * Whether this is an activity on foot, the Dart `ActivityType.isOnFoot`:
     * the running and walking types, snowshoeing included. A workout on foot
     * shows pace rather than speed.
     */
    val isOnFoot: Boolean
        get() = group == WatchActivityTypeGroup.RUNNING || group == WatchActivityTypeGroup.WALKING

    companion object {
        fun fromApiValue(value: String?): WatchActivityType? = entries.firstOrNull { it.apiValue == value }
    }
}

/**
 * The four activity types the start screen lists first, as the phone's
 * settings key `WatchProtocol.KEY_FAVORITE_ACTIVITY_TYPES` names them, read
 * as the Dart `FavoriteActivityTypes.fromJsonString` reads them.
 */
object WatchFavoriteActivityTypes {
    const val COUNT = 4

    /** The favorites before the phone names any, and the ones that fill up a shorter list. */
    val DEFAULTS =
        listOf(WatchActivityType.RUN, WatchActivityType.RIDE, WatchActivityType.WALK, WatchActivityType.HIKE)

    /**
     * Exactly [COUNT] types from [payload], a JSON array of API values: the
     * known values in order, each once, then the [DEFAULTS] not listed yet.
     * A payload that is missing, is not JSON or is not an array names none;
     * entries that are not strings are skipped.
     */
    fun resolve(payload: String?): List<WatchActivityType> {
        val entries =
            payload?.let {
                try {
                    JSONArray(it)
                } catch (_: JSONException) {
                    null
                }
            } ?: return DEFAULTS
        val named = (0 until entries.length()).mapNotNull { WatchActivityType.fromApiValue(entries.get(it) as? String) }
        return (named + DEFAULTS).distinct().take(COUNT)
    }
}
