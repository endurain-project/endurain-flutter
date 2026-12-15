import 'package:endurain/core/utils/tcx_document_builder.dart';
import 'package:endurain/core/utils/tcx_document_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime.utc(2026, 6, 3, 9);

  String document(List<List<TcxTrackPoint>> tracks) => buildTcxDocument(
    sport: TcxSport.other,
    startedAt: start,
    totalTimeSeconds: 600,
    distanceMeters: 0,
    tracks: tracks,
  );

  test('reads back the tracks the builder wrote', () {
    final tracks = [
      [
        TcxTrackPoint(time: start, heartRate: 120),
        TcxTrackPoint(time: start.add(const Duration(minutes: 1))),
      ],
      [
        TcxTrackPoint(
          time: start.add(const Duration(minutes: 5)),
          heartRate: 140,
        ),
      ],
    ];

    final parsed = parseTcxTracks(document(tracks));

    expect(
      [
        for (final track in parsed)
          [for (final point in track) (point.time, point.heartRate)],
      ],
      [
        for (final track in tracks)
          [for (final point in track) (point.time, point.heartRate)],
      ],
    );
    expect(parsed.first.first.time.isUtc, isTrue);
  });

  test('leaves out a trackpoint without a valid time', () {
    final parsed = parseTcxTracks(
      '<Track>'
      '<Trackpoint><Time>not a time</Time></Trackpoint>'
      '<Trackpoint><HeartRateBpm><Value>90</Value></HeartRateBpm></Trackpoint>'
      '<Trackpoint><Time>2026-06-03T09:00:00Z</Time>'
      '<HeartRateBpm><Value>x</Value></HeartRateBpm></Trackpoint>'
      '</Track>',
    );

    expect(parsed, hasLength(1));
    expect(parsed.single.single.time, start);
    expect(parsed.single.single.heartRate, isNull);
  });

  test('drops a track without points', () {
    final parsed = parseTcxTracks(
      '<Track></Track>'
      '<Track><Trackpoint><Time>2026-06-03T09:00:00Z</Time></Trackpoint>'
      '</Track>',
    );

    expect(parsed, hasLength(1));
  });

  test('gives no tracks for a document without any', () {
    expect(parseTcxTracks('<TrainingCenterDatabase/>'), isEmpty);
  });
}
