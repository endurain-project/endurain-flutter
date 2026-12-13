import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/features/activity/services/gpx_route_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GpxRouteParser', () {
    const parser = GpxRouteParser();

    String buildGpx(List<List<GpxTrackPoint>> segments) {
      return buildGpxDocument(name: 'run', type: 'run', segments: segments);
    }

    GpxTrackPoint point(double lat, double lon) =>
        GpxTrackPoint(latitude: lat, longitude: lon, time: DateTime.utc(2026));

    test('parses track points grouped by segment', () {
      final gpx = buildGpx([
        [point(41.1, -8.6), point(41.2, -8.5)],
        [point(41.3, -8.4)],
      ]);

      final route = parser.parse(gpx)!;

      expect(route.segments, hasLength(2));
      expect(route.segments.first, hasLength(2));
      expect(route.segments.last, hasLength(1));
      expect(route.points, hasLength(3));
      expect(route.start!.latitude, closeTo(41.1, 1e-6));
      expect(route.end!.latitude, closeTo(41.3, 1e-6));
    });

    test('reads the time, elevation and heart rate of each point', () {
      final start = DateTime.utc(2026, 6, 3, 9);
      final gpx = buildGpx([
        [
          GpxTrackPoint(
            latitude: 41.1,
            longitude: -8.6,
            time: start,
            elevationMeters: 12.5,
            heartRate: 140,
            cadence: 80,
          ),
          GpxTrackPoint(
            latitude: 41.2,
            longitude: -8.5,
            time: start.add(const Duration(seconds: 1)),
          ),
        ],
        [
          GpxTrackPoint(
            latitude: 41.3,
            longitude: -8.4,
            time: start.add(const Duration(seconds: 9)),
            heartRate: 150,
          ),
        ],
      ]);

      final segments = parser.parseTrack(gpx);

      expect(segments, hasLength(2));
      final first = segments.first.first;
      expect(first.latitude, closeTo(41.1, 1e-6));
      expect(first.time, start);
      expect(first.elevationMeters, 12.5);
      expect(first.heartRate, 140);
      expect(segments.first.last.elevationMeters, isNull);
      expect(segments.first.last.heartRate, isNull);
      expect(segments.last.single.heartRate, 150);
      expect(segments.last.single.time, start.add(const Duration(seconds: 9)));
    });

    test('leaves out track points without a valid time', () {
      const gpx = '''
<gpx><trk><trkseg>
<trkpt lat="41.1" lon="-8.6"><time>2026-06-03T09:00:00.000Z</time></trkpt>
<trkpt lat="41.2" lon="-8.5"/>
<trkpt lat="41.3" lon="-8.4"><time>soon</time></trkpt>
</trkseg><trkseg>
<trkpt lat="41.4" lon="-8.3"></trkpt>
</trkseg></trk></gpx>''';

      final segments = parser.parseTrack(gpx);

      expect(segments, hasLength(1));
      expect(segments.single.single.latitude, closeTo(41.1, 1e-6));
    });

    test('reads lon before lat and single-quoted attributes', () {
      const gpx = '''
<gpx><trk><trkseg>
<trkpt lon="-8.6" lat="41.1"><ele>3</ele></trkpt>
<trkpt lat='41.2' lon='-8.5'/>
<trkpt  extra="x"  lon = '-8.4'  lat = "41.3" >
</trkpt>
</trkseg></trk></gpx>''';

      final route = parser.parse(gpx)!;

      expect(route.points, hasLength(3));
      expect(route.points[0].latitude, closeTo(41.1, 1e-9));
      expect(route.points[0].longitude, closeTo(-8.6, 1e-9));
      expect(route.points[1].latitude, closeTo(41.2, 1e-9));
      expect(route.points[2].longitude, closeTo(-8.4, 1e-9));
    });

    test('skips a track point missing one coordinate', () {
      const gpx =
          '<trkseg><trkpt lat="41.1"></trkpt>'
          '<trkpt lat="41.2" lon="-8.5"></trkpt></trkseg>';

      expect(parser.parse(gpx)!.points, hasLength(1));
    });

    test('returns null when the document has no track points', () {
      expect(parser.parse(buildGpx([[]])), isNull);
    });

    test('returns null for content that is not GPX', () {
      expect(parser.parse('not a gpx document'), isNull);
    });

    test('skips out-of-range coordinates', () {
      const gpx =
          '<gpx><trk><trkseg>'
          '<trkpt lat="91.0" lon="0.0"></trkpt>'
          '<trkpt lat="10.0" lon="20.0"></trkpt>'
          '</trkseg></trk></gpx>';

      final route = parser.parse(gpx)!;

      expect(route.points, hasLength(1));
      expect(route.points.single.latitude, 10.0);
      expect(route.points.single.longitude, 20.0);
    });
  });
}
