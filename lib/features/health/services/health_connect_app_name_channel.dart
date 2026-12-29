import 'package:flutter/services.dart';

/// Reads the names of the Android apps that write to Health Connect, which
/// itself gives only their package names. Mirrored by
/// `HealthConnectAppNameChannel.kt`.
class HealthConnectAppNameChannel {
  const HealthConnectAppNameChannel({
    MethodChannel channel = const MethodChannel(_channelName),
  }) : _channel = channel;

  static const String _channelName = 'endurain/health_connect_app_name';

  /// Takes a package name and returns the name of the app, or null.
  static const String _getAppName = 'getAppName';

  final MethodChannel _channel;

  /// The name of the app [packageName], or `null` when the app is no longer
  /// installed or Android does not let this one see it.
  ///
  /// Never throws: a workout is imported without the name of its app rather
  /// than not at all.
  Future<String?> nameOf(String packageName) async {
    try {
      return await _channel.invokeMethod<String>(_getAppName, packageName);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
