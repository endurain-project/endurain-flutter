import 'dart:convert';
import 'dart:io';

import 'package:endurain/core/utils/tcx_document_builder.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/services/activity_track_outlier_filter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ActivityType', () {
    test('writes only the sports TCX names', () {
      expect(ActivityType.run.tcxSport, TcxSport.running);
      expect(ActivityType.trailRun.tcxSport, TcxSport.running);
      expect(ActivityType.ride.tcxSport, TcxSport.biking);
      expect(ActivityType.gravelRide.tcxSport, TcxSport.biking);
      expect(ActivityType.ebikeMountainRide.tcxSport, TcxSport.biking);
      expect(ActivityType.walk.tcxSport, TcxSport.other);
      expect(ActivityType.hike.tcxSport, TcxSport.other);
      expect(ActivityType.sailing.tcxSport, TcxSport.other);
      expect(ActivityType.other.tcxSport, TcxSport.other);
    });

    test(
      'needs the server type set after a TCX upload unless TCX implies it',
      () {
        expect(ActivityType.run.needsServerTypeAfterTcxUpload, isFalse);
        expect(ActivityType.ride.needsServerTypeAfterTcxUpload, isFalse);
        expect(ActivityType.other.needsServerTypeAfterTcxUpload, isFalse);
        expect(ActivityType.walk.needsServerTypeAfterTcxUpload, isTrue);
        expect(ActivityType.hike.needsServerTypeAfterTcxUpload, isTrue);
        expect(ActivityType.sailing.needsServerTypeAfterTcxUpload, isTrue);
        // A TCX run or ride is typed as a plain run or ride by the server.
        expect(ActivityType.trailRun.needsServerTypeAfterTcxUpload, isTrue);
        expect(ActivityType.gravelRide.needsServerTypeAfterTcxUpload, isTrue);
      },
    );

    test('names the type the server gives a TCX upload', () {
      expect(ActivityType.trackRun.serverTypeFromTcx, 'run');
      expect(ActivityType.mtbRide.serverTypeFromTcx, 'ride');
      expect(ActivityType.sailing.serverTypeFromTcx, 'workout');
    });

    test('is on foot for the running, walking and hiking types', () {
      for (final type in ActivityType.values) {
        expect(
          type.isOnFoot,
          const {
            ActivityType.run,
            ActivityType.trailRun,
            ActivityType.trackRun,
            ActivityType.walk,
            ActivityType.hike,
            ActivityType.snowShoeing,
          }.contains(type),
          reason: type.name,
        );
      }
    });

    test('lists every type under one group, other last', () {
      expect(ActivityType.values.last, ActivityType.other);
      expect(ActivityType.sailing.group, ActivityTypeGroup.water);
      expect(ActivityType.ebikeRide.group, ActivityTypeGroup.cycling);
      // The picker shows a section per run of equal groups, so a group must
      // not be split across the declaration order.
      final order = <ActivityTypeGroup>[];
      for (final type in ActivityType.values) {
        if (order.isEmpty || order.last != type.group) order.add(type.group);
      }
      expect(order.toSet().length, order.length);
    });

    test('maps supported API values', () {
      expect(ActivityType.fromApiValue('run'), ActivityType.run);
      expect(ActivityType.fromApiValue('ride'), ActivityType.ride);
      expect(ActivityType.fromApiValue('walk'), ActivityType.walk);
      expect(ActivityType.fromApiValue('hike'), ActivityType.hike);
      expect(ActivityType.fromApiValue('other'), ActivityType.other);
      expect(ActivityType.fromApiValue('sailing'), ActivityType.sailing);
      expect(ActivityType.fromApiValue('trail_run'), ActivityType.trailRun);
    });

    test('has a distinct API value per type', () {
      final values = ActivityType.values.map((type) => type.apiValue);
      expect(values.toSet().length, values.length);
    });

    test('maps unknown and missing API values to other', () {
      expect(ActivityType.fromApiValue('swim'), ActivityType.other);
      expect(ActivityType.fromApiValue(null), ActivityType.other);
    });

    /// test/fixtures/activity_type_vectors.json, which the Wear OS
    /// (ActivityTypeVectorsTest.kt) and Apple Watch (WatchHealthKitTests.swift)
    /// tests also read, so the phone and the watches agree on every value.
    test('reads every wire value as the watches and health platforms do', () {
      final json = jsonDecode(
        File('test/fixtures/activity_type_vectors.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      for (final vector
          in (json['types'] as List).cast<Map<String, dynamic>>()) {
        final apiValue = vector['apiValue'] as String?;
        final type = ActivityType.fromApiValue(apiValue);

        expect(type.name, vector['dart'], reason: '$apiValue');
        expect(type.group.name, vector['group'], reason: '$apiValue');
        expect(
          ActivityTrackOutlierFilter.maxSpeedMetersPerSecond(type),
          vector['maxSpeedMetersPerSecond'],
          reason: '$apiValue',
        );
        if (vector['watch'] != null) {
          expect(type.apiValue, apiValue, reason: '$apiValue');
        }
      }
    });

    /// The Android phone app saves a recording to Health Connect by the
    /// type's API value, so only these vectors show it a type it has not
    /// mapped (HealthWorkoutSaveTest.kt).
    test('the shared vectors cover every type', () {
      final json = jsonDecode(
        File('test/fixtures/activity_type_vectors.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final covered = {
        for (final vector
            in (json['types'] as List).cast<Map<String, dynamic>>())
          vector['apiValue'],
      };

      expect(
        ActivityType.values
            .map((type) => type.apiValue)
            .toSet()
            .difference(covered),
        isEmpty,
      );
    });
  });
}
