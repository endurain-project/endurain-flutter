/// Recording settings the phone shares with its watch apps, so a workout
/// recorded on the watch follows the same auto-pause choice as one recorded
/// on the phone.
class WatchSettings {
  const WatchSettings({
    required this.autoPauseEnabled,
    required this.autoPauseDelaySeconds,
  });

  final bool autoPauseEnabled;

  /// How long the user stands still before a recording pauses. The Apple
  /// Watch app uses it; Health Services on Wear OS has no configurable delay.
  final int autoPauseDelaySeconds;
}
