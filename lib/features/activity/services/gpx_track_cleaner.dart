import 'package:endurain/features/activity/services/geo_distance.dart';
import 'package:endurain/features/activity/services/gpx_track_samples.dart';
import 'package:latlong2/latlong.dart';

/// Drops what no athlete could have recorded from a track's samples, as the
/// server does before it computes anything from an uploaded file.
///
/// Samples of one time become one, elevations outside the valid range are
/// cleared, and so is every position that implies a speed above the limit:
/// a glitch of a few fixes, or first fixes where the device last saw the sky.
/// A cleared position keeps its sample, so its time and elevation still count.
class GpxTrackCleaner {
  const GpxTrackCleaner();

  static const double _elevationLimitMeters = 9999.99;

  /// Fewest consecutive agreeing fixes that make a stretch of the track
  /// rather than a glitch.
  static const int _minTrackFixes = 3;

  /// Shortest time a step counts for when its speed is judged, so the wander
  /// of a recording with several fixes a second is no speed.
  static const double _minStepSeconds = 1;

  /// The cleaned [samples], which must be in time order.
  List<GpxTrackSample> clean(
    List<GpxTrackSample> samples, {
    required double maxSpeedMetersPerSecond,
  }) {
    final cleaned = _mergeEqualTimes(samples);
    bool tooFast(GpxTrackSample from, GpxTrackSample to) {
      final seconds = to.secondsSince(from);
      return greatCircleMeters(from.position!, to.position!) /
              (seconds < _minStepSeconds ? _minStepSeconds : seconds) >
          maxSpeedMetersPerSecond;
    }

    for (final run in _glitches(_agreeingRuns(cleaned, tooFast), tooFast)) {
      for (final index in run.indexes) {
        final sample = cleaned[index];
        cleaned[index] = GpxTrackSample(
          microseconds: sample.microseconds,
          elevationMeters: sample.elevationMeters,
        );
      }
    }
    return cleaned;
  }

  /// One sample per time, with the first position and the first valid
  /// elevation among those that share it.
  List<GpxTrackSample> _mergeEqualTimes(List<GpxTrackSample> samples) {
    final merged = <GpxTrackSample>[];
    for (final sample in samples) {
      final elevation = _validElevation(sample.elevationMeters);
      if (merged.isEmpty || merged.last.microseconds != sample.microseconds) {
        merged.add(
          GpxTrackSample(
            microseconds: sample.microseconds,
            position: sample.position,
            elevationMeters: elevation,
          ),
        );
      } else if (merged.last.elevationMeters == null && elevation != null) {
        merged.last = GpxTrackSample(
          microseconds: sample.microseconds,
          position: merged.last.position,
          elevationMeters: elevation,
        );
      }
    }
    return [
      for (final sample in merged)
        if (sample.position == const LatLng(0, 0))
          // A GPS without a fix reports exactly (0, 0).
          GpxTrackSample(
            microseconds: sample.microseconds,
            elevationMeters: sample.elevationMeters,
          )
        else
          sample,
    ];
  }

  static double? _validElevation(double? elevation) =>
      elevation != null && elevation.abs() <= _elevationLimitMeters
      ? elevation
      : null;

  /// The positioned samples split wherever a step is too fast.
  static List<_Run> _agreeingRuns(
    List<GpxTrackSample> samples,
    bool Function(GpxTrackSample from, GpxTrackSample to) tooFast,
  ) {
    final runs = <_Run>[];
    for (final (index, sample) in samples.indexed) {
      if (sample.position == null) {
        continue;
      }
      if (runs.isEmpty || tooFast(runs.last.last, sample)) {
        runs.add(_Run(first: sample));
      }
      runs.last
        ..last = sample
        ..indexes.add(index);
    }
    return runs;
  }

  /// The runs that do not belong to the track.
  static Iterable<_Run> _glitches(
    List<_Run> runs,
    bool Function(GpxTrackSample from, GpxTrackSample to) tooFast,
  ) sync* {
    // The last sample of the latest run known to belong to the track.
    GpxTrackSample? anchor;
    for (final (index, run) in runs.indexed) {
      final isLong = run.indexes.length >= _minTrackFixes;
      final bool keep;
      if (anchor == null) {
        // The first fixes can be where the device last saw the sky. A short
        // first run is the track's start when the track is reachable from it,
        // past the glitches between them.
        final track = isLong
            ? null
            : runs
                  .skip(index + 1)
                  .where((later) => later.indexes.length >= _minTrackFixes)
                  .firstOrNull;
        keep = isLong || track == null || !tooFast(run.last, track.first);
      } else if (!tooFast(anchor, run.first)) {
        keep = true;
      } else {
        keep =
            isLong &&
            !_returnsToTrack(
              anchor,
              run,
              runs.elementAtOrNull(index + 1),
              tooFast,
            );
      }
      if (keep) {
        anchor = run.last;
      } else {
        yield run;
      }
    }
  }

  /// Whether the track is back by [anchor] after [run] instead of going on
  /// from it. Being reachable from [anchor] alone does not say so, as after a
  /// few minutes nearly any fix is.
  static bool _returnsToTrack(
    GpxTrackSample anchor,
    _Run run,
    _Run? following,
    bool Function(GpxTrackSample from, GpxTrackSample to) tooFast,
  ) {
    if (following == null || tooFast(anchor, following.first)) {
      return false;
    }
    final next = following.first.position!;
    return greatCircleMeters(anchor.position!, next) <
        greatCircleMeters(run.last.position!, next);
  }
}

/// Consecutive positioned samples with no step that is too fast.
class _Run {
  _Run({required this.first}) : last = first;

  final GpxTrackSample first;
  GpxTrackSample last;
  final List<int> indexes = [];
}
