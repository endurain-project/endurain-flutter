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

  group('tcxTracksSpanning', () {
    List<List<DateTime>> times(List<List<TcxTrackPoint>> tracks) => [
      for (final track in tracks) [for (final point in track) point.time],
    ];

    test('without readings holds the start and the end', () {
      final tracks = tcxTracksSpanning(
        startedAt: start,
        endedAt: at(60),
        segments: const [],
      );

      expect(times(tracks), [
        [start, at(60)],
      ]);
      expect(tracks.single.every((point) => point.heartRate == null), isTrue);
    });

    test('without readings and a zero length holds one point', () {
      final tracks = tcxTracksSpanning(
        startedAt: start,
        endedAt: start,
        segments: const [],
      );

      expect(times(tracks), [
        [start],
      ]);
    });

    test('drops readings outside the activity', () {
      final tracks = tcxTracksSpanning(
        startedAt: start,
        endedAt: at(60),
        segments: [
          [
            TcxTrackPoint(time: at(-5), heartRate: 80),
            TcxTrackPoint(time: at(0), heartRate: 90),
            TcxTrackPoint(time: at(60), heartRate: 100),
            TcxTrackPoint(time: at(61), heartRate: 110),
          ],
        ],
      );

      expect(times(tracks), [
        [at(0), at(60)],
      ]);
      expect([for (final p in tracks.single) p.heartRate], [90, 100]);
    });

    test('a segment with only outside readings counts as empty', () {
      final tracks = tcxTracksSpanning(
        startedAt: start,
        endedAt: at(60),
        segments: [
          [TcxTrackPoint(time: at(-5), heartRate: 80)],
        ],
      );

      expect(times(tracks), [
        [start, at(60)],
      ]);
    });

    test('sorts the readings of a segment by time', () {
      final tracks = tcxTracksSpanning(
        startedAt: start,
        endedAt: at(30),
        segments: [
          [
            TcxTrackPoint(time: at(30), heartRate: 3),
            TcxTrackPoint(time: at(0), heartRate: 1),
            TcxTrackPoint(time: at(15), heartRate: 2),
          ],
        ],
      );

      expect([for (final p in tracks.single) p.heartRate], [1, 2, 3]);
    });

    test(
      'adds a start and an end point only where the readings stop short',
      () {
        final tracks = tcxTracksSpanning(
          startedAt: start,
          endedAt: at(60),
          segments: [
            [TcxTrackPoint(time: at(10), heartRate: 90)],
          ],
        );

        expect(times(tracks), [
          [start, at(10), at(60)],
        ]);
        expect([for (final p in tracks.single) p.heartRate], [null, 90, null]);
      },
    );

    test('keeps a track that already spans the activity as it is', () {
      final tracks = tcxTracksSpanning(
        startedAt: start,
        endedAt: at(60),
        segments: [
          [
            TcxTrackPoint(time: at(0), heartRate: 90),
            TcxTrackPoint(time: at(60), heartRate: 100),
          ],
        ],
      );

      expect(times(tracks), [
        [at(0), at(60)],
      ]);
    });

    test('brackets the first and last track of several segments', () {
      final tracks = tcxTracksSpanning(
        startedAt: start,
        endedAt: at(100),
        segments: [
          [TcxTrackPoint(time: at(10), heartRate: 90)],
          const [],
          [TcxTrackPoint(time: at(50), heartRate: 95)],
          [TcxTrackPoint(time: at(80), heartRate: 99)],
        ],
      );

      expect(times(tracks), [
        [start, at(10)],
        [at(50)],
        [at(80), at(100)],
      ]);
    });
  });
}
