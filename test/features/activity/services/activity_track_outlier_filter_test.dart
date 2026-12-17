import 'dart:convert';
import 'dart:io';

import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/services/activity_track_outlier_filter.dart';
import 'package:endurain/features/activity/services/geo_distance.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('shared vectors', _sharedVectors);

  group('ActivityTrackOutlierFilter', () {
    const filter = ActivityTrackOutlierFilter();

    // ~1.11 m per 0.00001 degrees of longitude at the equator.
    ActivityTrackPoint point(double metersEast, double seconds) {
      return ActivityTrackPoint(
        latitude: 0,
        longitude: metersEast / 111195,
        timestamp: DateTime.utc(2026)
            .add(Duration(microseconds: (seconds * 1e6).round())),
      );
    }

    List<ActivityTrackPoint> run(
      List<ActivityTrackPoint> points, [
      ActivityType? type = ActivityType.run,
    ]) {
      return filterSegments(filter, [points], type).expand((s) => s).toList();
    }

    test('keeps a steady run untouched', () {
      final points = [for (var i = 0; i < 8; i++) point(i * 3.0, i.toDouble())];
      expect(run(points), hasLength(8));
    });

    test('drops a fix that jumps ahead and comes back', () {
      final points = [
        point(0, 0),
        point(3, 1),
        point(40, 2), // 37 m/s for a runner
        point(9, 3),
        point(12, 4),
      ];
      final kept = run(points);
      expect(kept, hasLength(4));
      expect(kept.map((p) => p.timestamp.second), [0, 1, 3, 4]);
    });

    test('drops two fixes less than a second apart that jump', () {
      final points = [
        point(0, 0),
        point(3, 1),
        point(18, 1.3), // 15 m in 0.3s, treated as 1s -> 15 m/s
        point(6, 2),
      ];
      expect(run(points), hasLength(3));
    });

    test('drops a bad first fix of a segment', () {
      final points = [point(60, 0), point(0, 1), point(3, 2), point(6, 3)];
      final kept = run(points);
      expect(kept, hasLength(3));
      expect(kept.first.timestamp.second, 1);
    });

    test('splits the track where a persistent relocation is accepted', () {
      final points = [
        for (var i = 0; i < 3; i++) point(i * 3.0, i.toDouble()),
        for (var i = 3; i <= 8; i++) point(500 + i * 3.0, i.toDouble()),
      ];
      final segments = filterSegments(filter, [points], ActivityType.run);

      expect(segments, hasLength(2));
      expect(segments[0], hasLength(3));
      // Three fixes are dropped, the fourth starts the new segment.
      expect(segments[1].first.timestamp.second, 6);
      expect(segments[1].last.timestamp.second, 8);
    });

    test('allows cycling speeds that would be impossible for a run', () {
      final points = [
        for (var i = 0; i < 5; i++) point(i * 15.0, i.toDouble()),
      ];
      expect(run(points, ActivityType.run).length, lessThan(5));
      expect(run(points, ActivityType.ride), hasLength(5));
    });

    test('keeps every speed the server accepts', () {
      List<ActivityTrackPoint> at(double speed) => [
        for (var i = 0; i < 5; i++) point(i * speed, i.toDouble()),
      ];
      expect(run(at(34), ActivityType.ride), hasLength(5));
      expect(run(at(11.5), ActivityType.walk), hasLength(5));
      expect(run(at(11.5), ActivityType.hike), hasLength(5));
      expect(run(at(49), ActivityType.other), hasLength(5));
      expect(run(at(55), ActivityType.other).length, lessThan(5));
    });

    test('keeps empty and single-point segments', () {
      final result = filterSegments(filter, [
        [],
        [point(0, 0)],
      ], ActivityType.run);
      expect(result, hasLength(2));
      expect(result[1], hasLength(1));
    });

    test('holds back a segment head until the fixes after it settle it', () {
      final stream = filter.start(ActivityType.run);
      final sink = _CollectingSink();
      stream
        ..startSegment(sink)
        ..addPoint(point(60, 0), sink)
        ..addPoint(point(0, 1), sink);
      // 60 m in one second breaks a runner's limit, but the first fix may
      // still be the bad one, so nothing is passed on yet.
      expect(sink.segments.single, isEmpty);

      // A copy settles its head for a provisional result; the original keeps
      // waiting for more fixes.
      final provisional = _CollectingSink()..startSegment();
      stream.copy().finish(provisional);
      expect(provisional.segments.single.map((p) => p.timestamp.second), [0]);
      expect(sink.segments.single, isEmpty);

      stream.finish(sink);
      // Ended here, the head is kept and the jump after it dropped.
      expect(sink.segments.single.map((p) => p.timestamp.second), [0]);
    });

    test('drops a bad first fix once the next fixes arrive', () {
      final stream = filter.start(ActivityType.run);
      final sink = _CollectingSink();
      stream.startSegment(sink);
      for (final p in [point(60, 0), point(0, 1), point(3, 2)]) {
        stream.addPoint(p, sink);
      }

      expect(sink.segments.single.map((p) => p.timestamp.second), [1, 2]);
    });
  });
}

/// [segments] filtered by [filter] as one track, collected per output
/// segment.
List<List<ActivityTrackPoint>> filterSegments(
  ActivityTrackOutlierFilter filter,
  List<List<ActivityTrackPoint>> segments,
  ActivityType? type,
) {
  final stream = filter.start(type);
  final sink = _CollectingSink();
  for (final segment in segments) {
    stream.startSegment(sink);
    for (final point in segment) {
      stream.addPoint(point, sink);
    }
  }
  stream.finish(sink);
  return sink.segments;
}

class _CollectingSink implements TrackPointSink {
  final segments = <List<ActivityTrackPoint>>[];

  @override
  void startSegment() => segments.add([]);

  @override
  void addPoint(ActivityTrackPoint point) => segments.last.add(point);
}

/// Runs test/fixtures/track_outlier_filter_vectors.json, which the Kotlin and
/// Swift announcers' filters also run.
void _sharedVectors() {
  final fixture = jsonDecode(
    File('test/fixtures/track_outlier_filter_vectors.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final tolerance = (fixture['toleranceMeters']! as num).toDouble();

  for (final raw in fixture['cases']! as List<Object?>) {
    final vector = raw! as Map<String, Object?>;
    test(vector['name']! as String, () {
      final type = ActivityType.values.firstWhere(
        (candidate) => candidate.apiValue == vector['activityType'],
      );
      expect(
        ActivityTrackOutlierFilter.maxSpeedMetersPerSecond(type),
        (vector['maxSpeedMetersPerSecond']! as num).toDouble(),
      );
      final input = [
        for (final segment in vector['segments']! as List<Object?>)
          [
            for (final fix in segment! as List<Object?>)
              _vectorPoint(fix! as Map<String, Object?>),
          ],
      ];
      final stream = const ActivityTrackOutlierFilter().start(type);
      final sink = _CollectingSink();
      for (final segment in input) {
        stream.startSegment(sink);
        for (final point in segment) {
          stream.addPoint(point, sink);
        }
      }
      List<List<List<int>>> refs() => [
        for (final segment in sink.segments)
          [for (final point in segment) _refOf(input, point)],
      ];

      final kept = refs();
      expect(kept, _expectedRefs(vector['kept']));
      var distance = 0.0;
      for (final segment in sink.segments) {
        for (var i = 1; i < segment.length; i++) {
          distance += geoDistanceMeters(
            segment[i - 1].latitude,
            segment[i - 1].longitude,
            segment[i].latitude,
            segment[i].longitude,
          );
        }
      }
      expect(
        distance,
        closeTo((vector['keptDistanceMeters']! as num).toDouble(), tolerance),
      );

      stream.finish(sink);
      expect(refs(), _expectedRefs(vector['keptAfterFinish']));
    });
  }
}

ActivityTrackPoint _vectorPoint(Map<String, Object?> fix) => ActivityTrackPoint(
  latitude: (fix['latitude']! as num).toDouble(),
  longitude: (fix['longitude']! as num).toDouble(),
  timestamp: DateTime.fromMillisecondsSinceEpoch(
    fix['timeMillis']! as int,
    isUtc: true,
  ),
);

List<int> _refOf(
  List<List<ActivityTrackPoint>> input,
  ActivityTrackPoint point,
) {
  for (var s = 0; s < input.length; s++) {
    final i = input[s].indexWhere((candidate) => identical(candidate, point));
    if (i >= 0) {
      return [s, i];
    }
  }
  throw StateError('kept a fix that was never added');
}

List<List<List<int>>> _expectedRefs(Object? raw) => [
  for (final segment in raw! as List<Object?>)
    [
      for (final ref in segment! as List<Object?>)
        [for (final value in ref! as List<Object?>) value! as int],
    ],
];
