import 'dart:math' as math;

import 'package:endurain/core/utils/rounding.dart';
import 'package:endurain/core/utils/tcx_document_builder.dart';
import 'package:endurain/features/activity/models/activity_track_metrics.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/services/activity_track_outlier_filter.dart';
import 'package:endurain/features/activity/services/geo_distance.dart';
import 'package:endurain/features/activity/services/gpx_track_cleaner.dart';
import 'package:endurain/features/activity/services/track_samples.dart';

/// Computes the metrics of a finished track exactly as the Endurain server
/// (v0.22) does from the uploaded GPX or TCX file, so both show the same
/// numbers.
///
/// The pause threshold and the elevation window depend on the median sampling
/// interval of the whole track, so this runs once, on a finished track; live
/// values come from `ActivityStatsAccumulator`.
///
/// Steps are compared with the pause threshold by the difference of their
/// times in seconds, rounding included, because the server does.
///
/// `test/fixtures/server_track_metrics_vectors.json` pins the results to the
/// server's own code. Change both together.
class ActivityTrackMetricsCalculator {
  const ActivityTrackMetricsCalculator({
    this._cleaner = const GpxTrackCleaner(),
  });

  final GpxTrackCleaner _cleaner;

  /// Shortest gap between two samples that is a pause, for a track with a
  /// short sampling interval.
  static const double _minPauseSeconds = 15;

  /// A gap longer than this many median sampling intervals is a pause.
  static const double _pauseSamplingFactor = 3;
  static const int _minGapsForMedian = 3;

  /// Slowest speed that counts as moving.
  static const double _movingSpeed = 0.5;

  /// Window whose straight-line distance tells moving from GPS jitter.
  static const double _movingWindowSeconds = 10;

  /// Shortest span the speed of a step is judged over.
  static const double _movingStepSeconds = 1;

  static const double _maxSpeedWindowSeconds = 5;
  static const double _maxSpeedWindowTolerance = 1e-3;

  static const double _elevationWindowSeconds = 10;
  static const double _elevationWindowSamples = 10;

  /// Smallest change of the smoothed elevation that counts as climbing.
  static const double _elevationHysteresisMeters = 3;

  /// The metrics of the track in [track], recorded as [type].
  ActivityTrackMetrics calculate(TrackSamples track, ActivityType type) {
    final samples = _cleaner.clean(
      track.inTimeOrder,
      maxSpeedMetersPerSecond:
          ActivityTrackOutlierFilter.maxSpeedMetersPerSecond(type),
    );
    final pauseSeconds = _pauseThreshold(samples);
    final steps = _steps(samples, pauseSeconds, track.resumeTimes);

    var distance = 0.0;
    var movingSeconds = 0.0;
    for (var i = 1; i < samples.length; i += 1) {
      final step = steps[i];
      if (!step.isMoving) {
        continue;
      }
      final seconds = samples[i].seconds - samples[i - 1].seconds;
      if (seconds <= pauseSeconds) {
        movingSeconds += seconds;
      }
      if (step.speed != null && step.seconds <= pauseSeconds) {
        distance += step.meters;
      }
    }
    final elapsedSeconds = samples.isEmpty
        ? 0.0
        : samples.last.secondsSince(samples.first);
    final timerSeconds = movingSeconds > 0 ? movingSeconds : elapsedSeconds;
    final hasDistance = distance > 0;
    return ActivityTrackMetrics(
      distanceMeters: roundHalfToEven(distance).toDouble(),
      elapsedSeconds: elapsedSeconds,
      movingDurationSeconds: timerSeconds,
      averageSpeedMetersPerSecond: hasDistance ? distance / timerSeconds : null,
      maxSpeedMetersPerSecond: hasDistance
          ? _maxSpeed(samples, steps, pauseSeconds)
          : null,
      elevationGainMeters: _elevationGain(samples),
      averageHeartRateBpm: _timeWeightedMean(
        samples,
        (sample) => sample.heartRate,
        pauseSeconds,
      ),
      averagePowerWatts: _timeWeightedMean(
        samples,
        (sample) => sample.powerWatts,
        pauseSeconds,
      ),
      averageCadenceRpm: _timeWeightedMean(
        samples,
        (sample) => switch (sample.cadence) {
          // Not pedalling or stepping is no cadence.
          null || 0 => null,
          final cadence when type.hasOneLegGpxCadence => cadence * 2,
          final cadence => cadence,
        },
        pauseSeconds,
      ),
    );
  }

  /// The metrics of an activity recorded without GPS, as the server computes
  /// them from its TCX file: the elapsed time and the average heart rate come
  /// from the timed points of [track], the distance ([distanceMeters], none
  /// counts as 0) and the moving time ([movingSeconds], the elapsed time when
  /// it is not positive) from the file's lap, both as the lap holds them (see
  /// [tcxLapValue]) and the speed is the lap's distance over its time.
  ///
  /// There is no max speed: the points have no positions and the file carries
  /// no speed. Without positions there is no elevation either, and no power
  /// or cadence.
  ActivityTrackMetrics calculateWithoutRoute(
    TrackSamples track,
    ActivityType type, {
    required double movingSeconds,
    double? distanceMeters,
  }) {
    final timed = calculate(track, type);
    final distance = tcxLapValue(distanceMeters ?? 0);
    final lapSeconds = tcxLapValue(movingSeconds);
    final movingDuration = lapSeconds > 0 ? lapSeconds : timed.elapsedSeconds;
    return ActivityTrackMetrics(
      distanceMeters: roundHalfToEven(distance).toDouble(),
      elapsedSeconds: timed.elapsedSeconds,
      movingDurationSeconds: movingDuration,
      // Like the server, the speed divides the distance before rounding.
      averageSpeedMetersPerSecond: distance > 0 && movingDuration > 0
          ? distance / movingDuration
          : null,
      maxSpeedMetersPerSecond: null,
      elevationGainMeters: null,
      averageHeartRateBpm: timed.averageHeartRateBpm,
      averagePowerWatts: timed.averagePowerWatts,
      averageCadenceRpm: timed.averageCadenceRpm,
    );
  }

  static double _pauseThreshold(List<TrackSample> samples) {
    final gaps = [
      for (var i = 1; i < samples.length; i += 1)
        samples[i].secondsSince(samples[i - 1]),
    ];
    return gaps.length < _minGapsForMedian
        ? _minPauseSeconds
        : math.max(_minPauseSeconds, _pauseSamplingFactor * _medianOf(gaps));
  }

  /// The step ending at each sample, measured from the previous positioned
  /// sample of its run. A run ends at a pause.
  static List<_Step> _steps(
    List<TrackSample> samples,
    double pauseSeconds,
    Set<int> resumeTimes,
  ) {
    final steps = List.filled(samples.length, const _Step.unknown());
    var run = <int>[];
    for (var i = 0; i < samples.length; i += 1) {
      final sample = samples[i];
      if (i > 0 &&
          (sample.secondsSince(samples[i - 1]) > pauseSeconds ||
              resumeTimes.contains(sample.microseconds))) {
        _measureRun(samples, run, steps);
        run = [];
      }
      if (sample.position != null) {
        run.add(i);
      }
    }
    _measureRun(samples, run, steps);
    return steps;
  }

  /// Fills [steps] for the positioned samples of one run, whose indexes in
  /// [samples] are [run].
  static void _measureRun(
    List<TrackSample> samples,
    List<int> run,
    List<_Step> steps,
  ) {
    final times = [for (final index in run) samples[index].seconds];
    for (var i = 1; i < run.length; i += 1) {
      final previous = samples[run[i - 1]];
      final sample = samples[run[i]];
      final from = previous.position!;
      final to = sample.position!;
      final meters = geoDistanceMeters(
        from.latitude,
        from.longitude,
        to.latitude,
        to.longitude,
      );
      // GPS jitter at a stop makes each step fast but covers no distance over
      // a longer window, and the window alone blurs a clean stop, so both
      // must be fast enough.
      final movingSpeed = math.min(
        _trailingSpeed(samples, run, times, i),
        _windowSpeed(samples, run, times, i),
      );
      steps[run[i]] = _Step(
        meters: meters,
        seconds: sample.seconds - previous.seconds,
        speed: meters / sample.secondsSince(previous),
        isMoving: movingSpeed >= _movingSpeed,
      );
    }
  }

  /// The straight-line speed to the [i]th sample of a run from the latest one
  /// at least [_movingStepSeconds] before it, or the run's first.
  static double _trailingSpeed(
    List<TrackSample> samples,
    List<int> run,
    List<double> times,
    int i,
  ) {
    final anchor = math.max(
      _upperBound(times, times[i] - _movingStepSeconds) - 1,
      0,
    );
    return _straightSpeed(samples[run[anchor]], samples[run[i]]);
  }

  /// The straight-line speed over the [_movingWindowSeconds] around the [i]th
  /// sample of a run, shifted inward at the run's ends.
  static double _windowSpeed(
    List<TrackSample> samples,
    List<int> run,
    List<double> times,
    int i,
  ) {
    final low = math.min(
      math.max(times[i] - _movingWindowSeconds / 2, times.first),
      math.max(times.last - _movingWindowSeconds, times.first),
    );
    final high = math.min(low + _movingWindowSeconds, times.last);
    var start = _lowerBound(times, low);
    final end = _upperBound(times, high) - 1;
    if (start == end && start != 0) {
      // Sampled too sparsely for two samples to share a window: the step that
      // ends here is all there is.
      start = i - 1;
    }
    return _straightSpeed(samples[run[start]], samples[run[end]]);
  }

  static double _straightSpeed(TrackSample from, TrackSample to) =>
      greatCircleMeters(from.position!, to.position!) /
      (to.seconds - from.seconds);

  /// The highest mean speed over [_maxSpeedWindowSeconds] of steps without a
  /// pause, in which a step that is not moving counts as standing; the fastest
  /// step when the track has no such window.
  static double? _maxSpeed(
    List<TrackSample> samples,
    List<_Step> steps,
    double pauseSeconds,
  ) {
    var fastest = 0.0;
    double? best;
    final ends = <double>[];
    final lengths = <double>[];
    final speeds = <double>[];
    for (final (index, step) in steps.indexed) {
      final speed = step.speed;
      if (speed == null) {
        continue;
      }
      final counted = step.isMoving ? speed : 0.0;
      fastest = math.max(fastest, counted);
      if (step.seconds > pauseSeconds) {
        continue;
      }
      ends.add(samples[index].seconds);
      lengths.add(step.seconds);
      speeds.add(counted);
      final windowStart = ends.last - _maxSpeedWindowSeconds;
      var held = 0.0;
      var area = 0.0;
      for (var i = ends.length - 1; i >= 0 && ends[i] > windowStart; i -= 1) {
        final covered = math.min(lengths[i], ends[i] - windowStart);
        held += covered;
        area += covered * speeds[i];
      }
      if (held >= _maxSpeedWindowSeconds - _maxSpeedWindowTolerance) {
        best = math.max(best ?? 0, area / held);
      }
    }
    final maxSpeed = best ?? fastest;
    return maxSpeed > 0 ? maxSpeed : null;
  }

  /// The ascent of the elevation averaged over a centred window, which grows
  /// with the sampling interval so sparse tracks are smoothed alike. Only
  /// changes of at least [_elevationHysteresisMeters] count.
  static double? _elevationGain(List<TrackSample> samples) {
    final times = <double>[];
    final sums = <double>[0];
    for (final sample in samples) {
      if (sample.elevationMeters case final elevation?) {
        times.add(sample.seconds.floorToDouble());
        sums.add(sums.last + elevation);
      }
    }
    if (times.isEmpty) {
      return null;
    }
    final interval = times.length < 2
        ? 0.0
        : _medianOf([
            for (var i = 1; i < times.length; i += 1) times[i] - times[i - 1],
          ]);
    final half =
        math.max(_elevationWindowSeconds, _elevationWindowSamples * interval) /
        2;
    var gain = 0.0;
    double? reference;
    for (final time in times) {
      final first = _lowerBound(times, time - half);
      final last = _upperBound(times, time + half);
      final smoothed = (sums[last] - sums[first]) / (last - first);
      final change = smoothed - (reference ??= smoothed);
      if (change.abs() >= _elevationHysteresisMeters) {
        gain += math.max(change, 0);
        reference = smoothed;
      }
    }
    return roundHalfToEven(gain).toDouble();
  }

  /// The mean of the [valueOf] each sample, weighted by the time until the next
  /// sample (at most [pauseSeconds]). A sample without a value is left out
  /// together with its time.
  static int? _timeWeightedMean(
    List<TrackSample> samples,
    int? Function(TrackSample sample) valueOf,
    double pauseSeconds,
  ) {
    var weights = 0.0;
    var weighted = 0.0;
    var count = 0;
    var sum = 0;
    for (final (index, sample) in samples.indexed) {
      final value = valueOf(sample);
      if (value == null) {
        continue;
      }
      final held = index == samples.length - 1
          ? 0.0
          : math.min(samples[index + 1].seconds - sample.seconds, pauseSeconds);
      weights += held;
      weighted += held * value;
      count += 1;
      sum += value;
    }
    if (count == 0) {
      return null;
    }
    return roundHalfToEven(weights > 0 ? weighted / weights : sum / count);
  }

  /// The index of the first of the ascending [values] that is at least [value].
  static int _lowerBound(List<double> values, double value) =>
      _firstIndex(values, (candidate) => candidate >= value);

  /// The index of the first of the ascending [values] that is above [value].
  static int _upperBound(List<double> values, double value) =>
      _firstIndex(values, (candidate) => candidate > value);

  static double _medianOf(List<double> values) {
    final sorted = [...values]..sort();
    final middle = sorted.length ~/ 2;
    return sorted.length.isOdd
        ? sorted[middle]
        : (sorted[middle - 1] + sorted[middle]) / 2;
  }

  static int _firstIndex(
    List<double> values,
    bool Function(double candidate) matches,
  ) {
    var low = 0;
    var high = values.length;
    while (low < high) {
      final middle = (low + high) ~/ 2;
      if (matches(values[middle])) {
        high = middle;
      } else {
        low = middle + 1;
      }
    }
    return low;
  }
}

/// The step from the previous positioned sample of a run to a sample.
class _Step {
  const _Step({
    required this.meters,
    required this.seconds,
    required double this.speed,
    required this.isMoving,
  });

  /// A sample without a position, or the first of its run. Nothing says that
  /// it stands still, so its time counts as moving.
  const _Step.unknown()
    : meters = 0,
      seconds = 0,
      speed = null,
      isMoving = true;

  final double meters;
  final double seconds;
  final double? speed;
  final bool isMoving;
}
