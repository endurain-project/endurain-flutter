import 'package:endurain/core/models/activity_file_format.dart';
import 'package:endurain/core/utils/tcx_document_builder.dart';
import 'package:endurain/features/activity/services/track_samples.dart';
import 'package:endurain/features/health/models/health_route_point.dart';
import 'package:endurain/features/health/models/health_workout.dart';
import 'package:endurain/features/health/models/health_workout_type.dart';
import 'package:endurain/features/health/services/health_workout_file_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const builder = HealthWorkoutFileBuilder();

  final start = DateTime.utc(2025, 6, 1, 9, 0, 0);
  final end = DateTime.utc(2025, 6, 1, 10, 0, 0);

  HealthWorkout makeWorkout({
    List<HealthRoutePoint> route = const [],
    HealthWorkoutType type = HealthWorkoutType.run,
  }) => HealthWorkout(
    sourceId: 'test-uuid',
    type: type,
    startedAt: start,
    endedAt: end,
    route: route,
  );

  HealthRoutePoint makePoint({
    double lat = 38.71,
    double lon = -9.13,
    double? ele,
    int? hr,
    int offsetSeconds = 0,
  }) => HealthRoutePoint(
    latitude: lat,
    longitude: lon,
    time: start.add(Duration(seconds: offsetSeconds)),
    elevation: ele,
    heartRate: hr,
  );

  group('HealthWorkoutFileBuilder', () {
    test('writes a workout with a route as GPX', () {
      final file = builder.build(
        makeWorkout(route: [makePoint()]),
        samples: TrackSamples(),
      );

      expect(file.format, ActivityFileFormat.gpx);
    });

    test('feeds the route points to the samples', () {
      final samples = TrackSamples();
      builder.build(
        makeWorkout(
          route: [makePoint(), makePoint(lat: 38.72, offsetSeconds: 60)],
        ),
        samples: samples,
      );

      expect(samples.inTimeOrder.map((s) => s.position?.latitude), [
        38.71,
        38.72,
      ]);
    });

    test('produces valid GPX XML for a workout with route', () {
      final workout = makeWorkout(
        route: [
          makePoint(lat: 38.71, lon: -9.13, ele: 42.0, offsetSeconds: 0),
          makePoint(lat: 38.72, lon: -9.14, ele: 43.5, offsetSeconds: 60),
        ],
      );
      final gpx = builder.build(workout, samples: TrackSamples()).contents;

      expect(gpx, contains('<?xml version="1.0" encoding="UTF-8"?>'));
      expect(gpx, contains('<gpx'));
      expect(gpx, contains('<trk>'));
      expect(gpx, contains('<trkseg>'));
      expect(gpx, contains('<trkpt lat="38.71" lon="-9.13">'));
      expect(gpx, contains('<trkpt lat="38.72" lon="-9.14">'));
      expect(gpx, contains('<ele>42.0</ele>'));
      expect(gpx, contains('<ele>43.5</ele>'));
      expect(gpx, contains('<time>2025-06-01T09:00:00.000Z</time>'));
      expect(gpx, contains('<type>run</type>'));
    });

    test('includes a <bounds> element enclosing the route', () {
      final workout = makeWorkout(
        route: [
          makePoint(lat: 38.71, lon: -9.13, offsetSeconds: 0),
          makePoint(lat: 38.72, lon: -9.14, offsetSeconds: 60),
        ],
      );
      final gpx = builder.build(workout, samples: TrackSamples()).contents;

      // min/max derived from the two route points. Keeps the health GPX shape
      // consistent with the GPS-recording builder, which also emits <bounds>.
      expect(
        gpx,
        contains(
          '<bounds minlat="38.71" minlon="-9.14" '
          'maxlat="38.72" maxlon="-9.13" />',
        ),
      );
    });

    test('includes gpxtpx:hr extension when heart rate is present', () {
      final workout = makeWorkout(
        route: [
          makePoint(hr: 155, offsetSeconds: 0),
          makePoint(lat: 38.72, lon: -9.14, hr: 160, offsetSeconds: 30),
        ],
      );
      final gpx = builder.build(workout, samples: TrackSamples()).contents;

      expect(gpx, contains('xmlns:gpxtpx='));
      expect(gpx, contains('<gpxtpx:hr>155</gpxtpx:hr>'));
      expect(gpx, contains('<gpxtpx:hr>160</gpxtpx:hr>'));
      expect(gpx, contains('<gpxtpx:TrackPointExtension>'));
    });

    test('omits gpxtpx namespace when no heart rate data', () {
      final workout = makeWorkout(route: [makePoint(offsetSeconds: 0)]);
      final gpx = builder.build(workout, samples: TrackSamples()).contents;

      expect(gpx, isNot(contains('gpxtpx')));
    });

    test('uses activityType apiValue as track type', () {
      final workout = makeWorkout(
        type: HealthWorkoutType.ride,
        route: [makePoint()],
      );
      final gpx = builder.build(workout, samples: TrackSamples()).contents;

      expect(gpx, contains('<type>ride</type>'));
      expect(gpx, contains('<name>ride</name>'));
    });

    test('omits ele element when elevation is null', () {
      final workout = makeWorkout(route: [makePoint(ele: null)]);
      final gpx = builder.build(workout, samples: TrackSamples()).contents;

      expect(gpx, isNot(contains('<ele>')));
    });

    test('output is valid XML (no unescaped characters)', () {
      final workout = makeWorkout(route: [makePoint()]);
      final gpx = builder.build(workout, samples: TrackSamples()).contents;

      // Spot-check no bare & or < in content (outside tags)
      expect(gpx, isNot(matches(r'>[^<]*&[^;a-zA-Z#][^<]*<')));
    });
  });

  group('HealthWorkoutFileBuilder without a route', () {
    HealthWorkout routeless({
      List<TcxTrackPoint> heartRate = const [],
      double? distanceMeters,
      double? activeDurationSeconds,
      HealthWorkoutType type = HealthWorkoutType.run,
    }) => HealthWorkout(
      sourceId: 'test-uuid',
      type: type,
      startedAt: start,
      endedAt: end,
      route: const [],
      heartRate: heartRate,
      distanceMeters: distanceMeters,
      activeDurationSeconds: activeDurationSeconds,
    );

    test('writes TCX with the sport, moving time and distance', () {
      final file = builder.build(
        routeless(
          type: HealthWorkoutType.ride,
          distanceMeters: 12345.67,
          activeDurationSeconds: 3000,
        ),
        samples: TrackSamples(),
      );

      expect(file.format, ActivityFileFormat.tcx);
      expect(file.contents, contains('<Activity Sport="Biking">'));
      expect(file.contents, contains('<Id>2025-06-01T09:00:00.000Z</Id>'));
      expect(file.contents, contains('<TotalTimeSeconds>3000<'));
      expect(file.contents, contains('<DistanceMeters>12345.7<'));
    });

    test('takes the elapsed time as moving time without an active one', () {
      final file = builder.build(routeless(), samples: TrackSamples());

      expect(file.contents, contains('<TotalTimeSeconds>3600<'));
      expect(file.contents, contains('<DistanceMeters>0<'));
    });

    test('writes the heart rate readings as trackpoints', () {
      final file = builder.build(
        routeless(
          heartRate: [
            TcxTrackPoint(
              time: start.add(const Duration(minutes: 1)),
              heartRate: 120,
            ),
            TcxTrackPoint(
              time: start.add(const Duration(minutes: 2)),
              heartRate: 130,
            ),
          ],
        ),
        samples: TrackSamples(),
      );

      expect(file.contents, contains('<Value>120</Value>'));
      expect(file.contents, contains('<Value>130</Value>'));
      expect(file.contents, contains('<Time>2025-06-01T09:01:00.000Z</Time>'));
      expect(file.contents, isNot(contains('<LatitudeDegrees>')));
    });

    test('spans the whole workout when the readings stop short of it', () {
      final file = builder.build(
        routeless(
          heartRate: [
            TcxTrackPoint(
              time: start.add(const Duration(minutes: 1)),
              heartRate: 120,
            ),
          ],
        ),
        samples: TrackSamples(),
      );

      expect(file.contents, contains('<Time>2025-06-01T09:00:00.000Z</Time>'));
      expect(file.contents, contains('<Time>2025-06-01T10:00:00.000Z</Time>'));
    });

    test('feeds the trackpoints to the samples without positions', () {
      final samples = TrackSamples();
      builder.build(
        routeless(
          heartRate: [
            TcxTrackPoint(
              time: start.add(const Duration(minutes: 1)),
              heartRate: 120,
            ),
          ],
        ),
        samples: samples,
      );

      final fed = samples.inTimeOrder;
      expect(fed.map((s) => s.heartRate), [null, 120, null]);
      expect(fed.every((s) => s.position == null), isTrue);
      expect(fed.first.microseconds, start.microsecondsSinceEpoch);
      expect(fed.last.microseconds, end.microsecondsSinceEpoch);
    });
  });
}
