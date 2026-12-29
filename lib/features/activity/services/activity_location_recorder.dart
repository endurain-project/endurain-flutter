import 'dart:collection';

import 'package:endurain/core/location/location_settings.dart';
import 'package:endurain/features/activity/models/active_activity_session.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/audio_announcement_config.dart';
import 'package:endurain/features/activity/models/recorded_activity_point.dart';
import 'package:endurain/features/activity/models/recorded_sensor_sample.dart';
import 'package:endurain/features/activity/services/movement_auto_pause_config.dart';

/// Typed, language-free recorder failure reasons.
///
/// The UI layer is responsible for mapping these to localized error text; the
/// recorder contract never emits user-facing strings.
enum ActivityRecorderFailureReason {
  locationStreamFailed,
  locationUnavailable,
  permissionLost,
  persistenceFailed,

  /// Location access is approximate only; the recorder refuses to collect
  /// fixes that would all fail its accuracy gate.
  precisionRequired,
}

/// The kind of [ActivityRecorderEvent] emitted by an [ActivityLocationRecorder].
enum ActivityRecorderEventType {
  started,
  pointBatchAvailable,
  paused,
  resumed,
  stopped,
  failed,
  recoverableStateChanged,

  /// The recorder paused the recording on its own (movement/auto-pause
  /// detector), not in response to an explicit [ActivityLocationRecorder.pause]
  /// call. Distinct from [paused] so a listener can tell manual and automatic
  /// pauses apart — the requirement that a manual pause never auto-resumes
  /// depends on this distinction.
  autoPaused,

  /// The recorder resumed the recording on its own (movement/auto-pause
  /// detector observed enough consecutive movement), not in response to an
  /// explicit [ActivityLocationRecorder.resume] call.
  autoResumed,

  /// A sensor the recorder reads itself delivered a reading. For live display
  /// only: the recorder stores the value on the points or in its sensor log.
  sensorReading,
}

/// Points read from a recorder's durable store that remembers how many
/// entries the store returned and where each parsed point sat among them.
///
/// A malformed stored entry is skipped while parsing, so [length] can be
/// smaller than [sourceCount]. Offsets into the store (`pointOffset`,
/// `drain(sinceOffset:)`) count stored entries, so they must advance by
/// [sourceCount], never by the parsed length, and a batch that overlaps
/// already-recorded points must be trimmed by [sourceIndices], never by a
/// position in the parsed list.
class RecordedActivityPointBatch
    extends UnmodifiableListView<RecordedActivityPoint> {
  RecordedActivityPointBatch(
    List<RecordedActivityPoint> points, {
    required this.sourceCount,
    List<int>? sourceIndices,
  }) : sourceIndices = List.unmodifiable(
         sourceIndices ?? List<int>.generate(points.length, (i) => i),
       ),
       super(points) {
    if (this.sourceIndices.length != points.length) {
      throw ArgumentError.value(
        sourceIndices,
        'sourceIndices',
        'must have one index per point',
      );
    }
  }

  /// Number of entries the store returned, including skipped ones.
  final int sourceCount;

  /// For each point, the index of its entry among the [sourceCount] stored
  /// entries (strictly increasing). Defaults to `0..length-1` when nothing
  /// was skipped.
  final List<int> sourceIndices;

  /// The store entry count behind [points]: its [sourceCount] when it is a
  /// [RecordedActivityPointBatch], otherwise its length.
  static int sourceCountOf(List<RecordedActivityPoint> points) =>
      points is RecordedActivityPointBatch ? points.sourceCount : points.length;

  /// The stored entry index of each of [points]: its [sourceIndices] when it
  /// is a [RecordedActivityPointBatch], otherwise `0..length-1`.
  static List<int> sourceIndicesOf(List<RecordedActivityPoint> points) =>
      points is RecordedActivityPointBatch
      ? points.sourceIndices
      : List<int>.generate(points.length, (i) => i);
}

/// An event emitted by an [ActivityLocationRecorder].
///
/// Events stay free of localized text. Point batches carry already-persisted
/// [RecordedActivityPoint]s so Flutter can render and aggregate without owning
/// the only copy of the data.
class ActivityRecorderEvent {
  const ActivityRecorderEvent({
    required this.type,
    this.session,
    this.points = const <RecordedActivityPoint>[],
    this.failureReason,
    this.localSessionId,
    this.pointOffset,
    this.sample,
  });

  const ActivityRecorderEvent.started(ActiveActivitySession session)
    : this(type: ActivityRecorderEventType.started, session: session);

  const ActivityRecorderEvent.pointBatchAvailable(
    List<RecordedActivityPoint> points, {
    required String localSessionId,
    required int pointOffset,
  }) : this(
         type: ActivityRecorderEventType.pointBatchAvailable,
         points: points,
         localSessionId: localSessionId,
         pointOffset: pointOffset,
       );

  const ActivityRecorderEvent.paused(ActiveActivitySession session)
    : this(type: ActivityRecorderEventType.paused, session: session);

  const ActivityRecorderEvent.resumed(ActiveActivitySession session)
    : this(type: ActivityRecorderEventType.resumed, session: session);

  const ActivityRecorderEvent.autoPaused(ActiveActivitySession session)
    : this(type: ActivityRecorderEventType.autoPaused, session: session);

  const ActivityRecorderEvent.autoResumed(ActiveActivitySession session)
    : this(type: ActivityRecorderEventType.autoResumed, session: session);

  const ActivityRecorderEvent.stopped(ActiveActivitySession session)
    : this(type: ActivityRecorderEventType.stopped, session: session);

  const ActivityRecorderEvent.failed(ActivityRecorderFailureReason reason)
    : this(type: ActivityRecorderEventType.failed, failureReason: reason);

  const ActivityRecorderEvent.recoverableStateChanged(
    ActiveActivitySession? session,
  ) : this(
        type: ActivityRecorderEventType.recoverableStateChanged,
        session: session,
      );

  const ActivityRecorderEvent.sensorReading(
    RecordedSensorSample sample, {
    required String localSessionId,
  }) : this(
         type: ActivityRecorderEventType.sensorReading,
         sample: sample,
         localSessionId: localSessionId,
       );

  final ActivityRecorderEventType type;
  final ActiveActivitySession? session;
  final List<RecordedActivityPoint> points;
  final ActivityRecorderFailureReason? failureReason;
  final String? localSessionId;
  final int? pointOffset;
  final RecordedSensorSample? sample;
}

/// Request used to start a new recording through an [ActivityLocationRecorder].
class ActivityRecorderStartRequest {
  const ActivityRecorderStartRequest({
    required this.localSessionId,
    required this.activityType,
    required this.startedAt,
    this.connectionOrigin,
    this.connectionProfileId,
    this.backgroundConfig,
    this.audioAnnouncementConfig,
    this.heartRateDeviceId,
    this.powerDeviceId,
    this.cadenceDeviceId,
    this.autoPauseConfig = const MovementAutoPauseConfig(),
    this.healthHeartRateEnabled = false,
  });

  final String localSessionId;
  final ActivityType activityType;
  final DateTime startedAt;
  final String? connectionOrigin;
  final String? connectionProfileId;
  final BackgroundLocationConfig? backgroundConfig;

  /// Localized, immutable spoken-announcement configuration. `null` disables
  /// announcements for this recording (recorders that do not support them
  /// simply ignore it).
  final AudioAnnouncementConfig? audioAnnouncementConfig;

  /// BLE device id of the paired heart-rate sensor to capture from during the
  /// recording, or `null` when none is paired. Recorders that support native
  /// heart-rate capture connect to this device; others ignore it.
  final String? heartRateDeviceId;

  /// BLE device id of the paired cycling power meter to capture from during the
  /// recording, or `null` when none is paired. Recorders that support native
  /// power capture connect to this device; others ignore it.
  final String? powerDeviceId;

  /// BLE device id of the paired cadence sensor to capture from during the
  /// recording, or `null` when none is paired. Recorders that support native
  /// cadence capture connect to this device; others ignore it.
  final String? cadenceDeviceId;

  /// Auto-pause configuration the recording starts with (see
  /// `AutoPauseSettingsRepository`). Recorders that support auto-pause use
  /// this to drive their movement detector; others ignore it.
  final MovementAutoPauseConfig autoPauseConfig;

  /// Whether an iPhone reads heart rate from Apple Health during the
  /// recording, which ends a workout running in another app (see
  /// `HealthHeartRatePolicy`). Other recorders ignore it.
  final bool healthHeartRateEnabled;
}

/// Abstraction over the platform mechanism that collects and persists location
/// points for an active recording.
///
/// Implementations may be a foreground Dart stream (development/fallback) or a
/// native background recorder. They must persist points durably before
/// emitting [ActivityRecorderEventType.pointBatchAvailable], so the Flutter
/// isolate is never the only owner of active-recording data.
abstract class ActivityLocationRecorder {
  /// Broadcast stream of recorder events.
  Stream<ActivityRecorderEvent> get events;

  /// Begins collecting and persisting points for [request].
  Future<void> start(ActivityRecorderStartRequest request);

  /// Pauses collection while keeping the active session recoverable.
  ///
  /// This is always a manual pause (i.e. an explicit user action bridged
  /// through `ActivityRecordingService.pause`); implementations must stop
  /// monitoring location entirely so a manual pause can never auto-resume.
  /// Automatic pauses are signaled instead via
  /// [ActivityRecorderEventType.autoPaused]/[ActivityRecorderEventType.autoResumed]
  /// events, which keep monitoring alive.
  Future<void> pause();

  /// Resumes collection, starting a new track segment.
  Future<void> resume();

  /// Stops collection and marks the active session as completed. Returns the
  /// completed session, or null when there is none.
  Future<ActiveActivitySession?> stop();

  /// Records a Lap press in the active session and returns the session with
  /// its laps. A press within a second of the previous mark, or adding no
  /// moving time to it, is ignored and returns the session unchanged.
  Future<ActiveActivitySession> markLap();

  /// Follows [config] for the rest of the active session. Turning auto-pause
  /// off while the recording is auto-paused resumes it, reported as
  /// [ActivityRecorderEventType.autoResumed].
  Future<void> updateAutoPause(MovementAutoPauseConfig config);

  /// Cancels collection and clears the active session and its points.
  Future<void> discard();

  /// Returns up to [limit] persisted points from [sinceOffset], so a long
  /// track is read one page at a time.
  ///
  /// When stored entries may be skipped while reading, return a
  /// [RecordedActivityPointBatch] so offsets still advance by the stored count.
  Future<List<RecordedActivityPoint>> drain({
    int sinceOffset = 0,
    required int limit,
  });

  /// Reconnects to the existing session without pausing a live recorder.
  /// Returns `recording` only when collection is running or being restarted,
  /// `paused` when explicit user action is needed, or `null` when absent.
  /// Does not complete, discard, or replace an interrupted recording.
  Future<ActiveActivitySession?> recoverActiveSession();

  /// Releases resources held by the recorder.
  Future<void> dispose();
}

abstract class ActivitySensorRecorder {
  Future<void> appendSensorSample({
    required String localSessionId,
    required RecordedSensorSample sample,
  });

  Future<List<RecordedSensorSample>> drainSensorSamples({
    required String localSessionId,
  });
}
