import 'dart:math' as math;

import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/recorded_track.dart';
import 'package:endurain/features/activity/services/activity_gpx_builder.dart';
import 'package:endurain/features/activity/services/track_samples.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/recorded_track_builders.dart';
import '../../../helpers/reference_track_stats.dart';

void main() {
  group('ActivityGpxBuilder', () {
    const builder = ActivityGpxBuilder();

    /// The document [builder] streams for [state] holding [segments], read
    /// one point per page so every chunk boundary is exercised.
    Future<String> buildGpx(
      ActivityRecordingState state,
      List<List<ActivityTrackPoint>> segments, {
      TrackSamples? samples,
    }) async {
      final chunks = await builder
          .chunks(
            state: state.copyWith(
              track: trackOf(segments, activityType: state.activityType),
            ),
            pages: Stream.fromIterable([
              for (final segment in segments)
                for (final (index, point) in segment.indexed)
                  [
                    TrackRun([point], startsNewSegment: index == 0),
                  ],
            ]),
            samples: samples ?? TrackSamples(),
          )
          .toList();
      return chunks.join();
    }

    test('builds GPX for valid points', () async {
      final gpx = await buildGpx(
        ActivityRecordingState(
          status: ActivityRecordingStatus.completed,
          activityType: ActivityType.run,
        ),
        [
          [
            _point(latitude: 41.1, longitude: -8.6, elevationMeters: 20),
            _point(latitude: 41.2, longitude: -8.7, elevationMeters: 25),
          ],
        ],
      );

      expect(gpx, startsWith('<?xml version="1.0" encoding="UTF-8"?>'));
      expect(gpx, contains('<gpx version="1.1" creator="Endurain mobile app"'));
      expect(gpx, contains('  <metadata>'));
      expect(gpx, contains('    <name>run</name>'));
      expect(
        gpx,
        contains(
          '    <link href="https://github.com/endurain-project">\n'
          '      <text>Endurain Project</text>\n'
          '    </link>',
        ),
      );
      expect(gpx, contains('    <time>2026-05-30T10:00:00.000Z</time>'));
      expect(
        gpx,
        contains(
          '    <bounds minlat="41.1" minlon="-8.7" '
          'maxlat="41.2" maxlon="-8.6" />',
        ),
      );
      expect(gpx, contains('<name>run</name>'));
      expect(gpx, contains('<type>run</type>'));
      expect(gpx, contains('<trkpt lat="41.1" lon="-8.6">'));
      expect(gpx, contains('<ele>20.0</ele>'));
      expect(gpx, contains('<time>2026-05-30T10:00:00.000Z</time>'));
      expect(gpx, contains('</gpx>'));
    });

    test('formats decimal values for GPX output', () async {
      final gpx = await buildGpx(
        ActivityRecordingState(
          status: ActivityRecordingStatus.completed,
          activityType: ActivityType.ride,
        ),
        [
          [
            _point(
              latitude: 38.938779999999994,
              longitude: -8.8569227,
              elevationMeters: 66,
            ),
          ],
        ],
      );

      expect(gpx, contains('<type>ride</type>'));
      expect(gpx, contains('<trkpt lat="38.93878" lon="-8.8569227">'));
      expect(gpx, contains('<ele>66.0</ele>'));
    });

    test('omits elevation when missing', () async {
      final gpx = await buildGpx(
        ActivityRecordingState(status: ActivityRecordingStatus.completed),
        [
          [_point(elevationMeters: null)],
        ],
      );

      expect(gpx, isNot(contains('<ele>')));
      expect(gpx, contains('<time>2026-05-30T10:00:00.000Z</time>'));
    });

    test('builds well-formed empty track segments', () async {
      final gpx = await buildGpx(
        ActivityRecordingState(status: ActivityRecordingStatus.completed),
        [],
      );

      expect(gpx, contains('<trkseg>'));
      expect(gpx, contains('</trkseg>'));
      expect(gpx, isNot(contains('<trkpt')));
      expect(gpx, isNot(contains('<bounds')));
    });

    test(
      'preserves pause and resume boundaries as separate GPX segments',
      () async {
        final gpx = await buildGpx(
          ActivityRecordingState(status: ActivityRecordingStatus.completed),
          [
            [_point(latitude: 41.1, longitude: -8.6)],
            [_point(latitude: 41.2, longitude: -8.7)],
          ],
        );

        expect(RegExp('<trkseg>').allMatches(gpx), hasLength(2));
        expect(gpx, contains('<trkpt lat="41.1" lon="-8.6">'));
        expect(gpx, contains('<trkpt lat="41.2" lon="-8.7">'));
      },
    );

    test('emits heart rate as a Garmin TrackPointExtension', () async {
      final gpx = await buildGpx(
        ActivityRecordingState(
          status: ActivityRecordingStatus.completed,
          activityType: ActivityType.run,
        ),
        [
          [_point(latitude: 41.1, longitude: -8.6, heartRateBpm: 142)],
        ],
      );

      expect(
        gpx,
        contains(
          'xmlns:gpxtpx="http://www.garmin.com/xmlschemas/'
          'TrackPointExtension/v1"',
        ),
      );
      expect(gpx, contains('<gpxtpx:hr>142</gpxtpx:hr>'));
    });

    test('emits cadence and power extensions from track points', () async {
      final gpx = await buildGpx(
        ActivityRecordingState(
          status: ActivityRecordingStatus.completed,
          activityType: ActivityType.ride,
        ),
        [
          [
            _point(
              latitude: 41.1,
              longitude: -8.6,
              heartRateBpm: 142,
              powerWatts: 250,
              cadenceRpm: 82,
            ),
          ],
        ],
      );

      expect(gpx, contains('<gpxtpx:cad>82</gpxtpx:cad>'));
      expect(gpx, contains('<ns3:power>250</ns3:power>'));
    });

    test('writes the cadence of a run as the rate of one leg', () async {
      final samples = TrackSamples();
      final gpx = await buildGpx(
        ActivityRecordingState(
          status: ActivityRecordingStatus.completed,
          activityType: ActivityType.run,
        ),
        [
          [_point(cadenceRpm: 172)],
        ],
        samples: samples,
      );

      expect(gpx, contains('<gpxtpx:cad>86</gpxtpx:cad>'));
      expect(samples.inTimeOrder.single.cadence, 86);
    });

    for (final type in [
      ActivityType.trailRun,
      ActivityType.walk,
      ActivityType.hike,
      ActivityType.snowShoeing,
    ]) {
      test('writes the cadence of a ${type.name} as one leg', () async {
        final gpx = await buildGpx(
          ActivityRecordingState(
            status: ActivityRecordingStatus.completed,
            activityType: type,
          ),
          [
            [_point(cadenceRpm: 110)],
          ],
        );

        expect(gpx, contains('<gpxtpx:cad>55</gpxtpx:cad>'));
      });
    }

    for (final type in [
      ActivityType.ride,
      ActivityType.gravelRide,
      ActivityType.sailing,
      ActivityType.other,
    ]) {
      test('writes the cadence of a ${type.name} as recorded', () async {
        final gpx = await buildGpx(
          ActivityRecordingState(
            status: ActivityRecordingStatus.completed,
            activityType: type,
          ),
          [
            [_point(cadenceRpm: 110)],
          ],
        );

        expect(gpx, contains('<gpxtpx:cad>110</gpxtpx:cad>'));
      });
    }

    test('streams the document the batch builder built, for random '
        'tracks', () async {
      for (var seed = 0; seed < 40; seed++) {
        final random = math.Random(seed);
        final type =
            ActivityType.values[random.nextInt(ActivityType.values.length)];
        var seconds = 0;
        final segments = [
          for (var s = 1 + random.nextInt(3); s > 0; s--)
            [
              for (var p = random.nextInt(60); p > 0; p--)
                ActivityTrackPoint(
                  latitude: 41 + random.nextDouble() * 0.001,
                  longitude: -8 + (seconds += 1 + random.nextInt(2)) * 3e-5,
                  timestamp: DateTime.utc(2026).add(Duration(seconds: seconds)),
                  elevationMeters: random.nextBool() ? 100.0 + p : null,
                  heartRateBpm: random.nextInt(4) == 0 ? 140 : null,
                ),
            ],
        ];
        final state = ActivityRecordingState(
          status: ActivityRecordingStatus.completed,
          activityType: type,
          startedAt: DateTime.utc(2026),
        );

        final expected = _batchDocument(state, segments);

        expect(await buildGpx(state, segments), expected, reason: 'seed $seed');
      }
    });
  });
}

/// The document the builder produced before it streamed: the whole track
/// filtered at once and passed to [buildGpxDocument].
String _batchDocument(
  ActivityRecordingState state,
  List<List<ActivityTrackPoint>> segments,
) {
  final kept = const ReferenceOutlierFilter()
      .filter(segments, state.activityType)
      .where((segment) => segment.isNotEmpty)
      .toList();
  GpxTrackPoint gpxPoint(ActivityTrackPoint p) => GpxTrackPoint(
    latitude: p.latitude,
    longitude: p.longitude,
    elevationMeters: p.elevationMeters,
    time: p.timestamp,
    heartRate: p.heartRateBpm,
    cadence: p.cadenceRpm,
    powerWatts: p.powerWatts,
  );
  final type = (state.activityType ?? ActivityType.other).apiValue;
  return buildGpxDocument(
    name: type,
    type: type,
    metadataTime: state.startedAt,
    bounds: GpxBounds.fromPoints(kept.expand((s) => s).map(gpxPoint)),
    segments: kept.isEmpty
        ? [<GpxTrackPoint>[]]
        : [for (final segment in kept) segment.map(gpxPoint).toList()],
  );
}

ActivityTrackPoint _point({
  double latitude = 41,
  double longitude = -8,
  double? elevationMeters = 20,
  int? heartRateBpm,
  int? powerWatts,
  int? cadenceRpm,
}) {
  return ActivityTrackPoint(
    latitude: latitude,
    longitude: longitude,
    elevationMeters: elevationMeters,
    timestamp: DateTime.utc(2026, 5, 30, 10),
    heartRateBpm: heartRateBpm,
    powerWatts: powerWatts,
    cadenceRpm: cadenceRpm,
  );
}
