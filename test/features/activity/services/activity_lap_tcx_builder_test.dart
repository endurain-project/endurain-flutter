import 'dart:convert';

import 'package:endurain/core/utils/gpx_document_builder.dart';
import 'package:endurain/core/utils/gpx_track_reader.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';
import 'package:endurain/features/activity/services/activity_lap_tcx_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime.utc(2026, 3, 1, 10);
  DateTime at(int seconds) => start.add(Duration(seconds: seconds));

  GpxTrackPoint point(int seconds, double latitude) =>
      GpxTrackPoint(latitude: latitude, longitude: -8.6, time: at(seconds));

  /// Two segments with a pause between 20 s and 40 s.
  final gpx = buildGpxDocument(
    name: 'run',
    type: 'run',
    segments: [
      [
        GpxTrackPoint(
          latitude: 41,
          longitude: -8.6,
          time: at(0),
          elevationMeters: 10,
          heartRate: 150,
          cadence: 85,
          powerWatts: 200,
        ),
        point(10, 41.0001),
        point(20, 41.0002),
      ],
      [point(40, 41.0003), point(50, 41.0004)],
    ],
  );

  /// Lap 2 starts exactly at the 20 s point; lap 3, closed by Stop right
  /// after its press, holds no point.
  final laps = [
    RecordingLap(
      number: 1,
      startedAt: at(0),
      durationSeconds: 20,
      distanceMeters: 50.44,
    ),
    RecordingLap(
      number: 2,
      startedAt: at(20),
      durationSeconds: 20,
      distanceMeters: 40,
    ),
    RecordingLap(
      number: 3,
      startedAt: at(60),
      durationSeconds: 0,
      distanceMeters: 0,
    ),
  ];

  Future<String> build({
    ActivityType type = ActivityType.run,
    List<RecordingLap>? lapsOverride,
  }) => lappedTcxChunks(
    activityType: type,
    laps: lapsOverride ?? laps,
    points: readGpxTrackPoints(Stream.fromIterable(LineSplitter.split(gpx))),
  ).join();

  String trackpoint(int seconds, String latitude) =>
      '          <Trackpoint>\n'
      '            <Time>${at(seconds).toIso8601String()}</Time>\n'
      '            <Position>\n'
      '              <LatitudeDegrees>$latitude</LatitudeDegrees>\n'
      '              <LongitudeDegrees>-8.6</LongitudeDegrees>\n'
      '            </Position>\n'
      '          </Trackpoint>\n';

  String lapHeader(int seconds, String time, String distance) =>
      '      <Lap StartTime="${at(seconds).toIso8601String()}">\n'
      '        <TotalTimeSeconds>$time</TotalTimeSeconds>\n'
      '        <DistanceMeters>$distance</DistanceMeters>\n'
      '        <Intensity>Active</Intensity>\n'
      '        <TriggerMethod>Manual</TriggerMethod>\n';

  test('writes one lap per stored lap with its points and pauses', () async {
    expect(
      await build(),
      '<?xml version="1.0" encoding="UTF-8"?>\n'
      '<TrainingCenterDatabase xmlns="http://www.garmin.com/xmlschemas/TrainingCenterDatabase/v2">\n'
      '  <Activities>\n'
      '    <Activity Sport="Running">\n'
      '      <Id>2026-03-01T10:00:00.000Z</Id>\n'
      '${lapHeader(0, '20', '50.4')}'
      '        <Track>\n'
      '          <Trackpoint>\n'
      '            <Time>2026-03-01T10:00:00.000Z</Time>\n'
      '            <Position>\n'
      '              <LatitudeDegrees>41</LatitudeDegrees>\n'
      '              <LongitudeDegrees>-8.6</LongitudeDegrees>\n'
      '            </Position>\n'
      '            <AltitudeMeters>10.0</AltitudeMeters>\n'
      '            <HeartRateBpm>\n'
      '              <Value>150</Value>\n'
      '            </HeartRateBpm>\n'
      '            <Extensions>\n'
      '              <TPX xmlns="http://www.garmin.com/xmlschemas/ActivityExtension/v2">\n'
      '                <RunCadence>85</RunCadence>\n'
      '                <Watts>200</Watts>\n'
      '              </TPX>\n'
      '            </Extensions>\n'
      '          </Trackpoint>\n'
      '${trackpoint(10, '41.0001')}'
      '        </Track>\n'
      '      </Lap>\n'
      '${lapHeader(20, '20', '40')}'
      '        <Track>\n'
      '${trackpoint(20, '41.0002')}'
      '        </Track>\n'
      '        <Track>\n'
      '${trackpoint(40, '41.0003')}'
      '${trackpoint(50, '41.0004')}'
      '        </Track>\n'
      '      </Lap>\n'
      '${lapHeader(60, '0', '0')}'
      '      </Lap>\n'
      '    </Activity>\n'
      '  </Activities>\n'
      '</TrainingCenterDatabase>\n',
    );
  });

  test('writes a ride as biking with a pedalling cadence', () async {
    final document = await build(type: ActivityType.ride);

    expect(document, contains('<Activity Sport="Biking">'));
    expect(document, contains('            <Cadence>85</Cadence>\n'));
    expect(document, isNot(contains('RunCadence')));
    expect(document, contains('<Watts>200</Watts>'));
  });

  test('writes a walk as other, with its run cadence', () async {
    final document = await build(type: ActivityType.walk);

    expect(document, contains('<Activity Sport="Other">'));
    expect(document, contains('<RunCadence>85</RunCadence>'));
  });

  test('builds the same document every time', () async {
    expect(await build(), await build());
  });

  test('refuses a recording without laps', () {
    expect(build(lapsOverride: const []), throwsArgumentError);
  });
}
