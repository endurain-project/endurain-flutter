import 'dart:convert';
import 'dart:io';

import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_track_point.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/recorded_track.dart';
import 'package:endurain/features/activity/services/activity_stats_formatter.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs test/fixtures/recording_notification_vectors.json, which the Android
/// RecordingNotificationVectorsTest.kt and the iPhone
/// NativeSharedVectorsTests.swift also read, so the notification and the Live
/// Activity show the same distance and speed with and without Flutter.
void main() {
  final json = jsonDecode(
    File('test/fixtures/recording_notification_vectors.json')
        .readAsStringSync(),
  ) as Map<String, dynamic>;
  final tolerance = (json['tolerance'] as num).toDouble();
  List<Map<String, dynamic>> cases(String key) =>
      (json[key] as List).cast<Map<String, dynamic>>();

  group('track', () {
    for (final vector in cases('track')) {
      test(vector['name'] as String, () {
        final type = ActivityType.values.firstWhere(
          (type) => type.apiValue == vector['activityType'],
        );
        final formatter = ActivityStatsFormatter.of(AppLocalizationsEn());
        expect(
          formatter.metricsFormat(type, locale: 'en').maxSpeedMetersPerSecond,
          vector['maxSpeedMetersPerSecond'],
        );
        var state = ActivityRecordingState(
          status: ActivityRecordingStatus.recording,
          activityType: type,
        );
        Object? segmentIndex;
        for (final fix
            in (vector['fixes'] as List).cast<Map<String, dynamic>>()) {
          state = state.appendTrackRuns([
            TrackRun([
              ActivityTrackPoint(
                latitude: fix['latitude'] as double,
                longitude: fix['longitude'] as double,
                timestamp: DateTime.fromMillisecondsSinceEpoch(
                  fix['timeMillis'] as int,
                  isUtc: true,
                ),
              ),
            ], startsNewSegment: fix['segmentIndex'] != segmentIndex),
          ]);
          segmentIndex = fix['segmentIndex'];
          expect(
            state.track.stats.distanceMeters,
            closeTo(fix['distanceMeters'] as num, tolerance),
          );
          expect(
            state.liveSpeedMetersPerSecond,
            closeTo(fix['speedMetersPerSecond'] as num, tolerance),
          );
        }
      });
    }
  });

  group('distance', () {
    for (final vector in cases('distance')) {
      test(vector['name'] as String, () {
        final formatter = ActivityStatsFormatter.of(
          AppLocalizationsEn(),
          system: vector['useImperialUnits'] as bool
              ? MeasurementSystem.imperial
              : MeasurementSystem.metric,
        );
        final locale = vector['numberLocale'] as String;
        final format = formatter.metricsFormat(
          ActivityType.run,
          locale: locale,
        );
        expect(format.decimalSeparator, vector['decimalSeparator']);
        expect(format.groupingSeparator, vector['groupingSeparator']);
        expect(
          formatter.formatDistance(
            (vector['meters'] as num).toDouble(),
            locale: locale,
          ),
          vector['expected'],
        );
      });
    }
  });
}
