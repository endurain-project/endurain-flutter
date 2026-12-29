import 'dart:convert';
import 'dart:io';

import 'package:endurain/features/watch/models/watch_session_handoff.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// test/fixtures/watch_handoff_payload_vectors.json, which the Wear OS
  /// (WatchProtocolTest.kt, WatchHandoffBuilderTest) and Apple Watch
  /// (PhoneLinkTests.swift) tests also read.
  final vectors = jsonDecode(
    File('test/fixtures/watch_handoff_payload_vectors.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  Map<String, Object?> validPayload() => {
    'version': WatchSessionHandoff.currentPayloadVersion,
    'source': 'appleWatch',
    'session': {
      'localSessionId': 'watch_session_1',
      'activityType': 'run',
      'status': 'completed',
      'startedAt': '2026-06-03T09:00:00.000Z',
      'endedAt': '2026-06-03T09:30:00.000Z',
      'elapsedDurationSeconds': 1800,
    },
    'points': [
      {'t': '2026-06-03T09:00:00.000Z', 'lat': 41.0, 'lon': -8.0, 'seg': 0},
      {'t': '2026-06-03T09:00:05.000Z', 'lat': 41.1, 'lon': -8.1, 'seg': 0},
    ],
  };

  group('WatchSessionHandoff.fromJson', () {
    test('parses a complete payload', () {
      final handoff = WatchSessionHandoff.fromJson(validPayload());

      expect(handoff.source, WatchSource.appleWatch);
      expect(handoff.isComplete, isTrue);
      expect(handoff.sessionId, 'watch_session_1');
      expect(handoff.points, hasLength(2));
      expect(handoff.session.elapsedDurationSeconds, 1800);
    });

    test('reads the current version the native receivers do', () {
      expect(
        WatchSessionHandoff.currentPayloadVersion,
        vectors['currentVersion'],
      );
    });

    test('accepts the payload versions the native receivers accept', () {
      for (final vector
          in (vectors['versions'] as List).cast<Map<String, dynamic>>()) {
        final version = vector['version'];
        final payload = validPayload();
        if (version == null) {
          payload.remove('version');
        } else {
          payload['version'] = version;
        }

        if (vector['accepted'] == true) {
          expect(
            WatchSessionHandoff.fromJson(payload).sessionId,
            'watch_session_1',
            reason: vector['name'] as String,
          );
        } else {
          expect(
            () => WatchSessionHandoff.fromJson(payload),
            throwsA(isA<FormatException>()),
            reason: vector['name'] as String,
          );
        }
      }
    });

    test('reads a missing payload version as the first one', () {
      final payload = validPayload()..remove('version');

      expect(WatchSessionHandoff.fromJson(payload).payloadVersion, 1);
    });

    test('rejects a payload version that is not a number', () {
      final payload = validPayload()..['version'] = '1';

      expect(
        () => WatchSessionHandoff.fromJson(payload),
        throwsA(isA<FormatException>()),
      );
    });

    test('reads every envelope the watch builders write', () {
      for (final vector
          in (vectors['payloads'] as List).cast<Map<String, dynamic>>()) {
        final expected = vector['expected'] as Map;
        final handoff = WatchSessionHandoff.fromJson(expected);
        final recording = vector['recording'] as Map;

        expect(
          handoff.sessionId,
          recording['sessionId'],
          reason: '${vector['name']}',
        );
        expect(
          handoff.source.name,
          vector['platform'] == 'wear' ? 'wearOs' : 'appleWatch',
        );
        expect(handoff.isComplete, isTrue);
        expect(handoff.healthWorkoutId, recording['healthWorkoutId']);
        expect(handoff.droppedPointCount, 0);
        expect(handoff.points, hasLength((expected['points'] as List).length));
        expect(
          handoff.heartRate,
          hasLength((expected['heartRate'] as List).length),
        );
        expect(handoff.distanceMeters, expected['distanceMeters']);
        expect(handoff.pauses, hasLength((expected['pauses'] as List).length));
        expect(handoff.toJson(), expected, reason: '${vector['name']}');
      }
    });

    test('rejects an unknown source', () {
      final payload = validPayload()..['source'] = 'tizen';

      expect(
        () => WatchSessionHandoff.fromJson(payload),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejects a missing session envelope', () {
      final payload = validPayload()..remove('session');

      expect(
        () => WatchSessionHandoff.fromJson(payload),
        throwsA(isA<FormatException>()),
      );
    });

    test('skips malformed points instead of failing the session', () {
      final payload = validPayload()
        ..['points'] = [
          {'t': '2026-06-03T09:00:00.000Z', 'lat': 41.0, 'lon': -8.0, 'seg': 0},
          {'lat': 41.0},
          {'t': '2026-06-03T09:00:05.000Z', 'lat': 999.0, 'lon': -8.0},
          'not-a-map',
        ];

      final handoff = WatchSessionHandoff.fromJson(payload);

      expect(handoff.points, hasLength(1));
      expect(handoff.droppedPointCount, 3);
    });

    test('reads a version 1 payload without heart rate or distance', () {
      final handoff = WatchSessionHandoff.fromJson(
        validPayload()..['version'] = 1,
      );

      expect(handoff.heartRate, isEmpty);
      expect(handoff.pauses, isNull);
      expect(handoff.distanceMeters, isNull);
      expect(handoff.toJson()['heartRate'], isEmpty);
      expect(handoff.toJson(), isNot(contains('pauses')));
      expect(handoff.toJson(), isNot(contains('distanceMeters')));
    });

    test('reads the heart-rate readings and the distance', () {
      final handoff = WatchSessionHandoff.fromJson(
        validPayload()
          ..['distanceMeters'] = 52.3
          ..['heartRate'] = [
            {'t': '2026-06-03T09:00:05.000Z', 'bpm': 98},
          ],
      );

      expect(handoff.distanceMeters, 52.3);
      expect(handoff.heartRate.single.bpm, 98);
      expect(handoff.heartRate.single.time, DateTime.utc(2026, 6, 3, 9, 0, 5));
    });

    test('reads the pauses in time order', () {
      final handoff = WatchSessionHandoff.fromJson(
        validPayload()
          ..['pauses'] = [
            {
              'start': '2026-06-03T09:10:00.000Z',
              'end': '2026-06-03T09:11:00.000Z',
            },
            {
              'start': '2026-06-03T09:05:00.000Z',
              'end': '2026-06-03T09:06:00.000Z',
            },
          ],
      );

      expect(handoff.pauses!.map((pause) => pause.start), [
        DateTime.utc(2026, 6, 3, 9, 5),
        DateTime.utc(2026, 6, 3, 9, 10),
      ]);
      expect(handoff.pauses!.first.end, DateTime.utc(2026, 6, 3, 9, 6));
      expect(handoff.toJson()['pauses'], [
        {
          'start': '2026-06-03T09:05:00.000Z',
          'end': '2026-06-03T09:06:00.000Z',
        },
        {
          'start': '2026-06-03T09:10:00.000Z',
          'end': '2026-06-03T09:11:00.000Z',
        },
      ]);
    });

    test('skips malformed pauses without failing the session', () {
      final handoff = WatchSessionHandoff.fromJson(
        validPayload()
          ..['pauses'] = [
            {
              'start': '2026-06-03T09:05:00.000Z',
              'end': '2026-06-03T09:06:00.000Z',
            },
            {'start': '2026-06-03T09:07:00.000Z'},
            {'start': 'soon', 'end': '2026-06-03T09:08:00.000Z'},
            {
              'start': '2026-06-03T09:09:00.000Z',
              'end': '2026-06-03T09:08:00.000Z',
            },
            'not-a-map',
          ],
      );

      expect(handoff.pauses, hasLength(1));
      expect(handoff.droppedPointCount, 0);
    });

    test('takes pauses that are not a list as absent', () {
      final handoff = WatchSessionHandoff.fromJson(
        validPayload()..['pauses'] = 'none',
      );

      expect(handoff.pauses, isNull);
    });

    test('takes a distance that is not above zero as absent', () {
      for (final distance in <Object?>[0, -3.5, 'far', null]) {
        final handoff = WatchSessionHandoff.fromJson(
          validPayload()..['distanceMeters'] = distance,
        );

        expect(handoff.distanceMeters, isNull, reason: '$distance');
      }
    });

    test('skips malformed readings without dropping the session', () {
      final handoff = WatchSessionHandoff.fromJson(
        validPayload()
          ..['heartRate'] = [
            {'t': '2026-06-03T09:00:05.000Z', 'bpm': 98},
            {'bpm': 99},
            {'t': '2026-06-03T09:00:06.000Z', 'bpm': 'fast'},
            {'t': '2026-06-03T09:00:07.000Z', 'bpm': 0},
            'not-a-map',
          ],
      );

      expect(handoff.heartRate, hasLength(1));
      // A reading is optional data: only points count as dropped.
      expect(handoff.droppedPointCount, 0);
    });

    test('reports no dropped points for a clean payload', () {
      expect(WatchSessionHandoff.fromJson(validPayload()).droppedPointCount, 0);
    });

    test('derives completion from the session status', () {
      final payload = validPayload();
      (payload['session']! as Map<String, Object?>)['status'] = 'recording';

      expect(WatchSessionHandoff.fromJson(payload).isComplete, isFalse);
    });

    test('reads the optional health workout id', () {
      final withId = validPayload()..['healthWorkoutId'] = 'hk-1';
      final blank = validPayload()..['healthWorkoutId'] = '';

      expect(WatchSessionHandoff.fromJson(withId).healthWorkoutId, 'hk-1');
      expect(WatchSessionHandoff.fromJson(blank).healthWorkoutId, isNull);
      expect(
        WatchSessionHandoff.fromJson(validPayload()).healthWorkoutId,
        isNull,
      );
    });
  });

  test('toJson round-trips through fromJson', () {
    final original = WatchSessionHandoff.fromJson(
      validPayload()..['healthWorkoutId'] = 'hk-1',
    );

    final restored = WatchSessionHandoff.fromJson(original.toJson());

    expect(restored.source, original.source);
    expect(restored.sessionId, original.sessionId);
    expect(restored.isComplete, original.isComplete);
    expect(restored.points, hasLength(original.points.length));
    expect(restored.healthWorkoutId, 'hk-1');
  });
}
