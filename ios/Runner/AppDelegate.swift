// Flutter's Objective-C headers carry no concurrency annotations; the engine
// calls this delegate and every channel handler on the main thread.
@preconcurrency import Flutter
import UIKit
import os

@main
@objc class AppDelegate: FlutterAppDelegate, @preconcurrency FlutterImplicitEngineDelegate {
  nonisolated private static let log = AppLogger.make(category: "AppDelegate")

  /// Strong reference so the native activity recorder channel outlives engine
  /// setup and keeps its method/event handlers registered.
  private var activityRecorderChannel: ActivityRecorderChannel?

  /// Strong reference for device-region settings queried by Flutter.
  private var deviceSettingsChannel: FlutterMethodChannel?

  /// Strong reference so the companion watch transport keeps its handlers.
  private var watchTransportChannel: WatchTransportChannel?

  /// Strong reference so Health Sync's heart rate series reader stays registered.
  private var heartRateSeriesChannel: HeartRateSeriesChannel?

  /// Strong reference so the automatic import's workout changes reader stays
  /// registered.
  private var healthWorkoutChangesChannel: HealthWorkoutChangesChannel?
  private var healthWorkoutSaveChannel: HealthWorkoutSaveChannel?

  /// Strong reference so the import's reader of daily health data stays
  /// registered.
  private var healthDailyDataChannel: HealthDailyDataChannel?

  /// Strong reference so the app's engine keeps running background health
  /// imports.
  private var healthBackgroundSyncChannel: HealthBackgroundSyncChannel?

  /// Imports new workouts on HealthKit background delivery and on the recheck
  /// task. Created at launch, where HealthKit expects the observer queries to
  /// be set up again and iOS the task handler registered, since either may be
  /// what launched the app.
  private var healthBackgroundSync: HealthBackgroundSync?

  /// The single activity recorder, created at launch so its location
  /// manager and delegate exist before iOS delivers the event a background
  /// relaunch was for, and handed to the recorder channel once the Flutter
  /// engine (which may start late, or not at all, in the background) is up.
  private var activityRecorder: CoreLocationActivityRecorder?

  /// The Live Activity of the recording, which follows every change to the
  /// durable session from launch on, and takes Flutter's metrics through the
  /// recorder channel.
  private var workoutLiveActivity: WorkoutLiveActivity?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    excludeHealthDataFromBackup()
    // A recording interrupted by termination continues as soon as the
    // process is back, whatever relaunched it: Core Location resuming the
    // live updates of the recorder's background activity session, or the
    // user. Core Location expects that session and the update stream to be
    // recreated during launch. The `.location` launch option is not used
    // because it is unreliable for scene-based apps. Resuming here rather
    // than when Dart attaches matters: a background relaunch has a short
    // execution window, and the durable store already holds everything
    // needed to continue. The recovery is the recorder pipeline's first
    // operation, so launch never waits on a disk read (see
    // `resumeAfterRelaunch`); it also brings the Live Activity in line with
    // the stored session, ending one left behind by a recording that is gone.
    let liveActivity = WorkoutLiveActivity()
    workoutLiveActivity = liveActivity
    let recorder = CoreLocationActivityRecorder(store: .shared)
    activityRecorder = recorder
    recorder.pipeline.onSessionChange = { [weak liveActivity] session in
      liveActivity?.sessionDidChange(session)
      RecordingNotices.sessionDidChange(session)
    }
    recorder.pipeline.onPointStored = { [weak liveActivity] point in
      liveActivity?.pointStored(point)
    }
    recorder.onRelaunched = { [weak liveActivity] session in
      await liveActivity?.countAfterRelaunch(session, store: .shared)
    }
    recorder.onInterrupted = RecordingNotices.postInterrupted
    recorder.resumeAfterRelaunch()
    // Activated before the engine so sessions the watch queued while the app
    // was closed land in the durable inbox as soon as they are delivered.
    WatchConnectivityBridge.shared.activate()
    let healthSync = HealthBackgroundSync()
    healthBackgroundSync = healthSync
    healthSync.registerRecheckTask()
    healthSync.startIfScheduled()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func excludeHealthDataFromBackup() {
    let support = WatchStorage.applicationSupportDirectory
    let directoryNames = ["activity_records", "endurain_private"]
    for directoryName in directoryNames {
      let directory = support.appendingPathComponent(directoryName, isDirectory: true)
      do {
        try FileManager.default.createDirectory(
          at: directory,
          withIntermediateDirectories: true
        )
        try WatchStorage.excludeFromBackup(directory)
      } catch {
        Self.log.error("Unable to exclude private storage from backup: \(error.localizedDescription, privacy: .private)")
      }
    }
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(
      forPlugin: "EndurainDeviceSettingsChannel"
    ) {
      let channel = FlutterMethodChannel(
        name: "endurain/device_settings",
        binaryMessenger: registrar.messenger()
      )
      channel.setMethodCallHandler { call, result in
        guard call.method == "getMeasurementSystem" else {
          result(FlutterMethodNotImplemented)
          return
        }
        result(Locale.current.measurementSystem == .metric ? "metric" : "imperial")
      }
      deviceSettingsChannel = channel
    }
    if let registrar = engineBridge.pluginRegistry.registrar(
      forPlugin: "EndurainWatchTransportChannel"
    ) {
      let channel = WatchTransportChannel()
      channel.register(with: registrar.messenger())
      watchTransportChannel = channel
    }
    if let registrar = engineBridge.pluginRegistry.registrar(
      forPlugin: "EndurainHeartRateSeriesChannel"
    ) {
      let channel = HeartRateSeriesChannel()
      channel.register(with: registrar.messenger())
      heartRateSeriesChannel = channel
    }
    if let registrar = engineBridge.pluginRegistry.registrar(
      forPlugin: "EndurainHealthWorkoutChangesChannel"
    ) {
      let channel = HealthWorkoutChangesChannel()
      channel.register(with: registrar.messenger())
      healthWorkoutChangesChannel = channel
    }
    if let registrar = engineBridge.pluginRegistry.registrar(
      forPlugin: "EndurainHealthWorkoutSaveChannel"
    ) {
      let channel = HealthWorkoutSaveChannel()
      channel.register(with: registrar.messenger())
      healthWorkoutSaveChannel = channel
    }
    if let registrar = engineBridge.pluginRegistry.registrar(
      forPlugin: "EndurainHealthDailyDataChannel"
    ) {
      let channel = HealthDailyDataChannel()
      channel.register(with: registrar.messenger())
      healthDailyDataChannel = channel
    }
    if let healthSync = healthBackgroundSync,
      let registrar = engineBridge.pluginRegistry.registrar(
        forPlugin: "EndurainHealthBackgroundSyncChannel"
      )
    {
      let channel = HealthBackgroundSyncChannel(
        setScheduled: { [weak healthSync] imports in
          try await healthSync?.setScheduled(imports)
        },
        scheduleRecheck: { [weak healthSync] date in
          try healthSync?.scheduleRecheck(at: date)
        },
        onListen: { [weak healthSync] channel in
          healthSync?.listen(channel)
        },
        // Only a headless engine reports a finished run.
        onFinished: { _ in }
      )
      channel.register(with: registrar.messenger())
      healthBackgroundSyncChannel = channel
    }
    if let registrar = engineBridge.pluginRegistry.registrar(
      forPlugin: "EndurainActivityRecorderChannel"
    ) {
      let channel = ActivityRecorderChannel(
        store: .shared,
        recorder: activityRecorder,
        liveActivity: workoutLiveActivity
      )
      channel.register(with: registrar.messenger())
      activityRecorderChannel = channel
    }
  }
}
