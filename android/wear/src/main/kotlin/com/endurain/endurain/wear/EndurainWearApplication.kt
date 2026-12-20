package com.endurain.endurain.wear

import android.app.Application

class EndurainWearApplication : Application() {
    lateinit var phoneLink: PhoneLink
        private set

    lateinit var recorder: WorkoutRecorder
        private set

    lateinit var lastWorkout: LastWorkoutPreferences
        private set

    /** The settings the phone shares with the watch (auto-pause, units, splits, favorite activity types, account). */
    lateinit var phoneSettings: WatchSettingsPreferences
        private set

    override fun onCreate() {
        super.onCreate()
        ExerciseService.createNotificationChannel(this)
        phoneSettings = WatchSettingsPreferences(this)
        phoneLink = PhoneLink(this, phoneSettings)
        lastWorkout = LastWorkoutPreferences(this)
        recorder = WorkoutRecorder(this, phoneLink, lastWorkout, phoneSettings)
        phoneLink.republishPending()
        recorder.restoreUnfinishedRecording()
    }
}
