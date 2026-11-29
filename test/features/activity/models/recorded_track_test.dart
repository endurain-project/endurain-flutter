import 'dart:math' as math;

import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/features/activity/models/activity_recording_stats.dart';
import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/recorded_track.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/recorded_track_builders.dart';
import '../../../helpers/reference_track_stats.dart';

void main() {
  group('RecordedTrack', () {
    test('an empty track has no points, segments or route', () {
      final track = RecordedTrack(activityType: ActivityType.run);

      expect(track.pointCount, 0);
      expect(track.segmentCount, 0);
      expect(track.firstPoint, isNull);
      expect(track.lastPoint, isNull);
      expect(track.route, isEmpty);
      expect(track.bounds, isNull);
      expect(track.stats.distanceMeters, 0);
      expect(track.stats.averageSpeedMetersPerSecond, isNull);
    });

    test('append returns a new track and leaves this one unchanged', () {
      final first = _point(0, 0);
      final track = trackOfPoints([first]);

      final grown = track.append([
        TrackRun([_point(3, 1)]),
      ]);

      expect(track.pointCount, 1);
      expect(grown.pointCount, 2);
      expect(grown.segmentCount, 1);
      expect(grown.firstPoint, same(first));
      expect(identical(track.append(const []), track), isTrue);
    });

    test('computes its stats once, however often they are read', () {
      final track = trackOfPoints([_point(0, 0), _point(3, 1)]);

      expect(identical(track.stats, track.stats), isTrue);
      expect(track.stats.distanceMeters, closeTo(3, 0.01));
    });

    test('startSegment opens an empty segment', () {
      final track = trackOfPoints([_point(0, 0), _point(3, 1)]);

      final resumed = track.startSegment();

      expect(resumed.segmentCount, 2);
      expect(resumed.lastSegmentHasPoints, isFalse);
      expect(track.lastSegmentHasPoints, isTrue);
    });

    test('splits a long segment into joined route chunks that keep their '
        'identity', () {
      const length = RecordedTrack.routeChunkLength;
      final points = [for (var i = 0; i < length + 10; i++) _point(i * 3, i)];
      final track = trackOfPoints(points);

      expect(track.route, hasLength(2));
      expect(track.route.first, hasLength(length));
      // The second chunk starts at the first one's last point.
      expect(track.route[1].first, track.route.first.last);
      expect(track.route[1], hasLength(11));

      final grown = track.append([
        TrackRun([_point((length + 10) * 3, length + 10)]),
      ]);
      expect(identical(grown.route.first, track.route.first), isTrue);
      expect(identical(grown.route.last, track.route.last), isFalse);
    });

    test('starts an unjoined route chunk for every segment', () {
      final track = trackOf([
        [_point(0, 0), _point(3, 1)],
        [_point(30, 60), _point(33, 61)],
      ]);

      expect(track.route, hasLength(2));
      expect(track.route[1].first.longitude, closeTo(30 / 111195, 1e-12));
    });

    test('matches the batch stats exactly after every batch of random '
        'tracks', () {
      for (var seed = 0; seed < 300; seed++) {
        _checkAgainstReference(math.Random(seed));
      }
    });
  });
}

/// Builds a random track batch by batch and compares the incremental track
/// with the batch reference after each one.
void _checkAgainstReference(math.Random random) {
  final type = ActivityType.values[random.nextInt(ActivityType.values.length)];
  const referenceFilter = ReferenceOutlierFilter();
  final referenceCalculator = ReferenceStatsCalculator();
  final segments = <List<ActivityTrackPoint>>[];
  var track = RecordedTrack(activityType: type);
  final generator = _TrackGenerator(random);

  final batches = 1 + random.nextInt(30);
  for (var batch = 0; batch < batches; batch++) {
    if (segments.isEmpty || random.nextDouble() < 0.15) {
      segments.add([]);
      track = track.startSegment();
      generator.pause();
    }
    final points = [
      for (var i = random.nextInt(25); i > 0; i--) generator.next(),
    ];
    segments.last.addAll(points);
    track = track.append([TrackRun(points)]);

    final reason = 'seed batch $batch of $batches, type $type';
    expect(
      _fields(track.stats),
      _fields(referenceCalculator.calculate(segments, activityType: type)),
      reason: reason,
    );
    final filtered = referenceFilter
        .filter(segments, type)
        .expand((segment) => segment)
        .toList();
    expect(
      _boundsFields(track.bounds),
      _boundsFields(
        GpxBounds.fromPoints(
          filtered.map(
            (p) => GpxTrackPoint(
              latitude: p.latitude,
              longitude: p.longitude,
              time: p.timestamp,
            ),
          ),
        ),
      ),
      reason: reason,
    );
    expect(
      track.hasHeartRate,
      filtered.any((p) => p.heartRateBpm != null),
      reason: reason,
    );
    expect(
      track.hasCadence,
      filtered.any((p) => p.cadenceRpm != null),
      reason: reason,
    );
    expect(
      track.hasPower,
      filtered.any((p) => p.powerWatts != null),
      reason: reason,
    );
    expect(track.pointCount, segments.expand((s) => s).length, reason: reason);
    expect(track.segmentCount, segments.length, reason: reason);
  }
}

List<Object?> _fields(ActivityRecordingStats stats) => [
  stats.distanceMeters,
  stats.durationSeconds,
  stats.averageSpeedMetersPerSecond,
  stats.currentSpeedMetersPerSecond,
  stats.maxSpeedMetersPerSecond,
  stats.elevationGainMeters,
  stats.currentHeartRateBpm,
  stats.averageHeartRateBpm,
  stats.currentPowerWatts,
  stats.averagePowerWatts,
  stats.currentCadenceRpm,
  stats.averageCadenceRpm,
];

List<double>? _boundsFields(GpxBounds? bounds) => bounds == null
    ? null
    : [
        bounds.minLatitude,
        bounds.minLongitude,
        bounds.maxLatitude,
        bounds.maxLongitude,
      ];

/// Fixes along a wandering line with the noise real recordings have: GPS
/// jumps, repeated and sub-second timestamps, noisy or missing elevation and
/// sensor dropouts.
class _TrackGenerator {
  _TrackGenerator(this._random);

  final math.Random _random;
  double _meters = 0;
  double _north = 0;
  int _micros = 0;
  double _elevation = 100;

  void pause() => _micros += 30 * Duration.microsecondsPerSecond;

  ActivityTrackPoint next() {
    final roll = _random.nextDouble();
    final step = roll < 0.08
        ? 40 + _random.nextDouble() * 400
        : _random.nextDouble() * 6;
    _meters += step;
    _north += (_random.nextDouble() - 0.5) * 4;
    final interval = switch (_random.nextDouble()) {
      < 0.05 => 0,
      < 0.12 => _random.nextInt(900000),
      _ => Duration.microsecondsPerSecond * (1 + _random.nextInt(3)),
    };
    _micros += interval;
    _elevation += (_random.nextDouble() - 0.45) * 3;
    return ActivityTrackPoint(
      latitude: 41 + _north / 111195,
      longitude: -8 + _meters / 83900,
      timestamp: DateTime.utc(2026).add(Duration(microseconds: _micros)),
      elevationMeters: switch (_random.nextDouble()) {
        < 0.1 => null,
        < 0.12 => double.nan,
        < 0.13 => 20000,
        _ => _elevation,
      },
      speedMetersPerSecond: _random.nextBool()
          ? _random.nextDouble() * 5
          : null,
      heartRateBpm: _maybe(
        () => _random.nextBool() ? 0 : 120 + _random.nextInt(60),
      ),
      powerWatts: _maybe(
        () => _random.nextInt(4) == 0 ? 0 : 150 + _random.nextInt(150),
      ),
      cadenceRpm: _maybe(
        () => _random.nextInt(5) == 0 ? 0 : 80 + _random.nextInt(20),
      ),
    );
  }

  int? _maybe(int Function() value) =>
      _random.nextDouble() < 0.6 ? value() : null;
}

ActivityTrackPoint _point(double metersEast, int seconds) => ActivityTrackPoint(
  latitude: 0,
  longitude: metersEast / 111195,
  timestamp: DateTime.utc(2026).add(Duration(seconds: seconds)),
);
