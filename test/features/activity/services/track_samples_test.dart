import 'package:endurain/core/utils/tcx_document_builder.dart';
import 'package:endurain/features/activity/services/track_samples.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime.utc(2027, 1, 15, 8);
  DateTime at(int seconds) => start.add(Duration(seconds: seconds));

  group('TrackSamples.addTimedPoint', () {
    test('records a sample without a position and keeps the heart rate', () {
      final samples = TrackSamples()
        ..startSegment()
        ..addTimedPoint(TcxTrackPoint(time: at(5), heartRate: 120))
        ..addTimedPoint(TcxTrackPoint(time: at(10)));

      final ordered = samples.inTimeOrder;
      expect(ordered.map((sample) => sample.microseconds), [
        at(5).microsecondsSinceEpoch,
        at(10).microsecondsSinceEpoch,
      ]);
      expect(ordered.every((sample) => sample.position == null), isTrue);
      expect(ordered.map((sample) => sample.heartRate), [120, null]);
      expect(ordered.first.elevationMeters, isNull);
      expect(ordered.first.powerWatts, isNull);
      expect(ordered.first.cadence, isNull);
    });

    test('marks where recording resumed after a pause', () {
      final samples = TrackSamples()
        ..startSegment()
        ..addTimedPoint(TcxTrackPoint(time: at(0)))
        ..addTimedPoint(TcxTrackPoint(time: at(10)))
        ..startSegment()
        ..addTimedPoint(TcxTrackPoint(time: at(100)))
        ..addTimedPoint(TcxTrackPoint(time: at(110)));

      expect(samples.resumeTimes, {at(100).microsecondsSinceEpoch});
    });

    test('has no resume time within one segment', () {
      final samples = TrackSamples()
        ..startSegment()
        ..addTimedPoint(TcxTrackPoint(time: at(10)))
        ..addTimedPoint(TcxTrackPoint(time: at(0)));

      expect(samples.resumeTimes, isEmpty);
    });
  });
}
