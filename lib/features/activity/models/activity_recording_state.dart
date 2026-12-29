import 'package:endurain/core/models/time_span.dart';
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
    this.sensorReadings = const {},
    this.isAutoPaused = false,
    this.laps = const [],
    this.pauses,
    Object? errorOccurrence,
    RecordedTrack? track,
    int? lastPointElapsedSeconds,
  }) : errorOccurrence = lastError == null ? null : errorOccurrence ?? Object(),
       track = track ?? RecordedTrack(activityType: activityType),
       lastPointElapsedSeconds =
           lastPointElapsedSeconds ?? elapsedDurationSeconds;

  /// How long a live value shows without a new point or reading. A recording
  /// without a new point for this long is not moving, or has lost GPS: the
  /// recorders store none while the phone stays within a few metres. A sensor
  /// silent for this long has dropped out.
  static const int _liveTimeoutSeconds = 10;

  final ActivityRecordingStatus status;
  final ActivityType? activityType;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final String? localActivityId;
  final ActivityRecordingError? lastError;

  /// Tells this occurrence of [lastError] from the next one of the same
  /// error, so a screen reader hears that trying again failed too. Compared
  /// by identity: setting an error makes a new one, and [copyWith] calls that
  /// do not set one keep it.
  final Object? errorOccurrence;
  final int elapsedDurationSeconds;

  /// The newest reading streamed in from each connected sensor, with the
  /// [elapsedDurationSeconds] it arrived at. Updated as readings arrive rather
  /// than only when a GPS point is recorded.
  final Map<RecordedSensorKind, ({int value, int elapsedSeconds})>
  sensorReadings;

  /// Whether the recording is currently paused automatically by the
  /// movement/auto-pause detector, as opposed to an explicit user pause.
  /// Only meaningful when [status] is [ActivityRecordingStatus.paused]; the
  /// UI uses this to show a distinct "auto-paused" indicator and to know
  /// that this pause may resume on its own once movement is detected again.
  final bool isAutoPaused;

  /// The Lap presses so far, oldest first; [track] captures its distance at
  /// each of them.
  final List<RecordingLapMark> laps;

  /// When a completed recording was paused, in time order; null when the
  /// recorder does not tell, and until the recording is completed.
  final List<TimeSpan>? pauses;

  /// The recorded track. The same instance is kept for as long as the track
  /// is unchanged, also across [copyWith] calls that do not replace it, so
  /// callers can cache work derived from it by identity.
  final RecordedTrack track;

  /// The [elapsedDurationSeconds] at which [track] last grew, or at which this
  /// recording was started or restored. Counted on the recorder's clock, as
  /// the time of a GPS fix can be off from the phone's.
  final int lastPointElapsedSeconds;

  /// The speed to show live: the current one, or the average before there is a
  /// current one. `null` while the recording is paused or no point arrives, so
  /// the last speed does not stay on screen after the user stopped.
  double? get liveSpeedMetersPerSecond {
    if (!_isLive(lastPointElapsedSeconds)) {
      return null;
    }
    final stats = track.stats;
    return stats.currentSpeedMetersPerSecond ??
        stats.averageSpeedMetersPerSecond;
  }

  /// Whether a value taken at [elapsedSeconds] still shows: not while paused,
  /// when none are taken, nor once it timed out. The last values stay when the
  /// recording is over.
  bool _isLive(int elapsedSeconds) => switch (status) {
    ActivityRecordingStatus.paused => false,
    ActivityRecordingStatus.recording =>
      elapsedDurationSeconds - elapsedSeconds < _liveTimeoutSeconds,
    _ => true,
  };

  /// The heart rate (bpm) to show live; see [currentSensorValue].
  int? get currentHeartRateBpm =>
      currentSensorValue(RecordedSensorKind.heartRate);

  /// The power (watts) to show live; see [currentSensorValue].
  int? get currentPowerWatts => currentSensorValue(RecordedSensorKind.power);

  /// The cadence (rpm) to show live; see [currentSensorValue].
  int? get currentCadenceRpm => currentSensorValue(RecordedSensorKind.cadence);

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
    Map<RecordedSensorKind, ({int value, int elapsedSeconds})>? sensorReadings,
    bool? isAutoPaused,
    List<RecordingLapMark>? laps,
    List<TimeSpan>? pauses,
    RecordedTrack? track,
    int? lastPointElapsedSeconds,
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
      errorOccurrence: identical(lastError, kUnset) ? errorOccurrence : null,
      elapsedDurationSeconds:
          elapsedDurationSeconds ?? this.elapsedDurationSeconds,
      sensorReadings: sensorReadings ?? this.sensorReadings,
      isAutoPaused: isAutoPaused ?? this.isAutoPaused,
      laps: laps ?? this.laps,
      pauses: pauses ?? this.pauses,
      track: track ?? this.track,
      lastPointElapsedSeconds:
          lastPointElapsedSeconds ?? this.lastPointElapsedSeconds,
    );
  }

  /// This state with [runs] appended to the track (see
  /// [RecordedTrack.append]), or this state when they hold no point.
  ActivityRecordingState appendTrackRuns(List<TrackRun> runs) {
    final appended = track.append(runs);
    return identical(appended, track)
        ? this
        : copyWith(
            track: appended,
            lastPointElapsedSeconds: elapsedDurationSeconds,
          );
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

  /// This state with a new, empty track segment opened. The values taken
  /// before it stop showing as live: [elapsedDurationSeconds] leaves out the
  /// pause in between, so their age would not tell.
  ActivityRecordingState startNewSegment() {
    final expired = elapsedDurationSeconds - _liveTimeoutSeconds;
    return copyWith(
      track: track.startSegment(),
      lastPointElapsedSeconds: expired,
      sensorReadings: {
        for (final MapEntry(:key, :value) in sensorReadings.entries)
          key: (value: value.value, elapsedSeconds: expired),
      },
    );
  }

  /// The value of [kind] to show live: the newest reading streamed in or, when
  /// none was, the one stamped onto the newest point. `null` while the
  /// recording is paused or the sensor sends none, so the last value does not
  /// stay on screen after it dropped out; a point can repeat a reading that
  /// already timed out.
  int? currentSensorValue(RecordedSensorKind kind) {
    final reading = sensorReadings[kind];
    final value = reading == null
        ? _isLive(lastPointElapsedSeconds)
              ? track.lastPoint?.sensorValue(kind)
              : null
        : _isLive(reading.elapsedSeconds)
        ? reading.value
        : null;
    // A strap without skin contact reports 0; power and cadence are 0 while
    // coasting.
    return kind == RecordedSensorKind.heartRate && value == 0 ? null : value;
  }

  /// Whether a sensor gave the recording a power reading, also when it has
  /// dropped out since.
  bool get hasPower =>
      sensorReadings.containsKey(RecordedSensorKind.power) || track.hasPower;

  /// Whether a sensor gave the recording a cadence reading, also when it has
  /// dropped out since.
  bool get hasCadence =>
      sensorReadings.containsKey(RecordedSensorKind.cadence) ||
      track.hasCadence;

  /// This state with [value] as the newest reading of [kind], which arrived
  /// [age] ago, or this state when it already holds that reading.
  ActivityRecordingState withCurrentSensorValue(
    RecordedSensorKind kind,
    int value, [
    Duration age = Duration.zero,
  ]) {
    final reading = (
      value: value,
      elapsedSeconds: elapsedDurationSeconds - age.inSeconds,
    );
    return sensorReadings[kind] == reading
        ? this
        : copyWith(sensorReadings: {...sensorReadings, kind: reading});
  }
}
