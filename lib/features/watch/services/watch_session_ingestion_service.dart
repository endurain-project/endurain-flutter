import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/utils/tcx_document_builder.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/recorded_activity_point.dart';
import 'package:endurain/features/activity/models/recorded_track.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/services/activity_finalizer.dart';
import 'package:endurain/features/activity/services/recorded_track_reader.dart';
import 'package:endurain/features/watch/models/watch_session_handoff.dart';
import 'package:endurain/features/watch/repositories/watch_ingestion_ledger.dart';
import 'package:flutter/foundation.dart';

/// Outcome of ingesting a single [WatchSessionHandoff].
enum WatchIngestionOutcome {
  /// The session was stored as a local activity: converted to GPX, or to TCX
  /// when it has no route (an indoor or treadmill workout).
  ingested,

  /// A local activity for this watch session already exists. The handoff is
  /// still acknowledged so the watch can drop its copy.
  duplicate,

  /// The watch has not finished the session yet; leave it queued.
  incomplete,

  /// The session carried nothing at all: no points, no heart-rate readings and
  /// no recorded duration (for example a workout started and immediately
  /// discarded). Nothing is lost by dropping it, so the handoff is
  /// acknowledged.
  empty,

  /// The session carried points, but none this app version can read (a newer
  /// point schema, say). Left queued, NOT acknowledged, so a later app version
  /// can still ingest it instead of the watch deleting the only copy.
  unreadable,

  /// Persisting failed. The handoff must NOT be acknowledged so the watch
  /// re-delivers it later.
  failed,
}

/// Result of one ingestion attempt.
class WatchIngestionResult {
  const WatchIngestionResult(this.outcome, {this.localActivityId});

  final WatchIngestionOutcome outcome;
  @visibleForTesting
  final String? localActivityId;

  /// Whether the handoff may be dropped by the watch: only once it is stored,
  /// already stored, or provably empty. Everything else stays queued.
  bool get isAcknowledgeable =>
      outcome == WatchIngestionOutcome.ingested ||
      outcome == WatchIngestionOutcome.duplicate ||
      outcome == WatchIngestionOutcome.empty;
}

/// Converts a watch-recorded session into the phone's existing activity
/// representation: a GPX file (a TCX file for a session without a route) plus
/// a `LocalActivityRecord` with a `pending` upload status, which the durable
/// upload queue then drains.
///
/// Ingestion is **idempotent**: the local activity id is derived
/// deterministically from the watch source and session id, and every ingested
/// id is kept in a [WatchIngestionLedger]. A re-delivered handoff is reported
/// as a duplicate instead of creating a second activity, even when the user
/// has since deleted the local record.
class WatchSessionIngestionService {
  WatchSessionIngestionService({
    required LocalActivityRepository repository,
    required WatchIngestionLedger ledger,
    required ActivityFinalizer finalizer,
    required bool watchSavesToHealth,
    DiagnosticsRecorder? diagnostics,
  }) : _repository = repository,
       _ledger = ledger,
       _finalizer = finalizer,
       _watchSavesToHealth = watchSavesToHealth,
       _diagnostics = diagnostics ?? const NoopDiagnosticsRecorder();

  final LocalActivityRepository _repository;
  final WatchIngestionLedger _ledger;
  final ActivityFinalizer _finalizer;

  /// Whether the watch saves its workouts to Health itself (the Apple Watch
  /// app), so the phone must not save them again.
  final bool _watchSavesToHealth;
  final DiagnosticsRecorder _diagnostics;

  /// Deterministic local activity id for a watch session.
  ///
  /// Restricted to the character set the activity file storage accepts so the
  /// record id and its file name stay in a one-to-one relationship. The
  /// encoding is injective: letters, digits, and `-` pass through, and every
  /// other UTF-16 code unit (including `_` itself) becomes `_` plus four hex
  /// digits. Two distinct session ids therefore never share a local id, so one
  /// session can never be mistaken for a duplicate of another and dropped.
  static String localActivityIdFor(WatchSessionHandoff handoff) {
    final encoded = StringBuffer();
    for (final unit in handoff.sessionId.codeUnits) {
      if (_isPassthrough(unit)) {
        encoded.writeCharCode(unit);
      } else {
        encoded
          ..write('_')
          ..write(unit.toRadixString(16).padLeft(4, '0'));
      }
    }
    return 'watch_${handoff.source.name}_$encoded';
  }

  static bool _isPassthrough(int unit) =>
      (unit >= 0x30 && unit <= 0x39) || // 0-9
      (unit >= 0x41 && unit <= 0x5a) || // A-Z
      (unit >= 0x61 && unit <= 0x7a) || // a-z
      unit == 0x2d; // -

  Future<WatchIngestionResult> ingest(WatchSessionHandoff handoff) async {
    if (!handoff.isComplete) {
      return const WatchIngestionResult(WatchIngestionOutcome.incomplete);
    }

    final localActivityId = localActivityIdFor(handoff);
    try {
      if (await _ledger.contains(localActivityId)) {
        return WatchIngestionResult(
          WatchIngestionOutcome.duplicate,
          localActivityId: localActivityId,
        );
      }
      final existing = await _repository.get(localActivityId);
      if (existing != null) {
        // Stored by an earlier pass whose ledger write did not land; record it
        // now so a later deletion of the local record cannot re-import it.
        await _ledger.record(
          localActivityId,
          healthWorkoutId: handoff.healthWorkoutId,
        );
        return WatchIngestionResult(
          WatchIngestionOutcome.duplicate,
          localActivityId: localActivityId,
        );
      }

      final runs = TrackRunSplitter().split(
        handoff.points,
        segmentHasPoints: false,
        toTrackPoint: (point) => point.toTrackPoint(),
      );
      final state = _stateFor(handoff, localActivityId, runs);
      final hasRoute = state.track.pointCount > 0;
      if (!hasRoute) {
        final outcome = _outcomeForTracklessSession(handoff);
        if (outcome != null) {
          _diagnostics.recordBreadcrumbSync(
            DiagnosticsEvents.watchSessionDeferred,
            details: {'source': handoff.source.name, 'reason': outcome.name},
          );
          return WatchIngestionResult(outcome);
        }
      }

      if (hasRoute) {
        await _finalizer.finalize(
          state: state,
          pages: Stream.value(runs),
          id: localActivityId,
          connectionOrigin: handoff.session.connectionOrigin,
          connectionProfileId: handoff.session.connectionProfileId,
          saveToHealth: !_watchSavesToHealth,
        );
      } else {
        await _finalizer.finalizeWithoutRoute(
          state: state,
          heartRate: _heartRateBySegment(handoff),
          distanceMeters: handoff.distanceMeters,
          id: localActivityId,
          connectionOrigin: handoff.session.connectionOrigin,
          connectionProfileId: handoff.session.connectionProfileId,
          saveToHealth: !_watchSavesToHealth,
        );
      }
      await _ledger.record(
        localActivityId,
        healthWorkoutId: handoff.healthWorkoutId,
      );

      // Sanitized breadcrumb only: counts and the watch platform, never
      // coordinates or device identifiers.
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.watchSessionIngested,
        details: {
          'source': handoff.source.name,
          'points': state.track.pointCount,
          'dropped_points': handoff.droppedPointCount,
          'heart_rate_readings': handoff.heartRate.length,
          'has_route': hasRoute,
        },
      );
      return WatchIngestionResult(
        WatchIngestionOutcome.ingested,
        localActivityId: localActivityId,
      );
    } catch (error) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.watchSessionIngestFailed,
        details: {
          'source': handoff.source.name,
          'type': error.runtimeType.toString(),
        },
      );
      return WatchIngestionResult(
        WatchIngestionOutcome.failed,
        localActivityId: localActivityId,
      );
    }
  }

  /// Classifies a session that produced no track points, or returns `null`
  /// when it is stored without a route: it has a duration or heart-rate
  /// readings.
  WatchIngestionOutcome? _outcomeForTracklessSession(
    WatchSessionHandoff handoff,
  ) {
    if (handoff.droppedPointCount > 0) {
      return WatchIngestionOutcome.unreadable;
    }
    final session = handoff.session;
    final endedAt = session.endedAt;
    final hasDuration =
        session.elapsedDurationSeconds > 0 ||
        (endedAt != null && endedAt.isAfter(session.startedAt));
    return hasDuration || handoff.heartRate.isNotEmpty
        ? null
        : WatchIngestionOutcome.empty;
  }

  /// The heart-rate readings of [handoff], one list per segment in segment
  /// order.
  List<List<TcxTrackPoint>> _heartRateBySegment(WatchSessionHandoff handoff) {
    final bySegment = <int, List<TcxTrackPoint>>{};
    for (final reading in handoff.heartRate) {
      bySegment
          .putIfAbsent(reading.segmentIndex, () => [])
          .add(reading.toTrackPoint());
    }
    return [
      for (final segment in bySegment.keys.toList()..sort())
        bySegment[segment]!,
    ];
  }

  /// Rebuilds the completed recording state the GPX, TCX and summary builders
  /// expect from [runs], split with the same segment semantics as the phone
  /// recorders: consecutive points sharing a
  /// [RecordedActivityPoint.segmentIndex] form one track segment, so pauses and
  /// gaps stay visible as track breaks.
  ActivityRecordingState _stateFor(
    WatchSessionHandoff handoff,
    String localActivityId,
    List<TrackRun> runs,
  ) {
    final session = handoff.session;
    var endedAt = session.endedAt;
    if (endedAt == null && handoff.points.isNotEmpty) {
      endedAt = handoff.points.last.timestamp;
    } else if (endedAt == null && handoff.heartRate.isNotEmpty) {
      endedAt = handoff.heartRate.last.time;
    }

    return ActivityRecordingState(
      status: ActivityRecordingStatus.completed,
      activityType: session.activityType,
      startedAt: session.startedAt,
      endedAt: endedAt,
      localActivityId: localActivityId,
      elapsedDurationSeconds: session.elapsedDurationSeconds,
      track: RecordedTrack(activityType: session.activityType).append(runs),
    );
  }
}
