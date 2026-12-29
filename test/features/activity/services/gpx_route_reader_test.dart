import 'dart:io';

import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/features/activity/services/gpx_route_reader.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('gpx_route_reader_');
  });

  tearDown(() => directory.delete(recursive: true));

  Future<String> write(String contents) async {
    final file = File('${directory.path}/route.gpx');
    await file.writeAsString(contents);
    return file.path;
  }

  GpxTrackPoint point(double latitude, double longitude) => GpxTrackPoint(
    latitude: latitude,
    longitude: longitude,
    time: DateTime.utc(2026),
  );

  String document(List<List<GpxTrackPoint>> segments) =>
      buildGpxDocument(name: 'run', type: 'run', segments: segments);

  test('reads the points of each segment, leaving out empty ones', () async {
    final path = await write(
      document([
        [point(41.1, -8.6), point(41.2, -8.5)],
        [],
        [point(41.3, -8.4)],
      ]),
    );

    final route = (await readGpxRoute(path))!;

    expect(route.segments.map((segment) => segment.length), [2, 1]);
    expect(route.points, hasLength(3));
    expect(route.start!.latitude, closeTo(41.1, 1e-6));
    expect(route.start!.longitude, closeTo(-8.6, 1e-6));
    expect(route.end!.latitude, closeTo(41.3, 1e-6));
  });

  test('gives no route for a file without track points', () async {
    expect(await readGpxRoute(await write(document([[]]))), isNull);
  });

  test('refuses a file with a point the app would not write', () async {
    final path = await write('''
<gpx>
<trkseg>
<trkpt lat="41.1">
</trkpt>
</trkseg>
</gpx>
''');

    await expectLater(readGpxRoute(path), throwsFormatException);
  });
}
