import 'package:endurain/core/utils/copy_with.dart';
import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/recorded_sensor_sample.dart';
import 'package:endurain/features/activity/models/recorded_track.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';

/// Ephemeral UI/recording status used by [ActivityRecordingState], the live
/// state pushed to the controller/screen during a session. The durable,
/// persisted counterpart is `ActiveActivityStatus` in
/// `active_activity_session.dart` (which has no `idle` — sessions only exist
/// once recording has begun); both intentionally stay separate so the
/// ephemeral UI model and the recoverable persisted model can evolve apart.
enum ActivityRecordingStatus {
  idle,
  recording,
  paused,
  stopping,
  completed,
  failed,
}

class ActivityRecordingState {
  ActivityRecordingState({
    this.status = ActivityRecordingStatus.idle,
    this.activityType,
    this.startedAt,
    this.endedAt,
    this.localActivityId,
    this.lastError,
    this.elapsedDurationSeconds = 0,
    this.currentHeartRateBpm,
    this.currentPowerWatts,
    this.currentCadenceRpm,
    this.isAutoPaused = false,
    this.laps = const [],
    RecordedTrack? track,
  }) : track = track ?? RecordedTrack(activityType: activityType);

  final ActivityRecordingStatus status;
  final ActivityType? activityType;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final String? localActivityId;
  final ActivityRecordingError? lastError;
  final int elapsedDurationSeconds;

  /// Most recent live heart rate (bpm) from a connected sensor, updated as
  /// readings arrive rather than only when a GPS point is recorded. `null` when
  /// no live heart-rate stream is feeding the recording (e.g. Android, where
  /// the native recorder stamps heart rate onto points instead). Surfaced live
  /// while recording; the durable per-point heart rate still lives on the
  /// track points.
  final int? currentHeartRateBpm;

  /// Most recent live power (watts) from a connected power meter, updated as
  /// readings arrive rather than only when a GPS point is recorded. `null` when
  /// no live power stream is feeding the recording. Surfaced live while
  /// recording; the durable per-point power still lives on the track points.
  final int? currentPowerWatts;

  /// Most recent live cadence (rpm) from a connected cadence sensor, updated as
  /// readings arrive rather than only when a GPS point is recorded. `null` when
  /// no live cadence stream is feeding the recording. Surfaced live while
  /// recording; the durable per-point cadence still lives on the track points.
  final int? currentCadenceRpm;

  /// Whether the recording is currently paused automatically by the
  /// movement/auto-pause detector, as opposed to an explicit user pause.
  /// Only meaningful when [status] is [ActivityRecordingStatus.paused]; the
  /// UI uses this to show a distinct "auto-paused" indicator and to know
  /// that this pause may resume on its own once movement is detected again.
  final bool isAutoPaused;

  /// The Lap presses so far, oldest first; [track] captures its distance at
  /// each of them.
  final List<RecordingLapMark> laps;

  /// The recorded track. The same instance is kept for as long as the track
  /// is unchanged, also across [copyWith] calls that do not replace it, so
  /// callers can cache work derived from it by identity.
  final RecordedTrack track;

  /// The recording's moving time in seconds: the track's, or the recorder's
  /// clock while that is ahead of the last point.
  int get displayDurationSeconds {
    final trackSeconds = track.stats.durationSeconds;
    return trackSeconds > elapsedDurationSeconds
        ? trackSeconds
        : elapsedDurationSeconds;
  }

  bool get isActive {
    return status == ActivityRecordingStatus.recording ||
        status == ActivityRecordingStatus.paused;
  }

  /// Whether the large stats can replace the map: before a recording starts
  /// and while it runs, not once it is stopping or over.
  bool get canShowStatsView =>
      isActive || status == ActivityRecordingStatus.idle;

  /// Whether the in-memory state already holds the recorder's session, from
  /// start until it is acknowledged, so recovery has nothing to adopt.
  bool get ownsRecorderSession =>
      isActive ||
      status == ActivityRecordingStatus.stopping ||
      status == ActivityRecordingStatus.completed;

  bool get canRecover =>
      status == ActivityRecordingStatus.failed &&
      startedAt != null &&
      lastError != ActivityRecordingError.emptyRecording;

  ActivityRecordingState copyWith({
    ActivityRecordingStatus? status,
    Object? activityType = kUnset,
    Object? startedAt = kUnset,
    Object? endedAt = kUnset,
    Object? localActivityId = kUnset,
    Object? lastError = kUnset,
    int? elapsedDurationSeconds,
    Object? currentHeartRateBpm = kUnset,
    Object? currentPowerWatts = kUnset,
    Object? currentCadenceRpm = kUnset,
    bool? isAutoPaused,
    List<RecordingLapMark>? laps,
    RecordedTrack? track,
  }) {
    return ActivityRecordingState(
      status: status ?? this.status,
      activityType: identical(activityType, kUnset)
          ? this.activityType
          : activityType as ActivityType?,
      startedAt: identical(startedAt, kUnset)
          ? this.startedAt
          : startedAt as DateTime?,
      endedAt: identical(endedAt, kUnset) ? this.endedAt : endedAt as DateTime?,
      localActivityId: identical(localActivityId, kUnset)
          ? this.localActivityId
          : localActivityId as String?,
      lastError: identical(lastError, kUnset)
          ? this.lastError
          : lastError as ActivityRecordingError?,
      elapsedDurationSeconds:
          elapsedDurationSeconds ?? this.elapsedDurationSeconds,
      currentHeartRateBpm: identical(currentHeartRateBpm, kUnset)
          ? this.currentHeartRateBpm
          : currentHeartRateBpm as int?,
      currentPowerWatts: identical(currentPowerWatts, kUnset)
          ? this.currentPowerWatts
          : currentPowerWatts as int?,
      currentCadenceRpm: identical(currentCadenceRpm, kUnset)
          ? this.currentCadenceRpm
          : currentCadenceRpm as int?,
      isAutoPaused: isAutoPaused ?? this.isAutoPaused,
      laps: laps ?? this.laps,
      track: track ?? this.track,
    );
  }

  /// This state with [runs] appended to the track (see
  /// [RecordedTrack.append]), or this state when they hold no point.
  ActivityRecordingState appendTrackRuns(List<TrackRun> runs) {
    final appended = track.append(runs);
    return identical(appended, track) ? this : copyWith(track: appended);
  }

  /// The recording's laps (see [RecordingLap.fromMarks]), the last one
  /// still running, or none before the first Lap press.
  List<RecordingLap> get recordingLaps {
    final start = startedAt;
    if (start == null) {
      return const [];
    }
    return RecordingLap.fromMarks(
      startedAt: start,
      marks: laps,
      markDistances: track.lapDistancesMeters,
      totalSeconds: displayDurationSeconds,
      totalDistanceMeters: track.stats.distanceMeters,
    );
  }

  /// This state with a lap marked by [mark], its distance captured by the
  /// track.
  ActivityRecordingState withLap(RecordingLapMark mark) =>
      copyWith(laps: [...laps, mark], track: track.markLap(mark.at));

  /// This state with a new, empty track segment opened.
  ActivityRecordingState startNewSegment() =>
      copyWith(track: track.startSegment());

  /// The current live value for [kind], or `null` when none has been reported.
  int? currentSensorValue(RecordedSensorKind kind) {
    return switch (kind) {
      RecordedSensorKind.heartRate => currentHeartRateBpm,
      RecordedSensorKind.power => currentPowerWatts,
      RecordedSensorKind.cadence => currentCadenceRpm,
    };
  }

  /// Returns a copy with the live value for [kind] set to [value].
  ActivityRecordingState withCurrentSensorValue(
    RecordedSensorKind kind,
    int value,
  ) {
    return switch (kind) {
      RecordedSensorKind.heartRate => copyWith(currentHeartRateBpm: value),
      RecordedSensorKind.power => copyWith(currentPowerWatts: value),
      RecordedSensorKind.cadence => copyWith(currentCadenceRpm: value),
    };
  }
}
