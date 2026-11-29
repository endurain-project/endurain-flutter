import 'dart:async';

import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/recorded_activity_point.dart';
import 'package:endurain/features/activity/services/activity_location_recorder.dart';
import 'package:endurain/features/activity/services/recorded_track_reader.dart';

/// Folds the recorder's point batches into the live [ActivityRecordingState],
/// reconciling them with the recorder's stored-entry offsets so that no point
/// is applied twice and gaps (batches missed while backgrounded) are drained.
class RecordingPointBatcher {
  RecordingPointBatcher({
    required RecordedTrackReader reader,
    required ActivityTrackPoint Function(RecordedActivityPoint) toTrackPoint,
    required ActivityRecordingState Function() readState,
    required void Function(ActivityRecordingState) emit,
    required bool Function(String? sessionId) isCurrentSession,
    required void Function(Object error, StackTrace stackTrace) onSaveFailed,
    required void Function() onSaveGap,
    required void Function(int pointCount) onApplied,
  }) : _reader = reader,
       _toTrackPoint = toTrackPoint,
       _readState = readState,
       _emit = emit,
       _isCurrentSession = isCurrentSession,
       _onSaveFailed = onSaveFailed,
       _onSaveGap = onSaveGap,
       _onApplied = onApplied;

  final RecordedTrackReader _reader;
  final ActivityTrackPoint Function(RecordedActivityPoint) _toTrackPoint;
  final ActivityRecordingState Function() _readState;
  final void Function(ActivityRecordingState) _emit;
  final bool Function(String? sessionId) _isCurrentSession;
  final void Function(Object error, StackTrace stackTrace) _onSaveFailed;
  final void Function() _onSaveGap;
  final void Function(int pointCount) _onApplied;

  Future<void> _queue = Future<void>.value();
  int _nextPointOffset = 0;
  TrackRunSplitter _splitter = TrackRunSplitter();

  /// Forgets all offsets, for a new or discarded recording.
  void reset() {
    _nextPointOffset = 0;
    _splitter = TrackRunSplitter();
  }

  /// Resumes from a recovered recording rebuilt from [stored].
  void restore(StoredTrack stored) {
    _nextPointOffset = stored.storedCount;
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
        _onSaveGap();
      }
    } catch (error, stackTrace) {
      if (_isCurrentSession(sessionId)) {
        _onSaveFailed(error, stackTrace);
      }
    }
  }

  bool _isLiveFor(String? sessionId) =>
      _isCurrentSession(sessionId) &&
      _readState().status == ActivityRecordingStatus.recording;

  void _apply(List<RecordedActivityPoint> points, {required int pointOffset}) {
    // Offsets count the recorder's stored entries, which can exceed the
    // parsed points when a malformed entry was skipped.
    final sourceCount = RecordedActivityPointBatch.sourceCountOf(points);
    final state = _readState();
    if (state.status != ActivityRecordingStatus.recording || sourceCount == 0) {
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
    final updated = state.appendTrackRuns(
      _splitter.split(
        newPoints,
        segmentHasPoints: state.track.lastSegmentHasPoints,
        toTrackPoint: _toTrackPoint,
      ),
    );
    _emit(updated);
    _onApplied(updated.track.pointCount);
  }
}
