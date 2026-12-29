import 'package:endurain/features/activity/models/recorded_activity_point.dart';
import 'package:endurain/features/activity/services/geo_distance.dart';
import 'package:endurain/features/activity/services/movement_auto_pause_config.dart';

/// The result of feeding a point into [MovementAutoPauseDetector].
enum MovementAutoPauseTransition {
  /// No pause/resume boundary was crossed.
  none,

  /// Stillness has persisted for at least the configured delay; the caller
  /// should transition the recording to auto-paused.
  autoPause,

  /// Enough consecutive movement has been observed while auto-paused; the
  /// caller should resume the recording (starting a new track segment).
  autoResume,
}

/// Detects when an active recording should auto-pause due to inactivity, and
/// when it should auto-resume once movement is observed again.
///
/// This is pure logic with no platform dependency, used by the Dart
/// geolocator test recorder and as the reference for the vectors; the native Android/iOS recorders implement
/// the same algorithm directly (see `MovementAutoPauseDetector.kt` and
/// `MovementAutoPauseDetector.swift`) since they cannot depend on Dart code.
/// All three run the shared vectors in
/// `test/fixtures/movement_auto_pause_vectors.json`; extend that file when
/// changing the algorithm.
///
/// Each fix is one of three things:
///  * moving: its reported speed reaches the threshold or, without a reported
///    speed, it is further from an earlier accurate fix (the anchor) than both
///    fixes' accuracy explains;
///  * still: its reported speed is below the threshold or, without a reported
///    speed, somebody walking would have left the anchor's accuracy radius by
///    now and this fix has not;
///  * unknown: its accuracy is poor, or it has no speed and it is too early
///    for its distance from the anchor to tell.
///
/// Only time known to be still counts towards the pause delay, so poor GPS
/// alone never pauses a recording: unknown time moves the start of the
/// stillness forward. It is given back when a later fix shows that the user
/// stayed near the anchor all along. A gap between accurate fixes is not
/// stillness either when the user moved away during it.
class MovementAutoPauseDetector {
  MovementAutoPauseDetector({required this.config});

  final MovementAutoPauseConfig config;

  /// The accurate fix later ones are compared with.
  RecordedActivityPoint? _anchor;
  DateTime? _stillSince;

  /// The time stillness was last timed to.
  DateTime? _timedTo;

  /// How far unknown fixes moved [_stillSince] since [_anchor].
  Duration _unknownSinceAnchor = Duration.zero;
  int _consecutiveMovingSamples = 0;

  /// When the current stillness started: the last movement, moved forward by
  /// the time nothing is known about. Callers back-date an auto-pause to it so
  /// the stillness delay is not counted as recorded time.
  DateTime? get stillSince => _stillSince;

  /// Resets all tracked history.
  ///
  /// Call this whenever the recording (re)starts or transitions between
  /// manual and auto pause/resume, so stale movement history from before the
  /// reset can never trigger a spurious transition afterward.
  void reset({DateTime? movementAt}) {
    _anchor = null;
    _stillSince = movementAt;
    _timedTo = movementAt;
    _unknownSinceAnchor = Duration.zero;
    _consecutiveMovingSamples = 0;
  }

  /// Feeds [point] while the recording is actively collecting (not paused).
  ///
  /// Returns [MovementAutoPauseTransition.autoPause] on a still fix once
  /// stillness has persisted for at least
  /// [MovementAutoPauseConfig.pauseDelay]; otherwise
  /// [MovementAutoPauseTransition.none]. No-ops (always returns `none`) when
  /// auto-pause is disabled.
  MovementAutoPauseTransition onActivePoint(RecordedActivityPoint point) {
    if (!config.enabled) {
      return MovementAutoPauseTransition.none;
    }
    final now = point.timestamp;
    switch (_evidence(point)) {
      case _Evidence.moving:
        _stillSince = now;
        _timedTo = now;
        return MovementAutoPauseTransition.none;
      case _Evidence.unknown:
        final unknown = _sinceTimed(now);
        _stillSince = (_stillSince ?? now).add(unknown);
        _unknownSinceAnchor += unknown;
        _timedTo = now;
        return MovementAutoPauseTransition.none;
      case _Evidence.still:
        final since = _stillSince ??= now;
        _timedTo = now;
        return now.difference(since) >= config.pauseDelay
            ? MovementAutoPauseTransition.autoPause
            : MovementAutoPauseTransition.none;
    }
  }

  /// Feeds [point] while the recording is auto-paused (monitoring continues
  /// so movement can be detected without user interaction).
  ///
  /// Returns [MovementAutoPauseTransition.autoResume] once
  /// [MovementAutoPauseConfig.consecutiveMovingSamplesToResume] fixes showed
  /// movement with no still one between them; otherwise
  /// [MovementAutoPauseTransition.none].
  MovementAutoPauseTransition onAutoPausedPoint(RecordedActivityPoint point) {
    switch (_evidence(point)) {
      case _Evidence.moving:
        _consecutiveMovingSamples++;
      case _Evidence.unknown:
        break;
      case _Evidence.still:
        _consecutiveMovingSamples = 0;
    }
    if (_consecutiveMovingSamples >= config.consecutiveMovingSamplesToResume) {
      _consecutiveMovingSamples = 0;
      _stillSince = point.timestamp;
      _timedTo = point.timestamp;
      return MovementAutoPauseTransition.autoResume;
    }
    return MovementAutoPauseTransition.none;
  }

  Duration _sinceTimed(DateTime now) {
    final elapsed = now.difference(_timedTo ?? now);
    return elapsed.isNegative ? Duration.zero : elapsed;
  }

  /// What [point] says about movement; a fix that settles it becomes the
  /// anchor for the next ones.
  _Evidence _evidence(RecordedActivityPoint point) {
    final accuracy = point.horizontalAccuracyMeters ?? 0;
    if (accuracy > config.maxAccuracyMeters) {
      return _Evidence.unknown;
    }
    final threshold = config.movingSpeedThresholdMetersPerSecond;
    final speed = point.speedMetersPerSecond;
    final anchor = _anchor;
    if (anchor == null) {
      _moveAnchor(point);
      if (speed == null) {
        return _Evidence.unknown;
      }
      return speed >= threshold ? _Evidence.moving : _Evidence.still;
    }
    final sinceAnchor = point.timestamp.difference(anchor.timestamp);
    final seconds = sinceAnchor.inMicroseconds / Duration.microsecondsPerSecond;
    final meters = geoDistanceMeters(
      anchor.latitude,
      anchor.longitude,
      point.latitude,
      point.longitude,
    );
    // Displacement inside the combined uncertainty radius is jitter, not
    // movement.
    final uncertainty = (anchor.horizontalAccuracyMeters ?? 0) + accuracy;
    final walkedMeters = threshold * seconds;
    final movedAway =
        seconds > 0 && meters > uncertainty && meters >= walkedMeters;
    final stayed = !movedAway && walkedMeters > uncertainty;

    final bool moving;
    if (speed != null) {
      moving =
          speed >= threshold || (movedAway && sinceAnchor >= config.pauseDelay);
    } else if (movedAway || stayed) {
      moving = movedAway;
    } else {
      return _Evidence.unknown;
    }
    if (stayed && !moving) {
      _stillSince = _stillSince?.subtract(_unknownSinceAnchor);
    }
    _moveAnchor(point);
    return moving ? _Evidence.moving : _Evidence.still;
  }

  void _moveAnchor(RecordedActivityPoint point) {
    _anchor = point;
    _unknownSinceAnchor = Duration.zero;
  }
}

/// What one fix says about movement (see [MovementAutoPauseDetector]).
enum _Evidence { moving, still, unknown }
