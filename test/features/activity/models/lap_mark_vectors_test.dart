import 'dart:convert';
import 'dart:io';

import 'package:endurain/features/activity/models/active_activity_session.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs the 'parseCases' of test/fixtures/lap_mark_vectors.json, which the
/// Kotlin (LapMarksTest.kt) and Swift (NativeSharedVectorsTests.swift) tests
/// also read, so the three readers of a session's laps cannot drift.
void main() {
  final json = jsonDecode(
    File('test/fixtures/lap_mark_vectors.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  for (final vector
      in (json['parseCases'] as List).cast<Map<String, dynamic>>()) {
    test(vector['name'] as String, () {
      final session = ActiveActivitySession.fromJson({
        'localSessionId': 'session-1',
        'activityType': 'run',
        'status': 'recording',
        'startedAt': '2026-03-01T10:00:00.000Z',
        ...(vector['session'] as Map<String, dynamic>),
      });

      expect(
        [for (final lap in session.laps) lap.toJson()],
        [
          for (final lap
              in (vector['expect'] as List).cast<Map<String, dynamic>>())
            {
              'at': lap['at'],
              'elapsedSeconds': lap['elapsedSeconds'],
              if (lap.containsKey('distanceMeters'))
                'distanceMeters': (lap['distanceMeters'] as num).toDouble(),
            },
        ],
      );
    });
  }
}
