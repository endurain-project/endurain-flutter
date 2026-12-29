import 'dart:convert';
import 'dart:io';

import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/features/watch/models/watch_settings.dart';
import 'package:endurain/features/watch/models/watch_transport_event.dart';
import 'package:endurain/features/watch/services/watch_transport_channel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const methodChannel = MethodChannel(
    WatchTransportChannelContract.methodChannelName,
  );
  const eventChannel = EventChannel(
    WatchTransportChannelContract.eventChannelName,
  );

  Map<String, Object?> handoffPayload(String sessionId) => {
    'version': WatchTransportChannelContract.payloadVersion,
    'source': 'wearOs',
    'session': {
      'localSessionId': sessionId,
      'activityType': 'run',
      'status': 'completed',
      'startedAt': '2026-06-03T09:00:00.000Z',
    },
    'points': [
      {'t': '2026-06-03T09:00:00.000Z', 'lat': 41.0, 'lon': -8.0, 'seg': 0},
    ],
  };

  tearDown(() {
    messenger.setMockMethodCallHandler(methodChannel, null);
  });

  group('MethodChannelWatchTransport', () {
    test('lists the files of the waiting handoffs', () async {
      messenger.setMockMethodCallHandler(methodChannel, (call) async {
        expect(call.method, WatchTransportChannelContract.pendingHandoffs);
        expect(call.arguments, {
          WatchTransportChannelContract.argVersion:
              WatchTransportChannelContract.payloadVersion,
        });
        return ['/inbox/1.json', '/inbox/2.json'];
      });

      expect(await MethodChannelWatchTransport().pendingHandoffs(), [
        '/inbox/1.json',
        '/inbox/2.json',
      ]);
    });

    group('reading a handoff file', () {
      late Directory inbox;

      setUp(
        () => inbox = Directory.systemTemp.createTempSync('watch_transport'),
      );
      tearDown(() => inbox.deleteSync(recursive: true));

      String file(String text) =>
          (File('${inbox.path}/handoff.json')..writeAsStringSync(text)).path;

      test('returns its session', () async {
        final handoff = await MethodChannelWatchTransport().readHandoff(
          file(jsonEncode(handoffPayload('session_1'))),
        );

        expect(handoff!.sessionId, 'session_1');
        expect(handoff.points, hasLength(1));
      });

      for (final (name, text) in [
        ('from a newer watch app', '{"version": 999, "source": "wearOs"}'),
        ('that is not JSON', '{broken'),
        ('that is not an object', '[]'),
      ]) {
        test('returns none for one $name, and keeps it', () async {
          final path = file(text);

          expect(await MethodChannelWatchTransport().readHandoff(path), isNull);
          expect(File(path).existsSync(), isTrue);
        });
      }

      test('reports a file that cannot be read', () async {
        await expectLater(
          MethodChannelWatchTransport().readHandoff('${inbox.path}/gone.json'),
          throwsA(isA<FileSystemException>()),
        );
      });
    });

    test('sends the auto-pause settings, units, splits and favorites to the '
        'watch', () async {
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(methodChannel, (call) async {
        calls.add(call);
        return null;
      });

      await MethodChannelWatchTransport().publishSettings(
        const WatchSettings(
          autoPauseEnabled: true,
          autoPauseDelaySeconds: 15,
          measurementSystem: MeasurementSystem.imperial,
          splitIntervals: {
            'run': {'unit': 'time', 'distanceMeters': 1000, 'timeSeconds': 600},
          },
          favoriteActivityTypes: ['hike', 'run', 'sailing', 'mtb_ride'],
          account: null,
        ),
      );

      expect(
        calls.single.method,
        WatchTransportChannelContract.publishSettings,
      );
      final arguments = calls.single.arguments as Map<Object?, Object?>;
      expect(
        arguments[WatchTransportChannelContract.argAutoPauseEnabled],
        true,
      );
      expect(
        arguments[WatchTransportChannelContract.argAutoPauseDelaySeconds],
        15,
      );
      expect(
        arguments[WatchTransportChannelContract.argMeasurementSystem],
        'imperial',
      );
      expect(
        jsonDecode(
          arguments[WatchTransportChannelContract.argSplitIntervals]! as String,
        ),
        {
          'run': {'unit': 'time', 'distanceMeters': 1000, 'timeSeconds': 600},
        },
      );
      expect(
        arguments[WatchTransportChannelContract.argFavoriteActivityTypes],
        '["hike","run","sailing","mtb_ride"]',
      );
      expect(
        arguments[WatchTransportChannelContract.argVersion],
        WatchTransportChannelContract.payloadVersion,
      );
    });

    for (final (name, account, origin, profileId) in [
      (
        'signed in',
        const ConnectionProfile(
          id: 'https://a.test#me',
          origin: 'https://a.test',
          kind: ConnectionKind.selfHosted,
        ),
        'https://a.test',
        'https://a.test#me',
      ),
      ('signed out', null, null, null),
    ]) {
      test('sends the account a watch workout belongs to: $name', () async {
        final calls = <MethodCall>[];
        messenger.setMockMethodCallHandler(methodChannel, (call) async {
          calls.add(call);
          return null;
        });

        await MethodChannelWatchTransport().publishSettings(
          WatchSettings(
            autoPauseEnabled: false,
            autoPauseDelaySeconds: 5,
            measurementSystem: MeasurementSystem.metric,
            splitIntervals: const {},
            favoriteActivityTypes: const ['run', 'ride', 'walk', 'hike'],
            account: account,
          ),
        );

        final arguments = calls.single.arguments as Map<Object?, Object?>;
        expect(
          arguments[WatchTransportChannelContract.argConnectionOrigin],
          origin,
        );
        expect(
          arguments[WatchTransportChannelContract.argConnectionProfileId],
          profileId,
        );
      });
    }

    test(
      'publishing settings is a no-op without the native transport',
      () async {
        await MethodChannelWatchTransport().publishSettings(
          const WatchSettings(
            autoPauseEnabled: false,
            autoPauseDelaySeconds: 5,
            measurementSystem: MeasurementSystem.metric,
            splitIntervals: {},
            favoriteActivityTypes: ['run', 'ride', 'walk', 'hike'],
            account: null,
          ),
        );
      },
    );

    test('sends the session id when acknowledging', () async {
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(methodChannel, (call) async {
        calls.add(call);
        return null;
      });

      await MethodChannelWatchTransport().acknowledgeHandoff('session_1');

      expect(
        calls.single.method,
        WatchTransportChannelContract.acknowledgeHandoff,
      );
      final arguments = calls.single.arguments as Map<Object?, Object?>;
      final sessionId = arguments[WatchTransportChannelContract.argSessionId];
      expect(sessionId, 'session_1');
      expect(
        arguments[WatchTransportChannelContract.argVersion],
        WatchTransportChannelContract.payloadVersion,
      );
    });

    test('discards the inbox natively and reports a failure', () async {
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(methodChannel, (call) async {
        calls.add(call);
        return null;
      });
      final transport = MethodChannelWatchTransport();

      await transport.discardHandoffs();

      expect(
        calls.single.method,
        WatchTransportChannelContract.discardHandoffs,
      );
      expect(calls.single.arguments, {
        WatchTransportChannelContract.argVersion:
            WatchTransportChannelContract.payloadVersion,
      });

      messenger.setMockMethodCallHandler(
        methodChannel,
        (_) async => throw PlatformException(
          code: WatchTransportChannelContract.errorStoreReadFailed,
        ),
      );
      await expectLater(
        transport.discardHandoffs(),
        throwsA(isA<PlatformException>()),
      );
    });

    test('does not activate the event stream when unsupported', () async {
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(methodChannel, (call) async {
        calls.add(call);
        return 'unsupported';
      });

      final transport = MethodChannelWatchTransport();

      expect(await transport.events.toList(), isEmpty);
      expect(calls.map((call) => call.method), [
        WatchTransportChannelContract.linkStatus,
      ]);
    });

    test('stays inert when the native transport is absent', () async {
      // No mock handler registered: every invocation raises
      // MissingPluginException, which the adapter must absorb.
      final transport = MethodChannelWatchTransport();

      expect(await transport.pendingHandoffs(), isEmpty);
      expect(await transport.events.toList(), isEmpty);
      await expectLater(transport.acknowledgeHandoff('session_1'), completes);
      await expectLater(transport.discardHandoffs(), completes);
    });

    test('keeps the push stream alive after a probe failure', () async {
      messenger.setMockMethodCallHandler(methodChannel, (call) async {
        throw PlatformException(
          code: WatchTransportChannelContract.errorStoreReadFailed,
        );
      });
      messenger.setMockStreamHandler(
        eventChannel,
        MockStreamHandler.inline(
          onListen: (arguments, sink) {
            sink.success({
              WatchTransportChannelContract.eventType:
                  WatchTransportChannelContract.eventHandoffAvailable,
            });
            sink.endOfStream();
          },
        ),
      );
      addTearDown(() => messenger.setMockStreamHandler(eventChannel, null));

      final transport = MethodChannelWatchTransport();
      final events = await transport.events.toList();

      expect(events.map((event) => event.type), [
        WatchTransportEventType.handoffAvailable,
      ]);
    });

    test('cancels the native subscription on dispose', () async {
      var cancelled = false;
      messenger.setMockMethodCallHandler(
        methodChannel,
        (call) async => 'connected',
      );
      messenger.setMockStreamHandler(
        eventChannel,
        MockStreamHandler.inline(
          onListen: (arguments, sink) {},
          onCancel: (arguments) {
            cancelled = true;
          },
        ),
      );
      addTearDown(() => messenger.setMockStreamHandler(eventChannel, null));

      final transport = MethodChannelWatchTransport();
      final subscription = transport.events.listen((_) {});
      await pumpEventQueue();

      await transport.dispose();

      expect(cancelled, isTrue);
      await subscription.cancel();
    });

    test('does not re-activate the native stream after dispose', () async {
      var probes = 0;
      messenger.setMockMethodCallHandler(methodChannel, (call) async {
        probes++;
        return 'connected';
      });

      final transport = MethodChannelWatchTransport();
      await transport.dispose();

      final events = <WatchTransportEvent>[];
      var done = false;
      transport.events.listen(events.add, onDone: () => done = true);
      await pumpEventQueue();

      expect(probes, 0);
      expect(events, isEmpty);
      expect(done, isTrue);
    });
  });
}
