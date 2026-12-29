import 'dart:async';

import 'package:endurain/app/app_services.dart';
import 'package:endurain/app/widgets/app_bottom_nav.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/app_driver.dart';
import 'support/fake_endurain_server.dart';

/// On-device tests of the real app against an in-process fake server.
///
/// The recording tests use the native recorder, so the device needs location
/// access for the app and a moving position. `.github/scripts/run_device_tests.sh`
/// sets both up and runs this file.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late FakeEndurainServer server;
  late AppServices services;

  setUp(() async {
    server = await FakeEndurainServer.start();
    services = AppServices();
    // Devices keep their storage between runs; start signed out and empty.
    await services.infra.secureStorage.resetAll();
    await services.activity.localActivities.deleteAll();
    // Without Health: its system screens cannot be answered by a test, and on a
    // fresh simulator its service may not answer at all.
    await services.health.saveSettings.setEnabled(false);
    await services.activity.healthHeartRate.setEnabled(false);
  });

  tearDown(() async {
    await server.close();
    await services.infra.secureStorage.resetAll();
  });

  testWidgets('signs in with username and password', (tester) async {
    final app = AppDriver(tester, services);
    await app.open();

    await app.signIn(server.address);

    expect(await services.auth.service.hasStoredSession(), isTrue);
  });

  testWidgets('records with a pause, saves and uploads the activity', (
    tester,
  ) async {
    final app = AppDriver(tester, services);
    await app.open();
    await app.signIn(server.address);

    await _startRecording(app);
    await _recordPoints(app, 3);
    await app.tapText(app.l10n.activityPause);
    await app.pumpUntil(find.text(app.l10n.activityResume));
    final pausedAt = _points(services);
    // The device keeps moving, but a paused recording must not follow it.
    await tester.pump(const Duration(seconds: 4));
    expect(_points(services), pausedAt);
    await app.tapText(app.l10n.activityResume);
    await _recordPoints(app, 3);
    await _stopAndSave(app);

    await app.pumpUntil(find.text(app.l10n.activityUploaded));
    final uploaded = server.uploads.single;
    expect(
      '<trkpt'.allMatches(uploaded).length,
      greaterThanOrEqualTo(pausedAt + 3),
    );
    final saved = (await services.activity.localActivities.listAll()).single;
    expect(saved.pointCount, '<trkpt'.allMatches(uploaded).length);
  });

  testWidgets('logs out and deletes everything while an upload is running', (
    tester,
  ) async {
    final app = AppDriver(tester, services);
    final uploadGate = server.uploadGate = Completer<void>();
    await app.open();
    await app.signIn(server.address);
    await _startRecording(app);
    await _recordPoints(app, 3);
    await _stopAndSave(app);
    await app.pumpUntilTrue(
      () => server.uploads.isNotEmpty,
      'the upload to reach the server',
    );

    final l10n = app.l10n;
    await app.openTab(l10n.settingsTab);
    await app.tapText(l10n.serverSettings);
    await app.tapText(l10n.logoutAndDeleteLocalData);
    // The dialog's title, and its button, carry the tile's label.
    await app.tapText(l10n.logoutAndDeleteLocalData);
    await app.pumpUntil(find.text(l10n.signInConnectServer));
    uploadGate.complete();
    // Long enough for the answer to arrive and be handled.
    await tester.pump(const Duration(seconds: 3));

    expect(await services.auth.service.hasStoredSession(), isFalse);
    expect(await services.activity.localActivities.listAll(), isEmpty);
    expect(find.byType(AppBottomNav), findsOneWidget);
  });
}

int _points(AppServices services) =>
    services.activity.recordingController.state.track.pointCount;

Future<void> _startRecording(AppDriver app) async {
  await app.openTab(app.l10n.recordTab);
  final start = find.byKey(const ValueKey('activityStartButton'));
  await app.pumpUntil(start);
  await app.tester.tap(start);
  await app.pumpUntilTrue(
    () =>
        app.services.activity.recordingController.state.status ==
        ActivityRecordingStatus.recording,
    'the recording to start',
  );
}

/// Waits until [count] more points are recorded.
Future<void> _recordPoints(AppDriver app, int count) {
  final target = _points(app.services) + count;
  return app.pumpUntilTrue(
    () => _points(app.services) >= target,
    '$target recorded points',
    timeout: const Duration(minutes: 1),
  );
}

Future<void> _stopAndSave(AppDriver app) async {
  await app.tapText(app.l10n.activityStop);
  await app.tapText(app.l10n.activityStopAndSave);
}
