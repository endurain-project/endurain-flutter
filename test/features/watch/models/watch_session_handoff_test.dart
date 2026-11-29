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
