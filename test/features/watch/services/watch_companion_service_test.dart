import 'dart:async';
import 'dart:io';

import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/watch/models/watch_link_status.dart';
import 'package:endurain/features/watch/models/watch_session_handoff.dart';
import 'package:endurain/features/watch/models/watch_settings.dart';
import 'package:endurain/features/watch/models/watch_transport_event.dart';
import 'package:endurain/features/watch/repositories/watch_ingestion_ledger.dart';
import 'package:endurain/features/watch/services/watch_companion_service.dart';
import 'package:endurain/features/watch/services/watch_session_ingestion_service.dart';
import 'package:endurain/features/watch/services/watch_transport_adapter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/recording_controller_factory.dart';
import '../../../helpers/recording_diagnostics.dart';
import '../../../helpers/sqlite_local_activity_repository.dart';

/// In-memory [WatchTransportAdapter] that records acknowledgements and lets a
/// test push transport events.
class FakeWatchTransport implements WatchTransportAdapter {
  FakeWatchTransport({
    this.handoffs = const [],
    this.status = WatchLinkStatus.connected,
    this.failDrain = false,
  });

  final controller = StreamController<WatchTransportEvent>.broadcast();
  List<WatchSessionHandoff> handoffs;
  WatchLinkStatus status;
  bool failDrain;

  final List<String> acknowledged = <String>[];
  final _firstAcknowledgement = Completer<void>();
  int drainCount = 0;
  bool disposed = false;

  /// When set, each drain waits on it before answering, so a test can make a
  /// request arrive while a drain is in flight.
  Completer<void>? drainGate;

  /// Completes once the first handoff is acknowledged, so a test can wait for
  /// a sync started by an event, whose ingestion does real file I/O.
  Future<void> get firstAcknowledgement => _firstAcknowledgement.future;

  @override
  Stream<WatchTransportEvent> get events => controller.stream;

  @override
  Future<List<String>> pendingHandoffs() async {
    drainCount++;
    final snapshot = [for (final handoff in handoffs) handoff.sessionId];
    final gate = drainGate;
    if (gate != null) {
      await gate.future;
    }
    if (failDrain) {
      throw StateError('drain failed');
    }
    return snapshot;
  }

  /// Sessions, by id, this app version cannot read.
  Set<String> unreadable = const {};

  /// Sessions, by id, whose file cannot be read.
  Set<String> failing = const {};

  /// The reads and acknowledgements, in order.
  final List<String> log = <String>[];

  @override
  Future<WatchSessionHandoff?> readHandoff(String path) async {
    log.add('read $path');
    if (failing.contains(path)) {
      throw FileSystemException('unreadable', path);
    }
    return unreadable.contains(path)
        ? null
        : handoffs.firstWhere((handoff) => handoff.sessionId == path);
  }

  final List<WatchSettings> publishedSettings = <WatchSettings>[];
  bool failPublish = false;

  @override
  Future<void> publishSettings(WatchSettings settings) async {
    if (failPublish) {
      throw StateError('publish failed');
    }
    publishedSettings.add(settings);
  }

  @override
  Future<void> acknowledgeHandoff(String sessionId) async {
    acknowledged.add(sessionId);
    log.add('acknowledge $sessionId');
    if (!_firstAcknowledgement.isCompleted) _firstAcknowledgement.complete();
  }

  bool failDiscard = false;

  @override
  Future<void> discardHandoffs() async {
    if (failDiscard) {
      throw StateError('discard failed');
    }
    handoffs = [];
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    await controller.close();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory supportDirectory;
  late LocalActivityRepository repository;
  late WatchSessionIngestionService ingestion;

  WatchSessionHandoff buildHandoff({
    String sessionId = 'watch_session_1',
    bool isComplete = true,
    List<Object?>? points,
  }) {
    return WatchSessionHandoff.fromJson({
      'version': WatchSessionHandoff.currentPayloadVersion,
      'source': 'wearOs',
      'session': {
        'localSessionId': sessionId,
        'activityType': 'run',
        'status': isComplete ? 'completed' : 'recording',
        'startedAt': '2026-06-03T09:00:00.000Z',
        'endedAt': '2026-06-03T09:00:05.000Z',
      },
      'points':
          points ??
          [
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
    });
  }

  const settings = WatchSettings(
    autoPauseEnabled: true,
    autoPauseDelaySeconds: 10,
    measurementSystem: MeasurementSystem.metric,
    splitIntervals: {},
    favoriteActivityTypes: ['run', 'ride', 'walk', 'hike'],
    account: null,
  );
  Future<WatchSettings> readSettings() async => settings;

  setUp(() async {
    supportDirectory = await Directory.systemTemp.createTemp('watch_companion');
    repository = createTestLocalActivityRepository(supportDirectory);
    ingestion = WatchSessionIngestionService(
      repository: repository,
      ledger: WatchIngestionLedger(preferences: FakePreferencesStore()),
      finalizer: createTestFinalizer(repository),
      watchSavesToHealth: false,
    );
  });

  tearDown(() async {
    if (supportDirectory.existsSync()) {
      await supportDirectory.delete(recursive: true);
    }
  });

  test('publishes the settings the watch apps follow', () async {
    final transport = FakeWatchTransport();
    final service = WatchCompanionService(
      transport: transport,
      ingestionService: ingestion,
      readSettings: readSettings,
    );

    await service.publishSettings();

    expect(transport.publishedSettings, [settings]);
    await service.dispose();
  });

  test('publishes the settings again when they change', () async {
    final transport = FakeWatchTransport();
    final changes = ChangeNotifier();
    final service = WatchCompanionService(
      transport: transport,
      ingestionService: ingestion,
      readSettings: readSettings,
      settingsChanges: changes,
    );

    changes.notifyListeners();
    await pumpEventQueue();

    expect(transport.publishedSettings, [settings]);
    await service.dispose();
    changes.notifyListeners();
    await pumpEventQueue();
    expect(transport.publishedSettings, [settings]);
  });

  test('publishes overlapping settings in call order', () async {
    // A sign-out read fast must not be overwritten by the slower read of the
    // account it replaced.
    const signedIn = WatchSettings(
      autoPauseEnabled: true,
      autoPauseDelaySeconds: 10,
      measurementSystem: MeasurementSystem.metric,
      splitIntervals: {},
      favoriteActivityTypes: ['run', 'ride', 'walk', 'hike'],
      account: ConnectionProfile(
        id: 'profile-1',
        origin: 'https://example.test',
        kind: ConnectionKind.selfHosted,
      ),
    );
    final firstRead = Completer<void>();
    var reads = 0;
    final transport = FakeWatchTransport();
    final service = WatchCompanionService(
      transport: transport,
      ingestionService: ingestion,
      readSettings: () async {
        if (++reads == 1) {
          await firstRead.future;
          return signedIn;
        }
        return settings;
      },
    );

    final first = service.publishSettings();
    final second = service.publishSettings();
    await pumpEventQueue();
    firstRead.complete();
    await Future.wait([first, second]);

    expect(transport.publishedSettings, [signedIn, settings]);
    await service.dispose();
  });

  test('a failed settings publish is recorded, not thrown', () async {
    final transport = FakeWatchTransport()..failPublish = true;
    final diagnostics = RecordingDiagnostics();
    final service = WatchCompanionService(
      transport: transport,
      ingestionService: ingestion,
      readSettings: readSettings,
      diagnostics: diagnostics,
    );

    await service.publishSettings();

    expect(diagnostics.events, [DiagnosticsEvents.watchSettingsFailed]);
    await service.dispose();
  });

  test('ingests pending sessions and acknowledges them', () async {
    final transport = FakeWatchTransport(handoffs: [buildHandoff()]);
    var uploadDrains = 0;
    final service = WatchCompanionService(
      transport: transport,
      ingestionService: ingestion,
      readSettings: readSettings,
      onActivitiesIngested: () async => uploadDrains++,
    );

    final summary = await service.syncPendingSessions();

    expect(summary.ingested, 1);
    expect(summary.failed, 0);
    expect(transport.acknowledged, ['watch_session_1']);
    expect(uploadDrains, 1);
    await service.dispose();
  });

  // A long workout takes tens of MB, so the waiting ones must not be held in
  // memory together.
  test('reads a session only once the one before it is stored', () async {
    final transport = FakeWatchTransport(
      handoffs: [
        buildHandoff(sessionId: 'first'),
        buildHandoff(sessionId: 'second'),
      ],
    );
    final service = WatchCompanionService(
      transport: transport,
      ingestionService: ingestion,
      readSettings: readSettings,
    );

    final summary = await service.syncPendingSessions();

    expect(summary.ingested, 2);
    expect(transport.log, [
      'read first',
      'acknowledge first',
      'read second',
      'acknowledge second',
    ]);
    await service.dispose();
  });

  test('a session it cannot read does not hold up the others', () async {
    final transport =
        FakeWatchTransport(
            handoffs: [
              buildHandoff(sessionId: 'newer app'),
              buildHandoff(sessionId: 'bad file'),
              buildHandoff(sessionId: 'good'),
            ],
          )
          ..unreadable = {'newer app'}
          ..failing = {'bad file'};
    final diagnostics = RecordingDiagnostics();
    final service = WatchCompanionService(
      transport: transport,
      ingestionService: ingestion,
      readSettings: readSettings,
      diagnostics: diagnostics,
    );

    final summary = await service.syncPendingSessions();

    expect(summary.deferred, 1);
    expect(summary.failed, 1);
    expect(summary.ingested, 1);
    // The other two stay queued for a later pass or app version.
    expect(transport.acknowledged, ['good']);
    expect(diagnostics.events, contains(DiagnosticsEvents.watchSyncFailed));
    await service.dispose();
  });

  test('does not acknowledge an incomplete session', () async {
    final transport = FakeWatchTransport(
      handoffs: [buildHandoff(isComplete: false)],
    );
    var uploadDrains = 0;
    final service = WatchCompanionService(
      transport: transport,
      ingestionService: ingestion,
      readSettings: readSettings,
      onActivitiesIngested: () async => uploadDrains++,
    );

    final summary = await service.syncPendingSessions();

    expect(summary.deferred, 1);
    expect(summary.ingested, 0);
    expect(transport.acknowledged, isEmpty);
    expect(uploadDrains, 0);
    await service.dispose();
  });

  test(
    'acknowledges a session without a route but not an unreadable one',
    () async {
      final transport = FakeWatchTransport(
        handoffs: [
          // Points this app version cannot read.
          buildHandoff(
            sessionId: 'unreadable',
            points: const [
              {'future_schema': true},
            ],
          ),
          // An indoor workout: duration but no route, stored as TCX.
          buildHandoff(sessionId: 'indoor', points: const []),
        ],
      );
      final service = WatchCompanionService(
        transport: transport,
        ingestionService: ingestion,
        readSettings: readSettings,
      );

      final summary = await service.syncPendingSessions();

      expect(summary.deferred, 1);
      expect(summary.ingested, 1);
      expect(summary.skipped, 0);
      expect(transport.acknowledged, ['indoor']);
      await service.dispose();
    },
  );

  test('records no breadcrumbs when nothing is pending', () async {
    final diagnostics = RecordingDiagnostics();
    final service = WatchCompanionService(
      transport: FakeWatchTransport(),
      ingestionService: ingestion,
      readSettings: readSettings,
      diagnostics: diagnostics,
    );

    await service.syncPendingSessions();

    expect(diagnostics.events, isEmpty);
    await service.dispose();
  });

  test('records sync breadcrumbs when sessions are pending', () async {
    final diagnostics = RecordingDiagnostics();
    final service = WatchCompanionService(
      transport: FakeWatchTransport(handoffs: [buildHandoff()]),
      ingestionService: ingestion,
      readSettings: readSettings,
      diagnostics: diagnostics,
    );

    await service.syncPendingSessions();

    expect(
      diagnostics.events,
      containsAllInOrder([
        DiagnosticsEvents.watchSyncStarted,
        DiagnosticsEvents.watchSyncFinished,
      ]),
    );
    await service.dispose();
  });

  test('re-delivery of an ingested session is a duplicate', () async {
    final transport = FakeWatchTransport(handoffs: [buildHandoff()]);
    final service = WatchCompanionService(
      transport: transport,
      ingestionService: ingestion,
      readSettings: readSettings,
    );

    await service.syncPendingSessions();
    final summary = await service.syncPendingSessions();

    expect(summary.ingested, 0);
    expect(summary.duplicates, 1);
    expect(transport.acknowledged, ['watch_session_1', 'watch_session_1']);
    await service.dispose();
  });

  test('an upload-queue failure does not escape the sync', () async {
    final transport = FakeWatchTransport(handoffs: [buildHandoff()]);
    final service = WatchCompanionService(
      transport: transport,
      ingestionService: ingestion,
      readSettings: readSettings,
      onActivitiesIngested: () async => throw StateError('upload failed'),
    );

    final summary = await service.syncPendingSessions();

    expect(summary.ingested, 1);
    expect(transport.acknowledged, ['watch_session_1']);
    await service.dispose();
  });

  test('a transport event error does not escape', () async {
    final transport = FakeWatchTransport();
    final service = WatchCompanionService(
      transport: transport,
      ingestionService: ingestion,
      readSettings: readSettings,
    );

    transport.controller.addError(StateError('native failure'));
    await pumpEventQueue();

    expect(transport.drainCount, 0);
    await service.dispose();
  });

  test('a transport failure leaves handoffs queued', () async {
    final transport = FakeWatchTransport(
      handoffs: [buildHandoff()],
      failDrain: true,
    );
    final service = WatchCompanionService(
      transport: transport,
      ingestionService: ingestion,
      readSettings: readSettings,
    );

    final summary = await service.syncPendingSessions();

    expect(summary.ingested, 0);
    expect(transport.acknowledged, isEmpty);
    await service.dispose();
  });

  test('concurrent syncs share one run with a single follow-up pass', () async {
    final transport = FakeWatchTransport(handoffs: [buildHandoff()]);
    final service = WatchCompanionService(
      transport: transport,
      ingestionService: ingestion,
      readSettings: readSettings,
    );

    final first = service.syncPendingSessions();
    final second = service.syncPendingSessions();
    final third = service.syncPendingSessions();
    expect(identical(first, second), isTrue);
    expect(identical(first, third), isTrue);

    final summary = await first;

    // The initial pass plus exactly one follow-up, however many requests
    // arrived while it ran. The follow-up sees the same session as a
    // duplicate, never a second activity.
    expect(transport.drainCount, 2);
    expect(summary.ingested, 1);
    expect(summary.duplicates, 1);
    await service.dispose();
  });

  test('a request during a drain schedules a follow-up pass', () async {
    final gate = Completer<void>();
    final transport = FakeWatchTransport()..drainGate = gate;
    final service = WatchCompanionService(
      transport: transport,
      ingestionService: ingestion,
      readSettings: readSettings,
    );

    final first = service.syncPendingSessions();
    await pumpEventQueue();
    // The watch queues a session after the running pass read the list.
    transport
      ..handoffs = [buildHandoff()]
      ..drainGate = null;
    transport.controller.add(const WatchTransportEvent.handoffAvailable());
    await pumpEventQueue();
    gate.complete();

    final summary = await first;

    expect(transport.drainCount, 2);
    expect(summary.ingested, 1);
    expect(transport.acknowledged, ['watch_session_1']);
    await service.dispose();
  });

  test('discarding drops every pending session unstored', () async {
    final transport = FakeWatchTransport(
      handoffs: [
        buildHandoff(),
        buildHandoff(sessionId: 'watch_session_2', isComplete: false),
      ],
    );
    final service = WatchCompanionService(
      transport: transport,
      ingestionService: ingestion,
      readSettings: readSettings,
    );

    await service.discardPendingSessions();

    expect(transport.handoffs, isEmpty);
    expect(await repository.count(), 0);
    await service.dispose();
  });

  test('discarding waits for the sync pass in progress', () async {
    final gate = Completer<void>();
    final transport = FakeWatchTransport(handoffs: [buildHandoff()])
      ..drainGate = gate;
    final service = WatchCompanionService(
      transport: transport,
      ingestionService: ingestion,
      readSettings: readSettings,
    );

    final sync = service.syncPendingSessions();
    await pumpEventQueue();
    final discard = service.discardPendingSessions();
    await pumpEventQueue();

    // The discard leaves the inbox alone while the sync still holds it.
    expect(transport.handoffs, hasLength(1));

    transport.drainGate = null;
    gate.complete();
    await sync;
    await discard;

    expect(transport.handoffs, isEmpty);
    expect(await repository.count(), 1);
    await service.dispose();
  });

  test('a transport failure fails the discard', () async {
    final service = WatchCompanionService(
      transport: FakeWatchTransport()..failDiscard = true,
      ingestionService: ingestion,
      readSettings: readSettings,
    );

    await expectLater(service.discardPendingSessions(), throwsStateError);
    await service.dispose();
  });

  test('a handoff-available event triggers a sync', () async {
    final transport = FakeWatchTransport(handoffs: [buildHandoff()]);
    final service = WatchCompanionService(
      transport: transport,
      ingestionService: ingestion,
      readSettings: readSettings,
    );

    transport.controller.add(const WatchTransportEvent.handoffAvailable());
    // The ingestion writes files, which pumpEventQueue does not wait for.
    await transport.firstAcknowledgement.timeout(const Duration(seconds: 10));

    expect(transport.drainCount, 1);
    expect(transport.acknowledged, ['watch_session_1']);
    await service.dispose();
  });

  test('becoming reachable syncs pending handoffs', () async {
    final transport = FakeWatchTransport(handoffs: [buildHandoff()]);
    final service = WatchCompanionService(
      transport: transport,
      ingestionService: ingestion,
      readSettings: readSettings,
    );

    transport.controller.add(
      const WatchTransportEvent.linkStatusChanged(WatchLinkStatus.connected),
    );
    await pumpEventQueue();

    expect(transport.drainCount, 1);
    await service.dispose();
  });

  test('an unreachable link does not trigger a sync', () async {
    final transport = FakeWatchTransport(handoffs: [buildHandoff()]);
    final service = WatchCompanionService(
      transport: transport,
      ingestionService: ingestion,
      readSettings: readSettings,
    );

    transport.controller.add(
      const WatchTransportEvent.linkStatusChanged(WatchLinkStatus.disconnected),
    );
    await pumpEventQueue();

    expect(transport.drainCount, 0);
    await service.dispose();
  });

  test('dispose stops listening and releases the transport', () async {
    final transport = FakeWatchTransport(handoffs: [buildHandoff()]);
    final service = WatchCompanionService(
      transport: transport,
      ingestionService: ingestion,
      readSettings: readSettings,
    );

    await service.dispose();

    expect(transport.disposed, isTrue);
    expect(await service.syncPendingSessions(), isA<WatchSyncSummary>());
    expect(transport.drainCount, 0);
  });

  test('the unsupported transport is inert', () async {
    const transport = UnsupportedWatchTransport();

    expect(await transport.events.isEmpty, isTrue);
    expect(await transport.pendingHandoffs(), isEmpty);
    await transport.acknowledgeHandoff('session_1');
    await transport.publishSettings(settings);
    await transport.dispose();
  });
}
