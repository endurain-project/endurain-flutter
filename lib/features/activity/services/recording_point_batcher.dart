import 'dart:async';

import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/recorded_activity_point.dart';
import 'package:endurain/features/activity/services/activity_location_recorder.dart';
import 'package:endurain/features/activity/services/live_recording_session.dart';
import 'package:endurain/features/activity/services/recorded_track_reader.dart';

/// Folds the recorder's point batches into the [LiveRecordingSession],
/// reconciling them with the recorder's stored-entry offsets so that no point
/// is applied twice and gaps (batches missed while backgrounded) are drained.
class RecordingPointBatcher {
  RecordingPointBatcher({
    required this._session,
    required this._reader,
    required this._toTrackPoint,
  });

  /// Points between two progress breadcrumbs.
  static const int _milestonePoints = 25;

  final LiveRecordingSession _session;
  final RecordedTrackReader _reader;
  final ActivityTrackPoint Function(RecordedActivityPoint) _toTrackPoint;

  Future<void> _queue = Future<void>.value();
  int _nextPointOffset = 0;
  int _lastMilestone = 0;
  TrackRunSplitter _splitter = TrackRunSplitter();

  /// Forgets all offsets, for a new or discarded recording.
  void reset() {
    _nextPointOffset = 0;
    _lastMilestone = 0;
    _splitter = TrackRunSplitter();
  }

  /// Resumes from a recovered recording rebuilt from [stored].
  void restore(StoredTrack stored) {
    _nextPointOffset = stored.storedCount;
    _lastMilestone = stored.track.pointCount;
    _splitter = TrackRunSplitter(lastSegmentIndex: stored.lastSegmentIndex);
  }

  /// Batches are applied strictly in arrival order.
  void enqueue(ActivityRecorderEvent event) {
    _queue = _queue.then((_) => _handlePointBatch(event));
  }

  Future<void> _handlePointBatch(ActivityRecorderEvent event) async {
    final pointOffset = event.pointOffset;
    final sessionId = event.localSessionId;
    if (!_isLiveFor(sessionId) || pointOffset == null || pointOffset < 0) {
      return;
    }
    try {
      if (pointOffset > _nextPointOffset) {
        await for (final page in _reader.pages(sinceOffset: _nextPointOffset)) {
          // A pause or stop that landed during the drain leaves the gap for
          // the next batch or the final drain; it is not a save failure.
          if (!_isLiveFor(sessionId)) {
            return;
          }
          _apply(page.points, pointOffset: page.offset);
        }
        if (!_isLiveFor(sessionId)) {
          return;
        }
      }
      if (pointOffset <= _nextPointOffset) {
        _apply(event.points, pointOffset: pointOffset);
      } else {
        _session.fail(ActivityRecordingError.localSaveFailed);
      }
    } catch (error, stackTrace) {
      if (_session.isCurrent(sessionId)) {
        _session.failWith(
          error,
          stackTrace,
          ActivityRecordingError.localSaveFailed,
        );
      }
    }
  }

  bool _isLiveFor(String? sessionId) =>
      _session.isCurrent(sessionId) && _session.isRecording;

  void _apply(List<RecordedActivityPoint> points, {required int pointOffset}) {
    // Offsets count the recorder's stored entries, which can exceed the
    // parsed points when a malformed entry was skipped.
    final sourceCount = RecordedActivityPointBatch.sourceCountOf(points);
    if (!_session.isRecording || sourceCount == 0) {
      return;
    }
    final skipCount = _nextPointOffset - pointOffset;
    if (skipCount < 0 || skipCount >= sourceCount) {
      return;
    }
    // Trim the overlap by stored-entry index, not by parsed position: a
    // skipped entry before the cut would otherwise shift it by one.
    final sourceIndices = RecordedActivityPointBatch.sourceIndicesOf(points);
    final newPoints = <RecordedActivityPoint>[
      for (var i = 0; i < points.length; i++)
        if (sourceIndices[i] >= skipCount) points[i],
    ];
    _nextPointOffset = pointOffset + sourceCount;
    if (newPoints.isEmpty) {
      return;
    }

    // Apply the whole batch with a single state emission: a background drain
    // can deliver hundreds of points at once. Appending costs time
    // proportional to the batch, not to the whole track.
    final state = _session.state;
    final updated = state.appendTrackRuns(
      _splitter.split(
        newPoints,
        segmentHasPoints: state.track.lastSegmentHasPoints,
        toTrackPoint: _toTrackPoint,
      ),
    );
    _session.emit(updated);
    _recordMilestone(updated.track.pointCount);
  }

  void _recordMilestone(int pointCount) {
    if (pointCount == 1 || pointCount - _lastMilestone >= _milestonePoints) {
      _lastMilestone = pointCount;
      _session.recordProgress(DiagnosticsEvents.activityPointMilestone);
    }
  }
}
