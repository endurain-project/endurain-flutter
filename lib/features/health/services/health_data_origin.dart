import 'package:endurain/core/constants/api_constants.dart';
import 'package:health/health.dart';

/// The app imported health data came from, as the server takes it: its bundle
/// id or package name, and the name people know it by, when it has one.
typedef HealthDataOrigin = ({String app, String? name});

/// The bundle id or package name of the app that wrote [point].
///
/// HealthKit gives it as the source id. For Health Connect the plugin leaves
/// the source id empty and puts the package name in the source name.
String healthWritingAppId(HealthDataPoint point) =>
    switch (point.sourcePlatform) {
      HealthPlatformType.appleHealth => point.sourceId,
      HealthPlatformType.googleHealthConnect => point.sourceName,
    };

/// Whether [appId] (see [healthWritingAppId]) is one of Endurain's own apps.
///
/// What Endurain saves is what it already holds, so no import ever offers it:
/// the phone's own recordings, and its companion watch app's, which reach the
/// phone through the watch transport. Any id of the app family counts, because
/// watch data does not always reach the phone under the watch app's own id.
/// Filtering by source (rather than only by the health workout id a handoff
/// carries) also covers a workout that syncs to the phone's health store before
/// the watch's own transfer arrives.
bool isEndurainApp(String appId) =>
    appId == ApiConstants.appId || appId.startsWith('${ApiConstants.appId}.');

/// The source id HealthKit gives data an Apple device recorded itself, such
/// as the Apple Watch's Workout app: `com.apple.health.` and the UUID of that
/// one device.
final _appleDeviceId = RegExp(
  r'^com\.apple\.health\.'
  r'[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  caseSensitive: false,
);

/// The name of an Apple device by HealthKit's device model.
const _appleDeviceNames = {'Watch': 'Apple Watch', 'iPhone': 'iPhone'};

const _maxAppIdLength = 255;
const _maxAppNameLength = 100;

/// The ids the server accepts: at least two parts, joined by dots.
final _appIdPattern = RegExp(r'^[A-Za-z][A-Za-z0-9_-]*(\.[A-Za-z0-9_-]+)+$');

/// The characters the server refuses in a name: control characters and those
/// that change the direction of the text around them or cannot be seen.
final _refusedInName = RegExp(
  r'[\p{Cc}\u061c\u200e\u200f\u202a-\u202e\u2060\u2066-\u2069\ufeff]',
  unicode: true,
);

/// The app that recorded [point], or `null` when the platform
/// gives no id the server would accept.
///
/// [androidAppName] is the name of the app on Android, where the platform
/// gives only its package. HealthKit gives the name itself.
///
/// The source of an Apple device identifies its user: the id is that of one
/// device, and the name is the one they gave it, often with their own in it.
/// Neither is returned; all such data is from `com.apple.health`, named after
/// the kind of device.
///
/// A name the server would refuse is left out, so it cannot fail the import.
HealthDataOrigin? healthDataOrigin(
  HealthDataPoint point, {
  String? androidAppName,
}) {
  final id = healthWritingAppId(point);
  if (_appleDeviceId.hasMatch(id)) {
    return (
      app: 'com.apple.health',
      name: _appleDeviceNames[point.deviceModel],
    );
  }
  if (id.length > _maxAppIdLength || !_appIdPattern.hasMatch(id)) return null;
  final name = switch (point.sourcePlatform) {
    HealthPlatformType.appleHealth => point.sourceName,
    HealthPlatformType.googleHealthConnect => androidAppName,
  };
  return (app: id, name: name != null && _isAcceptedName(name) ? name : null);
}

bool _isAcceptedName(String name) =>
    name.trim().isNotEmpty &&
    name.runes.length <= _maxAppNameLength &&
    !_refusedInName.hasMatch(name);
