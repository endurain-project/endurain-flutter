import 'package:endurain/core/models/app_exception.dart';
import 'package:flutter/services.dart';

/// Channel name, methods, keys and error codes shared with
/// `HealthConnectAccessChannel.kt`, pinned by test/fixtures/health_access.json.
class HealthConnectAccessChannelContract {
  const HealthConnectAccessChannelContract._();

  static const String channelName = 'endurain/health_connect_access';

  /// Asks Health Connect for every permission of the app's access request,
  /// then replies the permission status.
  static const String requestPermissions = 'requestPermissions';

  /// Replies the permission status without asking.
  static const String permissionStatus = 'permissionStatus';

  /// The permissions this device's request includes.
  static const String keyRequested = 'requested';

  /// The health permissions the app holds.
  static const String keyGranted = 'granted';

  /// Health Connect is not available, or no screen can show the request.
  static const String errorUnavailable = 'UNAVAILABLE';

  /// A request came while an earlier one was still showing.
  static const String errorRequestInProgress = 'REQUEST_IN_PROGRESS';
}

/// Health Connect permissions the app asks for and holds.
typedef HealthConnectPermissions = ({
  Set<String> requested,
  Set<String> granted,
});

/// The app's Health Connect access request, made natively so one screen asks
/// for everything at once. `requested` never holds `READ_EXERCISE_ROUTES`:
/// Health Connect allows it only in its own settings or per route.
class HealthConnectAccessChannel {
  const HealthConnectAccessChannel({
    MethodChannel channel = const MethodChannel(
      HealthConnectAccessChannelContract.channelName,
    ),
  }) : _channel = channel;

  final MethodChannel _channel;

  /// Throws [AppException] with [AppErrorCode.healthUnavailable] when Health
  /// Connect is not available.
  Future<HealthConnectPermissions> status() =>
      _call(HealthConnectAccessChannelContract.permissionStatus);

  /// Shows Health Connect's permission screen for what is not granted yet;
  /// Health Connect shows nothing after the user declined twice. While the
  /// screen is already showing for another caller, replies [status]: that
  /// request asks for the same set.
  ///
  /// Throws like [status].
  Future<HealthConnectPermissions> request() async {
    try {
      return await _call(HealthConnectAccessChannelContract.requestPermissions);
    } on AppException catch (e) {
      final cause = e.cause;
      if (cause is PlatformException &&
          cause.code ==
              HealthConnectAccessChannelContract.errorRequestInProgress) {
        return status();
      }
      rethrow;
    }
  }

  Future<HealthConnectPermissions> _call(String method) async {
    final Map<Object?, Object?>? reply;
    try {
      reply = await _channel.invokeMapMethod<Object?, Object?>(method);
    } on PlatformException catch (e) {
      throw AppException(
        e.code == HealthConnectAccessChannelContract.errorUnavailable
            ? AppErrorCode.healthUnavailable
            : AppErrorCode.healthPermissionDenied,
        cause: e,
      );
    } on MissingPluginException catch (e) {
      throw AppException(AppErrorCode.healthUnavailable, cause: e);
    }
    Set<String> permissions(String key) =>
        ((reply?[key] as List<Object?>?) ?? const [])
            .whereType<String>()
            .toSet();
    return (
      requested: permissions(HealthConnectAccessChannelContract.keyRequested),
      granted: permissions(HealthConnectAccessChannelContract.keyGranted),
    );
  }
}
