import 'package:endurain/core/models/measurement_system.dart';

/// Recording settings the phone shares with its watch apps, so a workout
/// recorded on the watch follows the same auto-pause choice as one recorded
/// on the phone, and shows the same units as the phone app.
class WatchSettings {
  const WatchSettings({
    required this.autoPauseEnabled,
    required this.autoPauseDelaySeconds,
    required this.measurementSystem,
  });

  final bool autoPauseEnabled;

  /// How long the user stands still before a recording pauses. The Apple
  /// Watch app uses it; Health Services on Wear OS has no configurable delay.
  final int autoPauseDelaySeconds;

  /// The units the phone app shows: the user's choice, or the device's
  /// measurement system when there is none.
  final MeasurementSystem measurementSystem;
}
