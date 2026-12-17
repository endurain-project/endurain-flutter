import 'dart:math' as math;

import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/split_interval.dart';
import 'package:endurain/features/activity/services/split_threshold_calculator.dart';

/// Where a recording stands in its splits.
///
/// [current] and [last] are seconds for a [SplitIntervalUnit.distance] split
/// and metres for a [SplitIntervalUnit.time] split: what the split holds on
/// the axis its length is not measured on.
class SplitProgress {
  const SplitProgress({required this.unit, this.current, this.last});

  final SplitIntervalUnit unit;

  /// What the split in progress holds so far, or `null` when its start is not
  /// known (a recording picked up after the app was killed, past its first
  /// split).
  final double? current;

  /// What the last completed split held, or `null` until one completes.
  final double? last;
}

/// Follows the splits of one recording from its cumulative distance and
/// moving time.
///
/// A boundary is found with [SplitThresholdCalculator], and the value on the
/// other axis at that boundary is interpolated between the two samples around
/// it, so a split reports the instant it closed rather than the next sample.
class SplitTracker {
  SplitTracker(this.interval);

  final SplitInterval interval;

  bool _seeded = false;
  int _index = 0;
  double _previousPrimary = 0;
  double _previousOther = 0;

  /// The value on the other axis where the split in progress began, or `null`
  /// when unknown.
  double? _boundaryOther = 0;
  double? _last;

  bool get _byDistance => interval.unit == SplitIntervalUnit.distance;

  /// The progress after a sample of [distanceMeters] covered in [seconds] of
  /// moving time. Samples never move backwards: a smaller value, such as a
  /// revised distance, is held at the last one.
  SplitProgress update({
    required double distanceMeters,
    required double seconds,
  }) {
    final primary = _byDistance ? distanceMeters : seconds;
    final other = _byDistance ? seconds : distanceMeters;
    final intervalValue = _byDistance
        ? interval.distanceMeters
        : interval.timeSeconds.toDouble();

    if (!_seeded) {
      _seeded = true;
      _index = (primary / intervalValue).floor();
      // Before the first boundary the split began where the recording did.
      _boundaryOther = _index == 0 ? 0 : null;
      _previousPrimary = primary;
      _previousOther = other;
    } else {
      final newPrimary = math.max(primary, _previousPrimary);
      final newOther = math.max(other, _previousOther);
      final crossing = SplitThresholdCalculator.latestCrossing(
        intervalValue: intervalValue,
        previousCumulative: _previousPrimary,
        newCumulative: newPrimary,
        lastCrossedIndex: _index,
      );
      if (crossing != null) {
        final boundary =
            _previousOther +
            crossing.interpolationFraction * (newOther - _previousOther);
        final start = _boundaryOther;
        // A gap that skipped boundaries leaves no single split to report.
        _last = start != null && crossing.thresholdIndex == _index + 1
            ? boundary - start
            : null;
        _index = crossing.thresholdIndex;
        _boundaryOther = boundary;
      }
      _previousPrimary = newPrimary;
      _previousOther = newOther;
    }

    final start = _boundaryOther;
    return SplitProgress(
      unit: interval.unit,
      current: start == null ? null : _previousOther - start,
      last: _last,
    );
  }
}

/// Follows the splits of the active recording, starting over for each one.
class RecordingSplitsTracker {
  SplitTracker? _tracker;
  ActivityType? _type;

  /// The splits of [state], with splits of length [interval], or `null` while
  /// no recording is active.
  ///
  /// A recording of another type, or a change of [interval], starts the
  /// tracking over from the recording's current position.
  SplitProgress? update(ActivityRecordingState state, SplitInterval interval) {
    if (!state.isActive) {
      _tracker = null;
      _type = null;
      return null;
    }
    if (_tracker == null ||
        _type != state.activityType ||
        _tracker!.interval != interval) {
      _tracker = SplitTracker(interval);
      _type = state.activityType;
    }
    return _tracker!.update(
      distanceMeters: state.track.stats.distanceMeters,
      seconds: state.displayDurationSeconds.toDouble(),
    );
  }
}
