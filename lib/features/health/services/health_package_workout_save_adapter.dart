import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health/models/health_workout_save.dart';
import 'package:endurain/features/health/services/health_workout_save_adapter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:health/health.dart';

/// The method channel that saves a workout natively. Mirrored by
/// `HealthWorkoutSaveChannel.swift` (`ios/Runner/Health`) and
/// `HealthWorkoutSaveChannel.kt` (`android/app`).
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

/// [HealthWorkoutSaveAdapter] that asks for access and reads heart rate
/// through the `health` plugin, and saves through
/// [HealthWorkoutSaveChannelContract].
///
/// The plugin cannot save a workout with its route, pauses and samples as one
/// workout that a later save replaces, so the save runs natively.
class HealthPackageWorkoutSaveAdapter implements HealthWorkoutSaveAdapter {
  HealthPackageWorkoutSaveAdapter({
    required TargetPlatform platform,
    Health? health,
    MethodChannel channel = const MethodChannel(
      HealthWorkoutSaveChannelContract.channelName,
    ),
  }) : _platform = platform,
       _health = health ?? Health(),
       _channel = channel;

  final TargetPlatform _platform;
  final Health _health;
  final MethodChannel _channel;
  Future<void>? _configureOnce;

  /// Everything a saved workout holds. Distance has one type in Health
  /// Connect and one per activity in HealthKit.
  List<HealthDataType> get _writeTypes => [
    HealthDataType.WORKOUT,
    HealthDataType.WORKOUT_ROUTE,
    HealthDataType.HEART_RATE,
    if (_platform == TargetPlatform.android)
      HealthDataType.DISTANCE_DELTA
    else ...[
      HealthDataType.DISTANCE_WALKING_RUNNING,
      HealthDataType.DISTANCE_CYCLING,
    ],
  ];

  List<HealthDataAccess> get _writeAccess =>
      List.filled(_writeTypes.length, HealthDataAccess.WRITE);

  /// The request also asks to read heart rate, so a save can tell whether
  /// Health has heart rate for the workout's time already. HealthKit never
  /// tells whether reading was allowed, so [hasWriteAccess] checks writes
  /// only.
  List<HealthDataAccess> get _requestedAccess => [
    for (final type in _writeTypes)
      type == HealthDataType.HEART_RATE
          ? HealthDataAccess.READ_WRITE
          : HealthDataAccess.WRITE,
  ];

  Future<void> _ensureConfigured() => _configureOnce ??= _health.configure();

  @override
  bool get isSupported => true;

  @override
  Future<bool> hasWriteAccess() async {
    try {
      await _ensureConfigured();
      return await _health.hasPermissions(
            _writeTypes,
            permissions: _writeAccess,
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> requestWriteAccess() async {
    try {
      await _ensureConfigured();
      await _health.requestAuthorization(
        _writeTypes,
        permissions: _requestedAccess,
      );
    } catch (_) {
      return false;
    }
    return hasWriteAccess();
  }

  @override
  Future<bool> hasHeartRate({
    required DateTime start,
    required DateTime end,
  }) async {
    await _ensureConfigured();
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
