import 'dart:convert';
import 'dart:io';

import 'package:endurain/features/activity/models/active_activity_session.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/audio_announcement_config.dart';
import 'package:endurain/features/activity/models/recorded_activity_point.dart';
import 'package:endurain/features/activity/models/recorded_sensor_sample.dart';
import 'package:endurain/features/activity/models/split_interval.dart';
import 'package:endurain/features/activity/services/activity_location_recorder.dart';
import 'package:endurain/features/activity/services/movement_auto_pause_config.dart';
import 'package:endurain/features/activity/services/native_activity_recorder_channel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NativeActivityRecorderChannel', () {
    const codec = StandardMethodCodec();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const methodChannel = MethodChannel(
      NativeActivityRecorderChannelContract.methodChannelName,
    );

    late List<MethodCall> calls;
    late NativeActivityRecorderChannel channel;

    setUp(() {
      calls = [];
      messenger.setMockMethodCallHandler(methodChannel, (call) async {
        calls.add(call);
        switch (call.method) {
          case NativeActivityRecorderChannelContract.drain:
            return <Object?>[
              {
                't': '2026-06-03T09:00:00.000Z',
                'lat': 41.0,
                'lon': -8.0,
                'seg': 0,
              },
            ];
          case NativeActivityRecorderChannelContract.recover:
            return <Object?, Object?>{
              'localSessionId': 'session_1',
              'activityType': 'run',
              'status': 'paused',
              'startedAt': '2026-06-03T09:00:00.000Z',
            };
          default:
            return null;
        }
      });
      channel = NativeActivityRecorderChannel();
    });

    tearDown(() {
      messenger.setMockMethodCallHandler(methodChannel, null);
    });

    test('sends versioned start arguments', () async {
      await channel.start(
        ActivityRecorderStartRequest(
          localSessionId: 'session_1',
          activityType: ActivityType.run,
          startedAt: DateTime.utc(2026, 6, 3, 9),
        ),
      );

      final call = calls.single;
      expect(call.method, NativeActivityRecorderChannelContract.start);
      final args = call.arguments as Map;
      expect(
        args['version'],
        NativeActivityRecorderChannelContract.payloadVersion,
      );
      expect(args['localSessionId'], 'session_1');
      expect(args['activityType'], 'run');
    });

    test('includes the heart-rate device id when provided', () async {
      await channel.start(
        ActivityRecorderStartRequest(
          localSessionId: 'session_1',
          activityType: ActivityType.run,
          startedAt: DateTime.utc(2026, 6, 3, 9),
          heartRateDeviceId: 'AA:BB:CC:DD',
        ),
      );

      final args = calls.single.arguments as Map;
      expect(args['hrDeviceId'], 'AA:BB:CC:DD');
    });

    test('omits the heart-rate device id when absent', () async {
      await channel.start(
        ActivityRecorderStartRequest(
          localSessionId: 'session_1',
          activityType: ActivityType.run,
          startedAt: DateTime.utc(2026, 6, 3, 9),
        ),
      );

      final args = calls.single.arguments as Map;
      expect(args.containsKey('hrDeviceId'), isFalse);
    });

    test('includes the power and cadence device ids when provided', () async {
      await channel.start(
        ActivityRecorderStartRequest(
          localSessionId: 'session_1',
          activityType: ActivityType.ride,
          startedAt: DateTime.utc(2026, 6, 3, 9),
          powerDeviceId: 'PW:11:22:33',
          cadenceDeviceId: 'CA:44:55:66',
        ),
      );

      final args = calls.single.arguments as Map;
      expect(args['powerDeviceId'], 'PW:11:22:33');
      expect(args['cadenceDeviceId'], 'CA:44:55:66');
    });

    test('omits the power and cadence device ids when absent', () async {
      await channel.start(
        ActivityRecorderStartRequest(
          localSessionId: 'session_1',
          activityType: ActivityType.ride,
          startedAt: DateTime.utc(2026, 6, 3, 9),
        ),
      );

      final args = calls.single.arguments as Map;
      expect(args.containsKey('powerDeviceId'), isFalse);
      expect(args.containsKey('cadenceDeviceId'), isFalse);
    });

    test('sends the auto-pause configuration', () async {
      await channel.start(
        ActivityRecorderStartRequest(
          localSessionId: 'session_1',
          activityType: ActivityType.run,
          startedAt: DateTime.utc(2026, 6, 3, 9),
          autoPauseConfig: const MovementAutoPauseConfig(
            enabled: true,
            pauseDelay: Duration(seconds: 20),
          ),
        ),
      );

      final args = calls.single.arguments as Map;
      expect(args['autoPauseEnabled'], isTrue);
      expect(args['autoPauseDelaySeconds'], 20);
    });

    test('sends a changed auto-pause configuration', () async {
      await channel.updateAutoPause(
        const MovementAutoPauseConfig(
          enabled: true,
          pauseDelay: Duration(seconds: 20),
        ),
      );

      expect(calls.single.method, 'updateAutoPause');
      expect(calls.single.arguments, {
        'version': NativeActivityRecorderChannelContract.payloadVersion,
        'autoPauseEnabled': true,
        'autoPauseDelaySeconds': 20,
      });
    });

    test('says whether to read heart rate from Apple Health', () async {
      for (final enabled in [true, false]) {
        await channel.start(
          ActivityRecorderStartRequest(
            localSessionId: 'session_1',
            activityType: ActivityType.run,
            startedAt: DateTime.utc(2026, 6, 3, 9),
            healthHeartRateEnabled: enabled,
          ),
        );

        final args = calls.last.arguments as Map;
        expect(args['healthHeartRateEnabled'], enabled);
      }
    });

    test('defaults to a disabled auto-pause configuration', () async {
      await channel.start(
        ActivityRecorderStartRequest(
          localSessionId: 'session_1',
          activityType: ActivityType.run,
          startedAt: DateTime.utc(2026, 6, 3, 9),
        ),
      );

      final args = calls.single.arguments as Map;
      expect(args['autoPauseEnabled'], isFalse);
      expect(args['autoPauseDelaySeconds'], 5);
    });

    test('includes the audio announcement config when provided', () async {
      const config = AudioAnnouncementConfig(
        maxSpeedMetersPerSecond: 12,
        enabled: true,
        duckOtherAudio: true,
        intervalUnit: SplitIntervalUnit.distance,
        distanceIntervalMeters: 1000,
        timeIntervalSeconds: 300,
        useImperialUnits: false,
        metric: AudioAnnouncementMetric.pace,
        languageTag: 'en-US',
        distanceUnitTemplate: '{value} km',
        metricUnitTemplate: '{value} per kilometer',
        metricLabel: 'Pace',
        messageTemplate:
            'Distance {distance}. Time {duration}. '
            'Lap {lapMetric}. Overall {overallMetric}.',
        autoPausedMessage: 'Recording paused',
        autoResumedMessage: 'Recording resumed',
        noPaceMessage: 'No pace',
      );
      await channel.start(
        ActivityRecorderStartRequest(
          localSessionId: 'session_1',
          activityType: ActivityType.run,
          startedAt: DateTime.utc(2026, 6, 3, 9),
          audioAnnouncementConfig: config,
        ),
      );

      final args = calls.single.arguments as Map;
      final sent = args['audioAnnouncements'] as Map;
      expect(sent['enabled'], isTrue);
      expect(sent['intervalUnit'], 'distance');
      expect(sent['distanceIntervalMeters'], 1000);
      expect(sent['metric'], 'pace');
      expect(sent['metricLabel'], 'Pace');
      expect(sent['languageTag'], 'en-US');
      expect(sent['autoPausedMessage'], 'Recording paused');
      expect(sent['autoResumedMessage'], 'Recording resumed');
      expect(sent['noPaceMessage'], 'No pace');
      expect(sent['maxSpeedMetersPerSecond'], 12);
    });

    test('omits the audio announcement config when absent', () async {
      await channel.start(
        ActivityRecorderStartRequest(
          localSessionId: 'session_1',
          activityType: ActivityType.run,
          startedAt: DateTime.utc(2026, 6, 3, 9),
        ),
      );

      final args = calls.single.arguments as Map;
      expect(args.containsKey('audioAnnouncements'), isFalse);
    });

    test('invokes the expected command methods', () async {
      await channel.pause();
      await channel.resume();
      await channel.stop();
      await channel.discard();

      expect(calls.map((call) => call.method), [
        NativeActivityRecorderChannelContract.pause,
        NativeActivityRecorderChannelContract.resume,
        NativeActivityRecorderChannelContract.stop,
        NativeActivityRecorderChannelContract.discard,
      ]);
    });

    test('returns the session a stop completed, with its pauses', () async {
      messenger.setMockMethodCallHandler(methodChannel, (call) async {
        expect(call.method, 'stop');
        return {
          'schemaVersion': 5,
          'localSessionId': 'session_1',
          'activityType': 'run',
          'status': 'completed',
          'startedAt': '2026-06-03T09:00:00.000Z',
          'endedAt': '2026-06-03T10:00:00.000Z',
          'pauses': [
            {
              'start': '2026-06-03T09:10:00.000Z',
              'end': '2026-06-03T09:12:00.000Z',
            },
          ],
        };
      });

      final session = await channel.stop();

      expect(session?.status, ActiveActivityStatus.completed);
      expect(session?.pauses, [
        (
          start: DateTime.utc(2026, 6, 3, 9, 10),
          end: DateTime.utc(2026, 6, 3, 9, 12),
        ),
      ]);
    });

    test('parses drained points', () async {
      final points = await channel.drain(limit: 1000);

      expect(points, hasLength(1));
      expect(points.single.latitude, 41.0);
      expect(points.single.longitude, -8.0);
    });

    test('persists versioned sensor samples for the active session', () async {
      for (final kind in RecordedSensorKind.values) {
        final sample = RecordedSensorSample(
          kind: kind,
          timestamp: DateTime.utc(2026, 9, 11, 10),
          value: 142,
        );
        await channel.appendSensorSample(
          localSessionId: 'session_1',
          sample: sample,
        );
        final call = calls.last;
        expect(call.method, 'appendSensorSample');
        expect(call.arguments, {
          'version': NativeActivityRecorderChannelContract.payloadVersion,
          'localSessionId': 'session_1',
          'sample': {
            'schemaVersion': 1,
            'kind': kind.name,
            't': '2026-09-11T10:00:00.000Z',
            'value': 142,
          },
        });
      }
    });

    test('restores timestamped sensor samples without dropping zero', () async {
      messenger.setMockMethodCallHandler(methodChannel, (call) async {
        expect(call.method, 'drainSensorSamples');
        expect(call.arguments, {'localSessionId': 'session_1'});
        return [
          for (final kind in RecordedSensorKind.values)
            {
              'schemaVersion': 1,
              'kind': kind.name,
              't': '2026-09-11T10:00:00.000Z',
              'value': 0,
            },
        ];
      });
      final samples = await channel.drainSensorSamples(
        localSessionId: 'session_1',
      );
      expect(samples.map((sample) => sample.kind), RecordedSensorKind.values);
      expect(samples.map((sample) => sample.value), everyElement(0));
      expect(
        samples.map((sample) => sample.timestamp),
        everyElement(DateTime.utc(2026, 9, 11, 10)),
      );
    });

    test('propagates sensor persistence failures', () async {
      messenger.setMockMethodCallHandler(methodChannel, (call) async {
        throw PlatformException(code: 'store_write_failed');
      });
      await expectLater(
        channel.appendSensorSample(
          localSessionId: 'session_1',
          sample: RecordedSensorSample(
            kind: RecordedSensorKind.heartRate,
            timestamp: DateTime.utc(2026, 9, 11, 10),
            value: 142,
          ),
        ),
        throwsA(isA<PlatformException>()),
      );
    });

    test('rejects missing or malformed sensor drains', () async {
      for (final payload in [
        null,
        [null],
        [<String, Object?>{}],
      ]) {
        messenger.setMockMethodCallHandler(methodChannel, (_) async => payload);
        await expectLater(
          channel.drainSensorSamples(localSessionId: 'session_1'),
          throwsFormatException,
        );
      }
    });

    test('validates the durable sensor schema', () {
      final sample = RecordedSensorSample(
        kind: RecordedSensorKind.power,
        timestamp: DateTime.utc(2026, 9, 11, 10),
        value: 0,
      );
      expect(RecordedSensorSample.fromJson(sample.toJson()).value, 0);
      for (final invalid in [-1, true, 1.5, '142']) {
        expect(
          () => RecordedSensorSample.fromJson({
            ...sample.toJson(),
            'value': invalid,
          }),
          throwsFormatException,
        );
      }
      for (final invalid in [
        {'schemaVersion': 2},
        {'kind': 'unknown'},
        {'t': 'invalid'},
      ]) {
        expect(
          () => RecordedSensorSample.fromJson({...sample.toJson(), ...invalid}),
          throwsFormatException,
        );
      }
    });

    test('parses a recovered session', () async {
      final session = await channel.recoverActiveSession();

      expect(session, isNotNull);
      expect(session!.localSessionId, 'session_1');
      expect(session.activityType, ActivityType.run);
    });

    test('parses point batch events from the event channel', () async {
      final received = <ActivityRecorderEvent>[];
      final subscription = channel.events.listen(received.add);
      addTearDown(subscription.cancel);
      await pumpEventQueue();

      await _sendEvent(codec, {
        NativeActivityRecorderChannelContract.eventType:
            NativeActivityRecorderChannelContract.eventPointBatchAvailable,
        NativeActivityRecorderChannelContract.eventLocalSessionId: 'session_1',
        NativeActivityRecorderChannelContract.eventPointOffset: 12,
        NativeActivityRecorderChannelContract.eventPoints: <Object?>[
          {'t': '2026-06-03T09:00:01.000Z', 'lat': 41.1, 'lon': -8.6, 'seg': 0},
        ],
      });
      await pumpEventQueue();

      expect(received, hasLength(1));
      expect(
        received.single.type,
        ActivityRecorderEventType.pointBatchAvailable,
      );
      expect(received.single.points.single.latitude, 41.1);
      expect(received.single.localSessionId, 'session_1');
      expect(received.single.pointOffset, 12);
    });

    test('parses sensor reading events and drops malformed ones', () async {
      final received = <ActivityRecorderEvent>[];
      final subscription = channel.events.listen(received.add);
      addTearDown(subscription.cancel);
      await pumpEventQueue();

      // As ActivityRecorderCoordinator.kt and .swift send it.
      const sample = {
        'schemaVersion': 1,
        'kind': 'heartRate',
        't': '2026-06-03T09:00:01.000Z',
        'value': 142,
      };
      for (final payload in [
        {'localSessionId': 'session_1', 'sample': sample},
        {'sample': sample},
        {'localSessionId': 'session_1'},
        {
          'localSessionId': 'session_1',
          'sample': {...sample, 'kind': 'unknown'},
        },
      ]) {
        await _sendEvent(codec, {'type': 'sensorReading', ...payload});
      }
      await pumpEventQueue();

      final event = received.single;
      expect(event.type, ActivityRecorderEventType.sensorReading);
      expect(event.localSessionId, 'session_1');
      expect(event.sample!.kind, RecordedSensorKind.heartRate);
      expect(event.sample!.value, 142);
      expect(event.sample!.timestamp, DateTime.utc(2026, 6, 3, 9, 0, 1));
    });

    test('reads the sensor reading event of the channel contract', () async {
      final contract = jsonDecode(
        File('test/fixtures/recorder_channel_contract.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final payload = contract['sensorReadingEvent'] as Map<String, dynamic>;
      final received = <ActivityRecorderEvent>[];
      final subscription = channel.events.listen(received.add);
      addTearDown(subscription.cancel);
      await pumpEventQueue();

      await _sendEvent(codec, payload);
      await pumpEventQueue();

      final event = received.single;
      expect(event.type, ActivityRecorderEventType.sensorReading);
      expect(event.localSessionId, payload['localSessionId']);
      expect(event.sample!.toJson(), payload['sample']);
    });

    test('a skipped malformed point keeps the stored entry count', () async {
      final received = <ActivityRecorderEvent>[];
      final subscription = channel.events.listen(received.add);
      addTearDown(subscription.cancel);
      await pumpEventQueue();

      await _sendEvent(codec, {
        NativeActivityRecorderChannelContract.eventType:
            NativeActivityRecorderChannelContract.eventPointBatchAvailable,
        NativeActivityRecorderChannelContract.eventLocalSessionId: 'session_1',
        NativeActivityRecorderChannelContract.eventPointOffset: 0,
        NativeActivityRecorderChannelContract.eventPoints: <Object?>[
          {'t': '2026-06-03T09:00:01.000Z', 'lat': 41.1, 'lon': -8.6, 'seg': 0},
          {'t': 'invalid'},
          'not a map',
        ],
      });
      await pumpEventQueue();

      final points = received.single.points;
      expect(points, hasLength(1));
      expect(RecordedActivityPointBatch.sourceCountOf(points), 3);
    });

    test('a parsed point keeps its index among the stored entries', () async {
      final received = <ActivityRecorderEvent>[];
      final subscription = channel.events.listen(received.add);
      addTearDown(subscription.cancel);
      await pumpEventQueue();

      await _sendEvent(codec, {
        NativeActivityRecorderChannelContract.eventType:
            NativeActivityRecorderChannelContract.eventPointBatchAvailable,
        NativeActivityRecorderChannelContract.eventLocalSessionId: 'session_1',
        NativeActivityRecorderChannelContract.eventPointOffset: 0,
        NativeActivityRecorderChannelContract.eventPoints: <Object?>[
          {'t': 'invalid'},
          {'t': '2026-06-03T09:00:01.000Z', 'lat': 41.1, 'lon': -8.6, 'seg': 0},
          'not a map',
          {'t': '2026-06-03T09:00:02.000Z', 'lat': 41.2, 'lon': -8.7, 'seg': 0},
        ],
      });
      await pumpEventQueue();

      final points = received.single.points;
      expect(points.map((point) => point.latitude), [41.1, 41.2]);
      expect(RecordedActivityPointBatch.sourceCountOf(points), 4);
      expect(RecordedActivityPointBatch.sourceIndicesOf(points), [1, 3]);
    });

    test('a plain list maps each point to its own position', () {
      final points = [
        RecordedActivityPoint(
          timestamp: DateTime.utc(2026, 6, 3, 9),
          latitude: 41.1,
          longitude: -8.6,
          segmentIndex: 0,
        ),
        RecordedActivityPoint(
          timestamp: DateTime.utc(2026, 6, 3, 9, 0, 1),
          latitude: 41.2,
          longitude: -8.7,
          segmentIndex: 0,
        ),
      ];

      expect(RecordedActivityPointBatch.sourceIndicesOf(points), [0, 1]);
      expect(RecordedActivityPointBatch(points, sourceCount: 2).sourceIndices, [
        0,
        1,
      ]);
    });

    test('drains a versioned page from an offset', () async {
      await channel.drain(sinceOffset: 2000, limit: 1000);

      final call = calls.single;
      expect(call.method, NativeActivityRecorderChannelContract.drain);
      expect(call.arguments, {
        'version': NativeActivityRecorderChannelContract.payloadVersion,
        'sinceOffset': 2000,
        'limit': 1000,
      });
    });

    test('drain keeps the stored entry count', () async {
      final points = await channel.drain(limit: 1000);

      expect(points, hasLength(1));
      expect(RecordedActivityPointBatch.sourceCountOf(points), 1);
    });

    test('parses failure events with a typed reason', () async {
      final received = <ActivityRecorderEvent>[];
      final subscription = channel.events.listen(received.add);
      addTearDown(subscription.cancel);
      await pumpEventQueue();

      await _sendEvent(codec, {
        NativeActivityRecorderChannelContract.eventType:
            NativeActivityRecorderChannelContract.eventFailed,
        NativeActivityRecorderChannelContract.eventReason: 'permissionLost',
      });
      await pumpEventQueue();

      expect(received.single.type, ActivityRecorderEventType.failed);
      expect(
        received.single.failureReason,
        ActivityRecorderFailureReason.permissionLost,
      );
    });
  });
}

Future<void> _sendEvent(StandardMethodCodec codec, Object? payload) async {
  ServicesBinding.instance.channelBuffers.push(
    NativeActivityRecorderChannelContract.eventChannelName,
    codec.encodeSuccessEnvelope(payload),
    (_) {},
  );
}
