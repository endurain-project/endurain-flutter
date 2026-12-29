import 'dart:async';

import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/location/location_settings.dart';
import 'package:endurain/core/models/time_span.dart';
import 'package:endurain/features/activity/models/active_activity_session.dart';
import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/recorded_activity_point.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';
import 'package:endurain/features/activity/services/activity_location_recorder.dart';
import 'package:endurain/features/activity/services/movement_auto_pause_config.dart';
import 'package:geolocator/geolocator.dart';

import 'active_activity_session_x.dart';
import 'active_activity_store.dart';
import 'activity_segment_policy.dart';
import 'movement_auto_pause_detector.dart';

/// Distance filter (metres) the geolocator stream uses while auto-paused.
const int autoPauseDistanceFilterMeters = 0;

/// Foreground/fallback [ActivityLocationRecorder] backed by a `geolocator`
/// position stream, such as a fake adapter's `positions`.
///
/// Every received point is persisted to the [ActiveActivityStore] before it is
/// emitted to Flutter, so the Dart isolate is never the only owner of active
/// recording data. This adapter remains the development and unsupported-platform
/// implementation; the production mobile recorder is native and background
/// capable.
class GeolocatorActivityLocationRecorder implements ActivityLocationRecorder {
  GeolocatorActivityLocationRecorder({
    required this._store,
    required Stream<Position> Function(int distanceFilterMeters) positions,
    this._segmentPolicy = const ActivitySegmentPolicy(),
    DiagnosticsRecorder? diagnostics,
    DateTime Function()? now,
  }) : _positions = positions,
       _diagnostics = diagnostics ?? const NoopDiagnosticsRecorder(),
       _now = now ?? DateTime.now;

  final ActiveActivityStore _store;
  final Stream<Position> Function(int distanceFilterMeters) _positions;
  final ActivitySegmentPolicy _segmentPolicy;
  final DiagnosticsRecorder _diagnostics;
  final DateTime Function() _now;

  final StreamController<ActivityRecorderEvent> _eventController =
      StreamController<ActivityRecorderEvent>.broadcast();

  StreamSubscription<Position>? _positionSubscription;
  Future<void> _positionQueue = Future<void>.value();
  ActiveActivitySession? _session;
  RecordedActivityPoint? _lastPoint;
  bool _resumedFromPause = false;
  bool _disposed = false;
  MovementAutoPauseDetector? _autoPauseDetector;
  int _nextPointOffset = 0;

  @override
  Stream<ActivityRecorderEvent> get events => _eventController.stream;

  @override
  Future<void> start(ActivityRecorderStartRequest request) async {
    await _waitForPendingPositions();
    if (await _store.loadSession() != null) {
      throw StateError('A recoverable activity session already exists.');
    }
    final autoPauseConfig = request.autoPauseConfig;
    final session = ActiveActivitySession(
      localSessionId: request.localSessionId,
      activityType: request.activityType,
      status: ActiveActivityStatus.recording,
      startedAt: request.startedAt,
      connectionOrigin: request.connectionOrigin,
      connectionProfileId: request.connectionProfileId,
      heartRateDeviceId: request.heartRateDeviceId,
      powerDeviceId: request.powerDeviceId,
      cadenceDeviceId: request.cadenceDeviceId,
      autoPauseEnabled: autoPauseConfig.enabled,
      autoPauseDelaySeconds: autoPauseConfig.pauseDelay.inSeconds,
    );
    _session = session;
    _lastPoint = null;
    _resumedFromPause = false;
    _autoPauseDetector = MovementAutoPauseDetector(config: autoPauseConfig)
      ..reset(movementAt: request.startedAt);
    _nextPointOffset = 0;
    await _store.saveSession(session);
    _emit(ActivityRecorderEvent.started(session));
    _diagnostics.recordBreadcrumbSync(
      DiagnosticsEvents.activityRecorderStarted,
      details: {'activityType': request.activityType.name},
    );
    _startStream();
  }

  @override
  Future<void> pause() async {
    final session = _session;
    if (session == null) {
      return;
    }
    await _cancelStream();
    await _waitForPendingPositions();
    final pausedAt = _now();
    final paused = session.copyWith(
      status: ActiveActivityStatus.paused,
      elapsedDurationSeconds: _elapsedDurationSeconds(session, pausedAt),
      pausedAt: pausedAt,
      pausedAutomatically: false,
    );
    _session = paused;
    // A manual pause always stops the stream above, so no further positions
    // can reach the detector until a manual resume; reset defensively so
    // stale movement history from before this pause can never leak into a
    // later segment.
    _autoPauseDetector?.reset();
    await _store.saveSession(paused);
    _emit(ActivityRecorderEvent.paused(paused));
    _diagnostics.recordBreadcrumbSync(
      DiagnosticsEvents.activityRecorderPaused,
      details: {'segmentIndex': paused.currentSegmentIndex},
    );
  }

  @override
  Future<void> resume() async {
    final session = _session;
    if (session == null) {
      return;
    }
    await _waitForPendingPositions();
    _resumedFromPause = true;
    final resumedAt = _now();
    final resumed = session.copyWith(
      status: ActiveActivityStatus.recording,
      resumedAt: resumedAt,
      pausedAt: null,
      pauses: _pausesEndedAt(session, resumedAt),
      pausedAutomatically: false,
    );
    _session = resumed;
    _autoPauseDetector?.reset(movementAt: resumedAt);
    await _store.saveSession(resumed);
    _emit(ActivityRecorderEvent.resumed(resumed));
    _diagnostics.recordBreadcrumbSync(
      DiagnosticsEvents.activityRecorderResumed,
      details: {'segmentIndex': resumed.currentSegmentIndex},
    );
    _startStream();
  }

  /// Mirrors the native `LapMarks.mark`: ignores a press within a second of
  /// the previous mark (or the start) or adding no moving second to it.
  @override
  Future<ActiveActivitySession> markLap() async {
    final session = _session;
    if (session == null || !session.isActive) {
      throw StateError('No active session to mark a lap in.');
    }
    final now = _now();
    final elapsedSeconds = _elapsedDurationSeconds(session, now);
    final previous = session.laps.isEmpty ? null : session.laps.last;
    if (now.difference(previous?.at ?? session.startedAt) <
            const Duration(seconds: 1) ||
        elapsedSeconds <= (previous?.elapsedSeconds ?? 0)) {
      return session;
    }
    final marked = session.copyWith(
      laps: [
        ...session.laps,
        RecordingLapMark(at: now, elapsedSeconds: elapsedSeconds),
      ],
    );
    _session = marked;
    await _store.saveSession(marked);
    return marked;
  }

  /// Mirrors the native recorders: the changed setting applies from the next
  /// fix on, and turning auto-pause off ends an automatic pause.
  @override
  Future<void> updateAutoPause(MovementAutoPauseConfig config) async {
    await _waitForPendingPositions();
    final session = _session;
    if (session == null || !session.isActive) {
      throw StateError('No active session to change auto-pause in.');
    }
    final now = _now();
    final resumes = !config.enabled && session.pausedAutomatically;
    var updated = session.copyWith(
      autoPauseEnabled: config.enabled,
      autoPauseDelaySeconds: config.pauseDelay.inSeconds,
    );
    if (resumes) {
      updated = updated.copyWith(
        status: ActiveActivityStatus.recording,
        resumedAt: now,
        pausedAt: null,
        pauses: _pausesEndedAt(session, now),
        pausedAutomatically: false,
      );
      _resumedFromPause = true;
    }
    _session = updated;
    _autoPauseDetector = MovementAutoPauseDetector(config: config)
      ..reset(movementAt: now);
    await _store.saveSession(updated);
    if (resumes) {
      _emit(ActivityRecorderEvent.autoResumed(updated));
    }
  }

  @override
  Future<ActiveActivitySession?> stop() async {
    final session = _session;
    if (session == null) {
      return null;
    }
    await _cancelStream();
    await _waitForPendingPositions();
    final endedAt = _now();
    final completed = session.copyWith(
      status: ActiveActivityStatus.completed,
      elapsedDurationSeconds: _elapsedDurationSeconds(session, endedAt),
      endedAt: endedAt,
      pauses: _pausesEndedAt(session, endedAt),
    );
    _session = completed;
    await _store.complete(completed);
    _emit(ActivityRecorderEvent.stopped(completed));
    _diagnostics.recordBreadcrumbSync(
      DiagnosticsEvents.activityRecorderStopped,
      details: {'segmentCount': completed.currentSegmentIndex + 1},
    );
    return completed;
  }

  @override
  Future<void> discard() async {
    await _cancelStream();
    await _waitForPendingPositions();
    _session = null;
    _lastPoint = null;
    _resumedFromPause = false;
    _autoPauseDetector = null;
    await _store.clear();
    _emit(const ActivityRecorderEvent.recoverableStateChanged(null));
  }

  @override
  Future<List<RecordedActivityPoint>> drain({
    int sinceOffset = 0,
    required int limit,
  }) async {
    await _waitForPendingPositions();
    final stored = await _store.readPoints(sinceOffset: sinceOffset);
    final points = stored.length > limit ? stored.sublist(0, limit) : stored;
    _diagnostics.recordBreadcrumbSync(
      DiagnosticsEvents.activityPointBatchDrained,
      details: {'pointCount': points.length, 'sinceOffset': sinceOffset},
    );
    return points;
  }

  @override
  Future<ActiveActivitySession?> recoverActiveSession() async {
    await _waitForPendingPositions();
    var session = await _store.loadSession();
    _session = session;
    if (session != null) {
      final points = await _store.readPoints();
      _lastPoint = points.isEmpty ? null : points.last;
      _nextPointOffset = points.length;
      // Rebuild the detector from the session's own snapshotted config (not
      // whatever the current app preference is) so a recovered recording keeps
      // behaving the way it did when it started.
      _autoPauseDetector = MovementAutoPauseDetector(
        config: MovementAutoPauseConfig(
          enabled: session.autoPauseEnabled,
          pauseDelay: Duration(seconds: session.autoPauseDelaySeconds),
        ),
      )..reset(movementAt: _lastPoint?.timestamp ?? _now());
      if (session.status == ActiveActivityStatus.failed ||
          (session.status == ActiveActivityStatus.recording &&
              _positionSubscription == null)) {
        final reference =
            _lastPoint?.timestamp ?? session.resumedAt ?? session.startedAt;
        session = session.copyWith(
          status: ActiveActivityStatus.paused,
          pausedAt: _now(),
          endedAt: null,
          pausedAutomatically: false,
          elapsedDurationSeconds: session.status == ActiveActivityStatus.failed
              ? session.elapsedDurationSeconds
              : _elapsedDurationSeconds(session, reference),
        );
        _session = session;
        await _store.saveSession(session);
      } else if (session.status == ActiveActivityStatus.paused &&
          session.pausedAutomatically) {
        _startStream();
      }
    }
    _emit(ActivityRecorderEvent.recoverableStateChanged(session));
    return session;
  }

  @override
  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    await _positionSubscription?.cancel();
    _positionSubscription = null;
    await _waitForPendingPositions();
    await _eventController.close();
  }

  void _startStream() {
    if (_positionSubscription != null) {
      return;
    }
    final distanceFilter = _session?.autoPauseEnabled == true
        ? autoPauseDistanceFilterMeters
        : LocationDistanceFilters.recordingMeters;
    try {
      _positionSubscription = _positions(distanceFilter)
          .listen(_onPosition, onError: _onStreamError);
    } catch (error, stackTrace) {
      _diagnostics.recordErrorSync(
        error,
        stackTrace,
        source: DiagnosticsSources.activityRecorder,
      );
      _emit(
        const ActivityRecorderEvent.failed(
          ActivityRecorderFailureReason.locationStreamFailed,
        ),
      );
    }
  }

  Future<void> _cancelStream() async {
    final subscription = _positionSubscription;
    _positionSubscription = null;
    await subscription?.cancel();
  }

  void _onPosition(Position position) {
    _positionQueue = _positionQueue
        .then((_) => _handlePosition(position))
        .catchError(_handlePositionError);
  }

  Future<void> _handlePosition(Position position) async {
    if (_disposed) {
      return;
    }
    final session = _session;
    if (session == null) {
      return;
    }
    if (session.status == ActiveActivityStatus.paused) {
      // A manual pause cancels the stream entirely (see `pause()`), so only
      // an auto-paused session can still be receiving positions here. This
      // guard also protects against a stray in-flight position delivered
      // just as a manual pause took effect.
      if (session.pausedAutomatically) {
        await _handleAutoPausedPosition(session, position);
      }
      return;
    }
    if (session.status != ActiveActivityStatus.recording) {
      return;
    }
    await _handleActivePosition(session, position);
  }

  Future<void> _handleActivePosition(
    ActiveActivitySession session,
    Position position,
  ) async {
    final trackPoint = trackPointFromPosition(position);
    var segmentIndex = session.currentSegmentIndex;
    final candidate = RecordedActivityPoint.fromTrackPoint(
      trackPoint,
      segmentIndex: segmentIndex,
    );

    // Feed the auto-pause detector before the accuracy gate below, so
    // stillness timing advances from wall-clock progress on every fix
    // (including noisy ones the detector itself discounts as movement
    // evidence), matching the native recorders.
    final autoPauseTransition =
        _autoPauseDetector?.onActivePoint(candidate) ??
        MovementAutoPauseTransition.none;
    if (autoPauseTransition == MovementAutoPauseTransition.autoPause) {
      await _transitionToAutoPaused(session, at: candidate.timestamp);
      return;
    }

    // Drop low-accuracy fixes before they enter the track, matching the native
    // recorder. This removes "ghost" points from coarse providers rather than
    // merely splitting them into a new segment.
    final accuracy = trackPoint.horizontalAccuracyMeters;
    if (accuracy != null && accuracy > _segmentPolicy.maxAccuracyMeters) {
      return;
    }
    final decision = _segmentPolicy.evaluate(
      previous: _lastPoint,
      next: candidate,
      resumedFromPause: _resumedFromPause,
    );
    _resumedFromPause = false;
    if (decision.requiresNewSegment && _lastPoint != null) {
      _recordTrackingStall(decision, previous: _lastPoint!, next: candidate);
      segmentIndex += 1;
    }
    final point = segmentIndex == candidate.segmentIndex
        ? candidate
        : RecordedActivityPoint.fromTrackPoint(
            trackPoint,
            segmentIndex: segmentIndex,
          );

    try {
      await _store.appendPoints([point]);
    } catch (error, stackTrace) {
      _diagnostics.recordErrorSync(
        error,
        stackTrace,
        source: DiagnosticsSources.activityRecorder,
      );
      _emit(
        const ActivityRecorderEvent.failed(
          ActivityRecorderFailureReason.persistenceFailed,
        ),
      );
      return;
    }

    if (segmentIndex != session.currentSegmentIndex) {
      final updated = session.copyWith(currentSegmentIndex: segmentIndex);
      _session = updated;
      await _store.saveSession(updated);
    }
    _lastPoint = point;
    _emit(
      ActivityRecorderEvent.pointBatchAvailable(
        [point],
        localSessionId: session.localSessionId,
        pointOffset: _nextPointOffset,
      ),
    );
    _nextPointOffset += 1;
  }

  /// Feeds a position received while auto-paused. The recorder keeps
  /// monitoring (the stream is never cancelled for an automatic pause) so
  /// movement can resume the recording without user interaction, but no point
  /// is persisted until hysteresis confirms movement has resumed.
  Future<void> _handleAutoPausedPosition(
    ActiveActivitySession session,
    Position position,
  ) async {
    final detector = _autoPauseDetector;
    if (detector == null) {
      return;
    }
    final trackPoint = trackPointFromPosition(position);
    final candidate = RecordedActivityPoint.fromTrackPoint(
      trackPoint,
      segmentIndex: session.currentSegmentIndex,
    );
    final transition = detector.onAutoPausedPoint(candidate);
    if (transition != MovementAutoPauseTransition.autoResume) {
      return;
    }

    final resumedAt = candidate.timestamp;
    final resumed = session.copyWith(
      status: ActiveActivityStatus.recording,
      resumedAt: resumedAt,
      pausedAt: null,
      pauses: _pausesEndedAt(session, resumedAt),
      pausedAutomatically: false,
    );
    _session = resumed;
    _resumedFromPause = true;
    await _store.saveSession(resumed);
    _emit(ActivityRecorderEvent.autoResumed(resumed));
    _diagnostics.recordBreadcrumbSync(
      DiagnosticsEvents.activityRecorderAutoResumed,
      details: {'segmentIndex': resumed.currentSegmentIndex},
    );
    // Persist this same triggering fix as the first point of the new segment,
    // matching the manual resume flow (`_resumedFromPause` forces a segment
    // break in the shared segment policy).
    await _handleActivePosition(resumed, position);
  }

  Future<void> _transitionToAutoPaused(
    ActiveActivitySession session, {
    required DateTime at,
  }) async {
    // Back-date the pause to when movement last stopped so the stillness delay
    // is not counted as recorded time.
    final anchor = session.resumedAt ?? session.startedAt;
    var pausedAt = _autoPauseDetector?.stillSince ?? at;
    if (pausedAt.isAfter(at)) {
      pausedAt = at;
    } else if (pausedAt.isBefore(anchor)) {
      pausedAt = anchor;
    }
    final paused = session.copyWith(
      status: ActiveActivityStatus.paused,
      elapsedDurationSeconds: _elapsedDurationSeconds(session, pausedAt),
      pausedAt: pausedAt,
      pausedAutomatically: true,
    );
    _session = paused;
    await _store.saveSession(paused);
    _emit(ActivityRecorderEvent.autoPaused(paused));
    _diagnostics.recordBreadcrumbSync(
      DiagnosticsEvents.activityRecorderAutoPaused,
      details: {'segmentIndex': paused.currentSegmentIndex},
    );
  }

  Future<void> _waitForPendingPositions() => _positionQueue;

  void _handlePositionError(Object error, StackTrace stackTrace) {
    _diagnostics.recordErrorSync(
      error,
      stackTrace,
      source: DiagnosticsSources.activityRecorder,
    );
    _emit(
      const ActivityRecorderEvent.failed(
        ActivityRecorderFailureReason.persistenceFailed,
      ),
    );
  }

  void _onStreamError(Object error, StackTrace stackTrace) {
    _diagnostics.recordErrorSync(
      error,
      stackTrace,
      source: DiagnosticsSources.activityRecorder,
    );
    _emit(
      const ActivityRecorderEvent.failed(
        ActivityRecorderFailureReason.locationStreamFailed,
      ),
    );
  }

  void _emit(ActivityRecorderEvent event) {
    if (_disposed || _eventController.isClosed) {
      return;
    }
    _eventController.add(event);
  }

  void _recordTrackingStall(
    ActivitySegmentDecision decision, {
    required RecordedActivityPoint previous,
    required RecordedActivityPoint next,
  }) {
    if (!_isTrackingStallReason(decision.reason)) {
      return;
    }
    final gapSeconds = next.timestamp.difference(previous.timestamp).inSeconds;
    _diagnostics.recordBreadcrumbSync(
      DiagnosticsEvents.activityTrackingStall,
      details: {
        'reason': decision.reason.name,
        'gapSeconds': gapSeconds < 0 ? 0 : gapSeconds,
        'nextSegmentIndex': next.segmentIndex + 1,
      },
    );
  }

  bool _isTrackingStallReason(ActivitySegmentBreakReason reason) {
    return switch (reason) {
      ActivitySegmentBreakReason.timeGap ||
      ActivitySegmentBreakReason.impossibleSpeed ||
      ActivitySegmentBreakReason.poorAccuracy ||
      ActivitySegmentBreakReason.recoveryBoundary => true,
      ActivitySegmentBreakReason.none ||
      ActivitySegmentBreakReason.pauseResume => false,
    };
  }

  /// Mirrors the native `SessionTiming.pausesEndedAt`.
  List<TimeSpan>? _pausesEndedAt(ActiveActivitySession session, DateTime at) {
    final pausedAt = session.pausedAt;
    return [
      ...?session.pauses,
      if (session.status == ActiveActivityStatus.paused &&
          pausedAt != null &&
          at.isAfter(pausedAt))
        (start: pausedAt, end: at),
    ];
  }

  int _elapsedDurationSeconds(
    ActiveActivitySession session,
    DateTime reference,
  ) {
    if (session.status == ActiveActivityStatus.paused) {
      return session.elapsedDurationSeconds;
    }
    final anchor = session.resumedAt ?? session.startedAt;
    final segmentSeconds = reference.difference(anchor).inSeconds;
    return session.elapsedDurationSeconds +
        (segmentSeconds < 0 ? 0 : segmentSeconds);
  }
}

/// [position] as a track point; readings the platform marks unknown
/// (negative or non-finite) are `null`.
ActivityTrackPoint trackPointFromPosition(Position position) {
  return ActivityTrackPoint(
    latitude: position.latitude,
    longitude: position.longitude,
    timestamp: position.timestamp,
    elevationMeters: _finiteOrNull(position.altitude),
    speedMetersPerSecond: _nonNegativeOrNull(position.speed),
    headingDegrees: _headingOrNull(position.heading),
    horizontalAccuracyMeters: _nonNegativeOrNull(position.accuracy),
    verticalAccuracyMeters: _nonNegativeOrNull(position.altitudeAccuracy),
    speedAccuracyMetersPerSecond: _nonNegativeOrNull(position.speedAccuracy),
    headingAccuracyDegrees: _nonNegativeOrNull(position.headingAccuracy),
  );
}

double? _finiteOrNull(double value) {
  return value.isFinite ? value : null;
}

double? _nonNegativeOrNull(double value) {
  return value.isFinite && !value.isNegative ? value : null;
}

double? _headingOrNull(double value) {
  if (!value.isFinite || value.isNegative) {
    return null;
  }
  return value.remainder(360);
}
