import 'package:endurain/features/activity/models/recording_metrics_format.dart';

/// What the iPhone Lock Screen and Dynamic Island, and the Android recording
/// notification, show for a recording, localized and formatted exactly as
/// the recording screen shows it.
///
/// The elapsed time and the paused state are not part of it: the native
/// recorder owns them, so they stay right while Flutter is not running.
class RecordingLiveActivityContent {
  const RecordingLiveActivityContent({
    required this.localSessionId,
    required this.title,
    required this.distanceLabel,
    required this.distanceValue,
    required this.speedLabel,
    required this.speedValue,
    required this.pausedLabel,
    required this.staleLabel,
    required this.metricsFormat,
  });

  /// The recording the content belongs to.
  final String localSessionId;

  /// The activity type's name.
  final String title;
  final String distanceLabel;
  final String distanceValue;

  /// Pace for a run, speed for any other activity, as on the recording
  /// screen.
  final String speedLabel;
  final String speedValue;

  /// Shown next to the title while the recording is paused.
  final String pausedLabel;

  /// Shown by the iPhone Live Activity in place of the elapsed time once the
  /// app stopped refreshing it, for example after it was closed.
  final String staleLabel;

  /// How the Android recorder keeps the distance and pace or speed going
  /// without Flutter. The iPhone recorder stops with the app and ignores it.
  final RecordingMetricsFormat metricsFormat;

  /// The `updateLiveActivity` method-channel arguments, without the payload
  /// version.
  Map<String, Object> toChannelMap() => {
    'localSessionId': localSessionId,
    'title': title,
    'distanceLabel': distanceLabel,
    'distanceValue': distanceValue,
    'speedLabel': speedLabel,
    'speedValue': speedValue,
    'pausedLabel': pausedLabel,
    'staleLabel': staleLabel,
    'metricsFormat': metricsFormat.toChannelMap(),
  };

  @override
  bool operator ==(Object other) =>
      other is RecordingLiveActivityContent &&
      other.localSessionId == localSessionId &&
      other.title == title &&
      other.distanceLabel == distanceLabel &&
      other.distanceValue == distanceValue &&
      other.speedLabel == speedLabel &&
      other.speedValue == speedValue &&
      other.pausedLabel == pausedLabel &&
      other.staleLabel == staleLabel &&
      other.metricsFormat == metricsFormat;

  @override
  int get hashCode => Object.hash(
    localSessionId,
    title,
    distanceLabel,
    distanceValue,
    speedLabel,
    speedValue,
    pausedLabel,
    staleLabel,
    metricsFormat,
  );
}
