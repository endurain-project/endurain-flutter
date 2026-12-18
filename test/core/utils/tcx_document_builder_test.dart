import 'package:endurain/core/models/time_span.dart';
import 'package:endurain/core/utils/tcx_document_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime.utc(2027, 1, 15, 8);
  DateTime at(int seconds) => start.add(Duration(seconds: seconds));

  group('buildTcxDocument', () {
    test('writes the lap, its totals and one track per segment', () {
      final document = buildTcxDocument(
        sport: TcxSport.running,
        startedAt: start,
        totalTimeSeconds: 59.6,
        distanceMeters: 1234.5,
        tracks: [
          [
            TcxTrackPoint(time: at(0)),
            TcxTrackPoint(time: at(10), heartRate: 151),
          ],
        ],
      );

      expect(
        document,
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<TrainingCenterDatabase xmlns="http://www.garmin.com/xmlschemas/TrainingCenterDatabase/v2">\n'
        '  <Activities>\n'
        '    <Activity Sport="Running">\n'
        '      <Id>2027-01-15T08:00:00.000Z</Id>\n'
        '      <Lap StartTime="2027-01-15T08:00:00.000Z">\n'
        '        <TotalTimeSeconds>59.6</TotalTimeSeconds>\n'
        '        <DistanceMeters>1234.5</DistanceMeters>\n'
        '        <Intensity>Active</Intensity>\n'
        '        <TriggerMethod>Manual</TriggerMethod>\n'
        '        <Track>\n'
        '          <Trackpoint>\n'
        '            <Time>2027-01-15T08:00:00.000Z</Time>\n'
        '          </Trackpoint>\n'
        '          <Trackpoint>\n'
        '            <Time>2027-01-15T08:00:10.000Z</Time>\n'
        '            <HeartRateBpm>\n'
        '              <Value>151</Value>\n'
        '            </HeartRateBpm>\n'
        '          </Trackpoint>\n'
        '        </Track>\n'
        '      </Lap>\n'
        '    </Activity>\n'
        '  </Activities>\n'
        '</TrainingCenterDatabase>\n',
      );
    });

    test('writes a track for each entry and the sport value', () {
      final document = buildTcxDocument(
        sport: TcxSport.biking,
        startedAt: start,
        totalTimeSeconds: 20,
        distanceMeters: 0,
        tracks: [
          [TcxTrackPoint(time: at(0))],
          [TcxTrackPoint(time: at(20), heartRate: 90)],
        ],
      );

      expect(document, contains('<Activity Sport="Biking">'));
      expect('<Track>'.allMatches(document), hasLength(2));
      expect(document, contains('<DistanceMeters>0</DistanceMeters>'));
    });

    test('never writes calories, so the server estimates them', () {
      final document = buildTcxDocument(
        sport: TcxSport.other,
        startedAt: start,
        totalTimeSeconds: 10,
        distanceMeters: 0,
        tracks: [
          [TcxTrackPoint(time: at(0))],
        ],
      );

      expect(document, isNot(contains('Calories')));
    });

    test('rejects no tracks', () {
      expect(
        () => buildTcxDocument(
          sport: TcxSport.other,
          startedAt: start,
          totalTimeSeconds: 0,
          distanceMeters: 0,
          tracks: const [],
        ),
        throwsArgumentError,
      );
    });

    test('rejects an empty track', () {
      expect(
        () => buildTcxDocument(
          sport: TcxSport.other,
          startedAt: start,
          totalTimeSeconds: 0,
          distanceMeters: 0,
          tracks: [
            [TcxTrackPoint(time: at(0))],
            const [],
          ],
        ),
        throwsArgumentError,
      );
    });
  });

  group('tcxLapValue', () {
    test('is the value as the file holds it, to one decimal', () {
      expect(tcxLapValue(1799.96), 1800);
      expect(tcxLapValue(5013.46), 5013.5);
      expect(tcxLapValue(59.64), 59.6);
      expect(tcxLapValue(0.04), 0);
      expect(tcxLapValue(-0.01), 0);
    });

    test('is what buildTcxDocument writes', () {
      final document = buildTcxDocument(
        sport: TcxSport.other,
        startedAt: start,
        totalTimeSeconds: 1799.96,
        distanceMeters: 5013.46,
        tracks: [
          [TcxTrackPoint(time: start)],
        ],
      );

      expect(document, contains('<TotalTimeSeconds>1800</TotalTimeSeconds>'));
      expect(document, contains('<DistanceMeters>5013.5</DistanceMeters>'));
    });
  });

  group('buildLappedTcxDocument', () {
    test('writes one lap each, a lap without a track having no Track', () {
      final document = buildLappedTcxDocument(
        sport: TcxSport.running,
        startedAt: start,
        laps: [
          TcxLap(
            startedAt: start,
            totalTimeSeconds: 30,
            distanceMeters: 41.5,
            tracks: [
              [TcxTrackPoint(time: at(0)), TcxTrackPoint(time: at(30))],
            ],
          ),
          TcxLap(
            startedAt: at(30),
            totalTimeSeconds: 0,
            distanceMeters: 0,
            tracks: const [],
          ),
        ],
      );

      expect('<Lap '.allMatches(document), hasLength(2));
      expect('<Track>'.allMatches(document), hasLength(1));
      expect(document, contains('<Lap StartTime="2027-01-15T08:00:30.000Z">'));
      expect(document, contains('<DistanceMeters>41.5</DistanceMeters>'));
    });

    test('is what buildTcxDocument writes for one lap', () {
      final tracks = [
        [TcxTrackPoint(time: at(0), heartRate: 90)],
      ];

      expect(
        buildLappedTcxDocument(
          sport: TcxSport.other,
          startedAt: start,
          laps: [
            TcxLap(
              startedAt: start,
              totalTimeSeconds: 10,
              distanceMeters: 5,
              tracks: tracks,
            ),
          ],
        ),
        buildTcxDocument(
          sport: TcxSport.other,
          startedAt: start,
          totalTimeSeconds: 10,
          distanceMeters: 5,
          tracks: tracks,
        ),
      );
    });

    test('rejects no laps and an empty track', () {
      expect(
        () => buildLappedTcxDocument(
          sport: TcxSport.other,
          startedAt: start,
          laps: const [],
        ),
        throwsArgumentError,
      );
      expect(
        () => buildLappedTcxDocument(
          sport: TcxSport.other,
          startedAt: start,
          laps: [
            TcxLap(
              startedAt: start,
              totalTimeSeconds: 0,
              distanceMeters: 0,
              tracks: const [[]],
            ),
          ],
        ),
        throwsArgumentError,
      );
    });
  });

  group('tcxTracksSpanning', () {
    List<List<DateTime>> times(List<List<TcxTrackPoint>> tracks) => [
      for (final track in tracks) [for (final point in track) point.time],
    ];

    TimeSpan span(int from, int to) => (start: at(from), end: at(to));

    test('without readings holds the start and the end of the span', () {
      final tracks = tcxTracksSpanning(
        spans: [span(0, 60)],
        readings: const [],
      );

      expect(times(tracks), [
        [start, at(60)],
      ]);
      expect(tracks.single.every((point) => point.heartRate == null), isTrue);
    });

    test('a span of zero length holds one point', () {
      final tracks = tcxTracksSpanning(
        spans: [span(0, 0)],
        readings: [TcxTrackPoint(time: at(0), heartRate: 90)],
      );

      expect(times(tracks), [
        [start],
      ]);
    });

    test('keeps the readings inside a span and drops the ones outside', () {
      final tracks = tcxTracksSpanning(
        spans: [span(0, 60)],
        readings: [
          TcxTrackPoint(time: at(-5), heartRate: 80),
          TcxTrackPoint(time: at(0), heartRate: 90),
          TcxTrackPoint(time: at(30), heartRate: 95),
          TcxTrackPoint(time: at(60), heartRate: 100),
          TcxTrackPoint(time: at(61), heartRate: 110),
        ],
      );

      expect(times(tracks), [
        [at(0), at(30), at(60)],
      ]);
      expect([for (final p in tracks.single) p.heartRate], [null, 95, null]);
    });

    test('sorts the readings by time', () {
      final tracks = tcxTracksSpanning(
        spans: [span(0, 30)],
        readings: [
          TcxTrackPoint(time: at(20), heartRate: 3),
          TcxTrackPoint(time: at(5), heartRate: 1),
          TcxTrackPoint(time: at(10), heartRate: 2),
        ],
      );

      expect(
        [for (final p in tracks.single) p.heartRate],
        [null, 1, 2, 3, null],
      );
    });

    test('makes one track per span, even one without readings', () {
      final tracks = tcxTracksSpanning(
        spans: [span(0, 20), span(30, 40), span(50, 100)],
        readings: [
          TcxTrackPoint(time: at(10), heartRate: 90),
          TcxTrackPoint(time: at(80), heartRate: 99),
        ],
      );

      expect(times(tracks), [
        [at(0), at(10), at(20)],
        [at(30), at(40)],
        [at(50), at(80), at(100)],
      ]);
    });

    test('drops the readings taken in a pause', () {
      final tracks = tcxTracksSpanning(
        spans: [span(0, 20), span(40, 60)],
        readings: [
          TcxTrackPoint(time: at(10), heartRate: 90),
          TcxTrackPoint(time: at(30), heartRate: 95),
          TcxTrackPoint(time: at(50), heartRate: 99),
        ],
      );

      expect(
        [
          for (final track in tracks) [for (final p in track) p.heartRate],
        ],
        [
          [null, 90, null],
          [null, 99, null],
        ],
      );
    });

    test('has no track without a span', () {
      expect(tcxTracksSpanning(spans: const [], readings: const []), isEmpty);
    });
  });
}
