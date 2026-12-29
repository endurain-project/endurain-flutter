import 'dart:convert';
import 'dart:io';

import 'package:endurain/app.dart';
import 'package:endurain/app/app_services.dart';
import 'package:endurain/app/app_startup.dart';
import 'package:endurain/core/auth/auth_service.dart';
import 'package:endurain/core/services/app_preferences_store.dart';
import 'package:endurain/features/auth/controllers/auth_session_controller.dart';
import 'package:endurain/features/health/services/health_connect_access_channel.dart';
import 'package:endurain/features/watch/models/watch_session_handoff.dart';
import 'package:endurain/features/watch/services/watch_transport_channel.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// When the app asks for access to Health Connect on its own, through the
/// app's real wiring.
void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = binding.defaultBinaryMessenger;
  const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
  const database = MethodChannel('com.tekartik.sqflite');
  const healthPlugin = MethodChannel('flutter_health');
  const healthAccess = MethodChannel(
    HealthConnectAccessChannelContract.channelName,
  );
  const watch = MethodChannel(WatchTransportChannelContract.methodChannelName);

  // Native event streams the app opens, which stay silent here.
  const silent = [
    MethodChannel('endurain/health_background_sync'),
    MethodChannel(WatchTransportChannelContract.eventChannelName),
    MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
  ];

  late Directory directory;
  late List<String> handoffs;
  late int requests;

  setUpAll(
    () => directory = Directory.systemTemp.createTempSync('health_save_access'),
  );

  tearDownAll(() => directory.deleteSync(recursive: true));

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    handoffs = [];
    requests = 0;
    messenger
      ..setMockMethodCallHandler(pathProvider, (_) async => directory.path)
      ..setMockMethodCallHandler(
        database,
        (call) async => switch (call.method) {
          'getDatabasesPath' => directory.path,
          'openDatabase' || 'insert' => 1,
          // One save waits; every other table is empty.
          'query' => [
            if (_sqlOf(call).contains('FROM pending_saves'))
              {'activity_id': 'waiting', 'attempt_count': 0},
          ],
          _ => null,
        },
      )
      ..setMockMethodCallHandler(
        healthPlugin,
        // Health Connect's SDK_AVAILABLE.
        (call) async => call.method == 'getHealthConnectSdkStatus' ? 3 : null,
      )
      ..setMockMethodCallHandler(healthAccess, (call) async {
        if (call.method ==
            HealthConnectAccessChannelContract.requestPermissions) {
          requests++;
        }
        return {
          HealthConnectAccessChannelContract.keyRequested: <String>[],
          HealthConnectAccessChannelContract.keyGranted: <String>[],
        };
      })
      ..setMockMethodCallHandler(
        watch,
        (call) async => switch (call.method) {
          WatchTransportChannelContract.linkStatus => 'connected',
          WatchTransportChannelContract.pendingHandoffs => handoffs,
          _ => null,
        },
      );
    for (final channel in silent) {
      messenger.setMockMethodCallHandler(channel, (_) async => null);
    }
    // Every store shares the app's one preferences file.
    await AppPreferencesStore().delete(key: 'health_save_access_requested');
  });

  tearDown(() {
    for (final channel in [
      pathProvider,
      database,
      healthPlugin,
      healthAccess,
      watch,
      ...silent,
    ]) {
      messenger.setMockMethodCallHandler(channel, null);
    }
  });

  void putApp(AppLifecycleState state) =>
      binding.handleAppLifecycleStateChanged(state);

  Future<void> untilAsked() async {
    while (requests == 0) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  /// The inbox file of a Wear OS workout.
  String wearWorkout(String id) {
    final file = File('${directory.path}/$id.json')
      ..writeAsStringSync(
        jsonEncode({
          'version': WatchSessionHandoff.currentPayloadVersion,
          'source': 'wearOs',
          'session': {
            'localSessionId': id,
            'activityType': 'run',
            'status': 'completed',
            'startedAt': '2026-06-03T09:00:00.000Z',
            'endedAt': '2026-06-03T09:00:05.000Z',
          },
          'points': [
            {
              't': '2026-06-03T09:00:00.000Z',
              'lat': 41.0,
              'lon': -8.0,
              'seg': 0,
            },
            {
              't': '2026-06-03T09:00:05.000Z',
              'lat': 41.001,
              'lon': -8.0,
              'seg': 0,
            },
          ],
        }),
      );
    return file.path;
  }

  test('asks when a Wear OS workout arrives while the app is open', () async {
    putApp(AppLifecycleState.resumed);
    handoffs = [wearWorkout('open')];

    final summary = await AppServices().watch.companion.syncPendingSessions();

    expect(summary.ingested, 1);
    expect(requests, 1);
  });

  test('waits when a Wear OS workout arrives in the background', () async {
    putApp(AppLifecycleState.paused);
    handoffs = [wearWorkout('background')];
    final services = AppServices();

    final summary = await services.watch.companion.syncPendingSessions();

    expect(summary.ingested, 1);
    expect(requests, 0);

    putApp(AppLifecycleState.resumed);
    await services.health.saveQueue.drainAskingForAccess();

    expect(requests, 1);
  });

  test('asks at launch for a save that waits', () async {
    putApp(AppLifecycleState.resumed);

    AppStartup(AppServices()).startBackgroundWork();

    await untilAsked().timeout(const Duration(seconds: 10));
  });

  testWidgets('asks on return to the app for a save that waits', (
    tester,
  ) async {
    putApp(AppLifecycleState.resumed);
    final services = AppServices();
    final session = AuthSessionController(
      authService: AuthService(storage: services.infra.secureStorage),
    );
    addTearDown(session.dispose);

    // Real async throughout: the preferences and the save queue do file I/O.
    await tester.runAsync(() async {
      await tester.pumpWidget(
        App(services: services, sessionController: session),
      );
      putApp(AppLifecycleState.paused);
      expect(requests, 0);

      putApp(AppLifecycleState.resumed);
      await untilAsked().timeout(const Duration(seconds: 10));
    });
  });
}

String _sqlOf(MethodCall call) => (call.arguments as Map)['sql'] as String;
