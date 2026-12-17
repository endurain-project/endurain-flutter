import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/split_interval.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SplitInterval', () {
    test('defaults to a 1km distance interval', () {
      const interval = SplitInterval();

      expect(interval.unit, SplitIntervalUnit.distance);
      expect(interval.distanceMeters, 1000);
    });

    test('defaults are one km for runs and five km for rides', () {
      expect(SplitInterval.defaultsFor(ActivityType.run).distanceMeters, 1000);
      expect(SplitInterval.defaultsFor(ActivityType.walk).distanceMeters, 1000);
      expect(SplitInterval.defaultsFor(ActivityType.hike).distanceMeters, 1000);
      expect(SplitInterval.defaultsFor(ActivityType.ride).distanceMeters, 5000);
      expect(
        SplitInterval.defaultsFor(ActivityType.other).distanceMeters,
        1000,
      );
    });

    test('imperial defaults are one or five exact miles', () {
      expect(
        SplitInterval.defaultsFor(
          ActivityType.run,
          measurementSystem: MeasurementSystem.imperial,
        ).distanceMeters,
        UnitConversions.metersPerMile,
      );
      expect(
        SplitInterval.defaultsFor(
          ActivityType.ride,
          measurementSystem: MeasurementSystem.imperial,
        ).distanceMeters,
        5 * UnitConversions.metersPerMile,
      );
    });

    test('copyWith clamps distance to the supported range', () {
      const interval = SplitInterval();

      expect(
        interval.copyWith(distanceMeters: 1).distanceMeters,
        SplitInterval.minDistanceMeters,
      );
      expect(
        interval.copyWith(distanceMeters: 1000000).distanceMeters,
        SplitInterval.maxDistanceMeters,
      );
    });

    test('copyWith clamps time to the supported range', () {
      const interval = SplitInterval();

      expect(
        interval.copyWith(timeSeconds: 1).timeSeconds,
        SplitInterval.minTimeSeconds,
      );
      expect(
        interval.copyWith(timeSeconds: 100000).timeSeconds,
        SplitInterval.maxTimeSeconds,
      );
    });

    test('toJson/fromJson round-trips every field', () {
      const interval = SplitInterval(
        unit: SplitIntervalUnit.time,
        distanceMeters: 2500,
        timeSeconds: 600,
      );

      expect(SplitInterval.fromJson(interval.toJson()), interval);
    });

    test('fromJson falls back to defaults for malformed input', () {
      expect(SplitInterval.fromJson('not a map'), const SplitInterval());
      expect(SplitInterval.fromJson(null), const SplitInterval());
    });

    test('fromJson clamps out-of-range persisted values', () {
      final decoded = SplitInterval.fromJson({
        'unit': 'distance',
        'distanceMeters': -5,
        'timeSeconds': 999999,
      });

      expect(decoded.distanceMeters, SplitInterval.minDistanceMeters);
      expect(decoded.timeSeconds, SplitInterval.maxTimeSeconds);
    });
  });
}
