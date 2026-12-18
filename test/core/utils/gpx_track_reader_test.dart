import 'dart:convert';

import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/core/utils/gpx_track_reader.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime.utc(2026, 3, 1, 10);

  Future<List<GpxSegmentPoint>> read(String document) =>
      readGpxTrackPoints(Stream.fromIterable(LineSplitter.split(document)))
          .toList();

  test('reads every point the GPX writer wrote, with its segment', () async {
    final first = GpxTrackPoint(
      latitude: 41.1234567,
      longitude: -8.6,
      time: start,
      elevationMeters: 12.5,
      heartRate: 150,
      cadence: 85,
      powerWatts: 210,
    );
    final second = GpxTrackPoint(
      latitude: 41.2,
      longitude: -8.5,
      time: start.add(const Duration(seconds: 5)),
    );
    final third = GpxTrackPoint(
      latitude: 41.3,
      longitude: -8.4,
      time: start.add(const Duration(minutes: 1)),
      heartRate: 160,
    );

    final points = await read(
      buildGpxDocument(
        name: 'run & ride',
        type: 'run',
        metadataTime: start.subtract(const Duration(hours: 1)),
        segments: [
          [first, second],
          [third],
        ],
      ),
    );

    expect(points.map((point) => point.segment), [0, 0, 1]);
    final read0 = points[0].point;
    expect(read0.latitude, 41.1234567);
    expect(read0.longitude, -8.6);
    expect(read0.time, start);
    expect(read0.elevationMeters, 12.5);
    expect(read0.heartRate, 150);
    expect(read0.cadence, 85);
    expect(read0.powerWatts, 210);
    final read1 = points[1].point;
    expect(read1.time, second.time);
    expect(read1.elevationMeters, isNull);
    expect(read1.heartRate, isNull);
    expect(read1.cadence, isNull);
    expect(read1.powerWatts, isNull);
    expect(points[2].point.heartRate, 160);
  });

  test('reads no points from a track without any', () async {
    expect(
      await read(buildGpxDocument(name: 'run', type: 'run', segments: [[]])),
      isEmpty,
    );
  });

  test('refuses a point without a time', () {
    const document = '''
<gpx>
  <trk>
    <trkseg>
      <trkpt lat="41" lon="-8">
      </trkpt>
    </trkseg>
  </trk>
</gpx>''';

    expect(read(document), throwsFormatException);
  });

  test('refuses a point without a position', () {
    const document = '''
<gpx>
  <trk>
    <trkseg>
      <trkpt lat="41">
        <time>2026-03-01T10:00:00.000Z</time>
      </trkpt>
    </trkseg>
  </trk>
</gpx>''';

    expect(read(document), throwsFormatException);
  });
}
