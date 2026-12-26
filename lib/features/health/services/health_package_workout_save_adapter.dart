import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health/models/health_workout_save.dart';
import 'package:endurain/features/health/services/health_plugin_setup.dart';
import 'package:endurain/features/health/services/health_workout_save_adapter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:health/health.dart';

/// The method channel that saves a workout natively. Mirrored by
/// `HealthWorkoutSaveChannel.swift` (`ios/Runner/Health`) and
/// `HealthWorkoutSaveChannel.kt` (`android/app`), and pinned by
/// test/fixtures/health_workout_save.json.
abstract final class HealthWorkoutSaveChannelContract {
  static const String channelName = 'endurain/health_workout_save';
  static const String saveMethod = 'saveWorkout';

  /// Bumped with every change to the payload below.
  static const int payloadVersion = 1;

  /// Error codes the native side replies with.
  static const String notAuthorizedError = 'PERMISSION_DENIED';
  static const String unavailableError = 'NOT_SUPPORTED';

  /// The arguments of [saveMethod]. Times are milliseconds since the epoch;
  /// lists are flat: `pauses` holds `[startMs, endMs, ...]`, `route`
  /// `[timeMs, latitude, longitude, elevation, ...]` with NaN for a missing
  /// elevation, and `heartRate` `[timeMs, bpm, ...]`.
  static Map<String, Object?> encode(HealthWorkoutSave workout) => {
    'version': payloadVersion,
    'id': workout.id,
    'activityType': workout.activityType,
    'startMs': workout.start.millisecondsSinceEpoch,
    'endMs': workout.end.millisecondsSinceEpoch,
    'distanceMeters': workout.distanceMeters,
    'pauses': Int64List.fromList([
      for (final pause in workout.pauses) ...[
        pause.start.millisecondsSinceEpoch,
        pause.end.millisecondsSinceEpoch,
      ],
    ]),
    'route': Float64List.fromList([
      for (final point in workout.route) ...[
        point.time.millisecondsSinceEpoch.toDouble(),
        point.latitude,
        point.longitude,
        point.elevationMeters ?? double.nan,
      ],
    ]),
    'heartRate': Float64List.fromList([
      for (final sample in workout.heartRate) ...[
        sample.time.millisecondsSinceEpoch.toDouble(),
        sample.bpm.toDouble(),
      ],
    ]),
  };
}

/// [HealthWorkoutSaveAdapter] that reads heart rate through the `health`
/// plugin, and saves through
/// [HealthWorkoutSaveChannelContract].
///
/// The plugin cannot save a workout with its route, pauses and samples as one
/// workout that a later save replaces, so the save runs natively.
class HealthPackageWorkoutSaveAdapter implements HealthWorkoutSaveAdapter {
  HealthPackageWorkoutSaveAdapter({
    Health? health,
    MethodChannel channel = const MethodChannel(
      HealthWorkoutSaveChannelContract.channelName,
    ),
  }) : _health = health ?? Health(),
       _channel = channel;

  final Health _health;
  final MethodChannel _channel;
  late final HealthPluginSetup _setup = HealthPluginSetup(_health);

  @override
  Future<bool> isAvailable() async {
    if (defaultTargetPlatform == TargetPlatform.iOS) return true;
    final status = await _health.getHealthConnectSdkStatus();
    // The plugin replies null when the check itself failed.
    if (status == null) {
      throw const AppException(AppErrorCode.healthUnavailable);
    }
    return status == HealthConnectSdkStatus.sdkAvailable;
  }

  @override
  Future<bool> hasHeartRate({
    required DateTime start,
    required DateTime end,
  }) async {
    await _setup.ensureConfigured();
    final readings = await _health.getHealthDataFromTypes(
      types: const [HealthDataType.HEART_RATE],
      startTime: start,
      endTime: end,
      limit: 1,
    );
    return readings.isNotEmpty;
  }

  @override
  Future<void> save(HealthWorkoutSave workout) async {
    try {
      await _channel.invokeMethod<void>(
        HealthWorkoutSaveChannelContract.saveMethod,
        HealthWorkoutSaveChannelContract.encode(workout),
      );
    } on PlatformException catch (error) {
      throw AppException(switch (error.code) {
        HealthWorkoutSaveChannelContract.notAuthorizedError =>
          AppErrorCode.healthPermissionDenied,
        HealthWorkoutSaveChannelContract.unavailableError =>
          AppErrorCode.healthUnavailable,
        _ => AppErrorCode.healthSaveFailed,
      }, cause: error);
    } on MissingPluginException catch (error) {
      throw AppException(AppErrorCode.healthUnavailable, cause: error);
    }
  }
}
