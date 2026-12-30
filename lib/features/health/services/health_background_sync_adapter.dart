import 'package:flutter/services.dart';

/// Channel name, methods and arguments shared with the native background
/// trigger of automatic health import: `HealthBackgroundSyncChannel.kt`
/// (WorkManager) and `HealthBackgroundSyncChannel.swift` (HealthKit
/// background delivery, and a background app refresh task for held-back
/// workouts).
class HealthBackgroundSyncChannelContract {
  const HealthBackgroundSyncChannelContract._();

  static const String channelName = 'endurain/health_background_sync';

  /// Dart → native: sets what the background trigger runs for
  /// ([argWorkouts], [argDailyData]); it is off when neither is set.
  static const String setScheduled = 'setScheduled';

  /// Dart → native, iOS only: run one background sync once [argAt] has
  /// passed, for the workouts the last pass held back. Replaces an earlier
  /// request; ignored while the background trigger is off. Android never
  /// holds a workout back (see `HealthWorkout.routeMayArrive`), so it does
  /// not implement this method.
  static const String scheduleRecheck = 'scheduleRecheck';

  /// Dart → native: this engine runs the background syncs started while it
  /// is up (the app engine, once its Dart side is ready).
  static const String listen = 'listen';

  /// Native → Dart, on a listening engine: run one sync and reply whether it
  /// succeeded.
  static const String run = 'run';

  /// Dart → native, from the headless engine started for one sync: the sync
  /// finished ([argSucceeded]), so the engine can be destroyed.
  static const String reportFinished = 'reportFinished';

  static const String argWorkouts = 'workouts';
  static const String argDailyData = 'dailyData';
  static const String argSucceeded = 'succeeded';

  /// Milliseconds since the Unix epoch.
  static const String argAt = 'at';

  // Error codes.
  static const String errorInvalidArguments = 'invalid_arguments';
  static const String errorScheduleFailed = 'schedule_failed';
}

/// The native trigger that runs automatic health import while the app is not
/// in the foreground: periodic WorkManager work on Android, HealthKit
/// background delivery of new workouts, sleep and weight on iOS.
abstract interface class HealthBackgroundSyncAdapter {
  /// Has the platform run background syncs for new [workouts] and new
  /// [dailyData]; the trigger is off when neither is set. Idempotent.
  Future<void> setScheduled({required bool workouts, required bool dailyData});

  /// Asks the platform to run one background sync once [at] has passed, for
  /// the workouts the last pass held back. Replaces an earlier request.
  /// Only iOS holds workouts back.
  Future<void> scheduleRecheck(DateTime at);

  /// Runs [run] for every background sync the platform starts while this
  /// engine is up, instead of starting a headless engine for it.
  Future<void> listen(Future<bool> Function() run);

  /// Tells the platform that the sync this headless engine was started for
  /// has finished.
  Future<void> reportFinished({required bool succeeded});
}

/// [HealthBackgroundSyncAdapter] over the shared method channel.
class MethodChannelHealthBackgroundSyncAdapter
    implements HealthBackgroundSyncAdapter {
  const MethodChannelHealthBackgroundSyncAdapter({
    MethodChannel channel = const MethodChannel(
      HealthBackgroundSyncChannelContract.channelName,
    ),
  }) : _channel = channel;

  final MethodChannel _channel;

  @override
  Future<void> setScheduled({required bool workouts, required bool dailyData}) {
    return _channel.invokeMethod<void>(
      HealthBackgroundSyncChannelContract.setScheduled,
      {
        HealthBackgroundSyncChannelContract.argWorkouts: workouts,
        HealthBackgroundSyncChannelContract.argDailyData: dailyData,
      },
    );
  }

  @override
  Future<void> scheduleRecheck(DateTime at) {
    return _channel.invokeMethod<void>(
      HealthBackgroundSyncChannelContract.scheduleRecheck,
      {HealthBackgroundSyncChannelContract.argAt: at.millisecondsSinceEpoch},
    );
  }

  @override
  Future<void> listen(Future<bool> Function() run) {
    _channel.setMethodCallHandler((call) async {
      if (call.method != HealthBackgroundSyncChannelContract.run) {
        throw MissingPluginException();
      }
      return run();
    });
    return _channel.invokeMethod<void>(
      HealthBackgroundSyncChannelContract.listen,
    );
  }

  @override
  Future<void> reportFinished({required bool succeeded}) {
    return _channel.invokeMethod<void>(
      HealthBackgroundSyncChannelContract.reportFinished,
      {HealthBackgroundSyncChannelContract.argSucceeded: succeeded},
    );
  }
}

/// [HealthBackgroundSyncAdapter] for platforms without a background trigger
/// (desktop, web, the test host): nothing runs in the background.
class UnsupportedHealthBackgroundSyncAdapter
    implements HealthBackgroundSyncAdapter {
  const UnsupportedHealthBackgroundSyncAdapter();

  @override
  Future<void> setScheduled({
    required bool workouts,
    required bool dailyData,
  }) async {}

  @override
  Future<void> scheduleRecheck(DateTime at) async {}

  @override
  Future<void> listen(Future<bool> Function() run) async {}

  @override
  Future<void> reportFinished({required bool succeeded}) async {}
}
