import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/models/measurement_system.dart';

/// Recording settings the phone shares with its watch apps, so a workout
/// recorded on the watch follows the same auto-pause choice as one recorded
/// on the phone, shows the same units as the phone app, alerts the same
/// splits, lists the same favorite activities first and belongs to the
/// account signed in when it started.
class WatchSettings {
  const WatchSettings({
    required this.autoPauseEnabled,
    required this.autoPauseDelaySeconds,
    required this.measurementSystem,
    required this.splitIntervals,
    required this.favoriteActivityTypes,
    required this.account,
  });

  final bool autoPauseEnabled;

  /// How long the user stands still before a recording pauses. The Apple
  /// Watch app uses it; Health Services on Wear OS has no configurable delay.
  final int autoPauseDelaySeconds;

  /// The units the phone app shows: the user's choice, or the device's
  /// measurement system when there is none.
  final MeasurementSystem measurementSystem;

  /// The split each activity type closes, defaults resolved in
  /// [measurementSystem], so a watch workout alerts the splits the phone's
  /// recording screen shows: activity type API value to the JSON form of its
  /// split (`SplitInterval.toJson`).
  final Map<String, Map<String, Object?>> splitIntervals;

  /// The API values of the activity types the phone's picker lists first, in
  /// order, which the watch start screens list first too.
  final List<String> favoriteActivityTypes;

  /// The account signed in on the phone, `null` when none is. A watch
  /// workout keeps the one it started with, so the phone uploads it to that
  /// account even after a switch; one started without an account goes to the
  /// next account that signs in.
  final ConnectionProfile? account;
}
