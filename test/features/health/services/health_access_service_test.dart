import 'dart:async';

import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/features/health/models/health_data_access_details.dart';
import 'package:endurain/features/health/models/health_data_kind.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/repositories/health_save_settings_repository.dart';
import 'package:endurain/features/health/services/health_access_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/recording_diagnostics.dart';
import '../fakes/fake_health_access_adapter.dart';
import '../fakes/fake_health_platform_adapter.dart';

void main() {
  const profile = ConnectionProfile(
    id: 'profile-1',
    origin: 'https://example.test',
    kind: ConnectionKind.selfHosted,
  );

  late FakeHealthPlatformAdapter platform;
  late FakeHealthAccessAdapter access;
  late HealthSaveSettingsRepository saveSettings;
  late RecordingDiagnostics diagnostics;
  late int drained;
  ConnectionProfile? activeProfile;

  setUp(() {
    platform = FakeHealthPlatformAdapter();
    access = FakeHealthAccessAdapter();
    saveSettings = HealthSaveSettingsRepository(
      preferences: FakePreferencesStore(),
    );
    diagnostics = RecordingDiagnostics();
    drained = 0;
    activeProfile = profile;
  });

  HealthAccessService service({bool enabled = true}) => HealthAccessService(
    platform: platform,
    access: access,
    saveSettings: saveSettings,
    activeConnectionProfile: () async => activeProfile,
    diagnostics: diagnostics,
    healthSyncEnabled: enabled,
    onAccessRequested: () async => drained++,
  );

  group('load', () {
    test('reports reading, writing and whether a request asks', () async {
      access
        ..needs = true
        ..read = reportedReads({HealthDataKind.workouts});

      final result = await service().load();

      expect(result.sdkStatus, HealthSdkStatus.available);
      expect(result.canSave, isTrue);
      expect(result.needsRequest, isTrue);
      expect(result.importAvailable, isTrue);
      expect(result.read, access.read);
      expect(result.hasMissingAccess, isTrue, reason: 'routes not allowed');
    });

    test('does not count reads HealthKit hides as missing', () async {
      expect((await service().load()).hasMissingAccess, isFalse);
    });

    test('ignores missing reads without an account to import to', () async {
      activeProfile = null;
      access.read = reportedReads({});

      final result = await service().load();

      expect(result.importAvailable, isFalse);
      expect(result.canSave, isTrue);
      expect(result.hasMissingAccess, isFalse);
    });

    test('stops at a missing Health Connect', () async {
      platform.sdkStatus = HealthSdkStatus.needsProviderInstall;

      final result = await service().load();

      expect(result.sdkStatus, HealthSdkStatus.needsProviderInstall);
      expect(result.canSave, isFalse);
      expect(access.grantsCount, 0);
    });

    test('is unsupported when the feature is off', () async {
      final result = await service(enabled: false).load();

      expect(result.sdkStatus, HealthSdkStatus.unsupported);
      expect(platform.getSdkStatusCallCount, 0);
    });
  });

  group('canSave', () {
    test('needs only workouts to be writable', () async {
      access.write = const HealthDataAccessDetails(
        kinds: [HealthDataKind.workouts, HealthDataKind.heartRate],
        allowed: {HealthDataKind.workouts},
      );

      expect(await service().canSave(), isTrue);
    });

    test('is false without workout writing or with the feature off', () async {
      expect(await service(enabled: false).canSave(), isFalse);

      access.write = const HealthDataAccessDetails(
        kinds: [HealthDataKind.workouts],
      );
      expect(await service().canSave(), isFalse);
    });
  });

  group('access to past data', () {
    test('is asked for on its own, without the app\'s one request', () async {
      expect(await service().hasHistoryAccess(), isFalse);

      expect(await service().requestHistoryAccess(), isTrue);

      expect(await service().hasHistoryAccess(), isTrue);
      expect(drained, 0);
    });

    test('is neither held nor asked for when health sync is off', () async {
      platform.historyAccess = true;

      expect(await service(enabled: false).hasHistoryAccess(), isFalse);
      expect(await service(enabled: false).requestHistoryAccess(), isFalse);
    });
  });

  group('requestAccess', () {
    test('asks once, remembers it and saves waiting recordings', () async {
      access
        ..needs = true
        ..write = const HealthDataAccessDetails(
          kinds: [HealthDataKind.workouts],
        )
        ..grantsAfterRequest = (read: undisclosedReads, write: allWrites);

      expect(await service().requestAccess(), isFalse);

      expect(access.requestCount, 1);
      expect(await saveSettings.isAccessRequested(), isTrue);
      expect(drained, 1);
      expect(
        diagnostics.events,
        contains(DiagnosticsEvents.healthAuthRequested),
      );
    });

    test('asks without a signed-in account', () async {
      activeProfile = null;

      await service().requestAccess();

      expect(access.requestCount, 1);
    });

    test('points to settings when a refused request changed nothing', () async {
      access.read = reportedReads({HealthDataKind.workouts});

      expect(await service().requestAccess(), isTrue);
    });

    test(
      'does not point to settings when the request granted something',
      () async {
        access
          ..read = reportedReads({})
          ..grantsAfterRequest = (
            read: reportedReads({HealthDataKind.workouts}),
            write: allWrites,
          );

        expect(await service().requestAccess(), isFalse);
      },
    );

    test('does not point to settings for reads nobody can import', () async {
      activeProfile = null;
      access.read = reportedReads({});

      expect(await service().requestAccess(), isFalse);
    });

    test('keeps the platform error of a failed request', () async {
      access.requestError = const AppException(AppErrorCode.healthUnavailable);

      await expectLater(
        service().requestAccess(),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.healthUnavailable,
          ),
        ),
      );
      expect(drained, 0);
      expect(
        await saveSettings.isAccessRequested(),
        isFalse,
        reason: 'the user was not asked',
      );
    });

    test('shares one request between overlapping callers', () async {
      final dialog = Completer<void>();
      access
        ..requestGate = dialog.future
        ..read = reportedReads({HealthDataKind.workouts});
      final shared = service();

      final results = Future.wait([
        shared.requestAccess(),
        shared.requestAccess(),
      ]);
      await pumpEventQueue();

      expect(await saveSettings.isAccessRequested(), isFalse);

      dialog.complete();

      expect(await results, [true, true]);
      expect(access.requestCount, 1);
      expect(await saveSettings.isAccessRequested(), isTrue);

      await shared.requestAccess();
      expect(access.requestCount, 2, reason: 'a later request asks again');
    });

    test('asks for nothing when the feature is off', () async {
      expect(await service(enabled: false).requestAccess(), isFalse);
      expect(access.requestCount, 0);
    });
  });

  test('installs Health Connect only when the feature is on', () async {
    await service(enabled: false).installHealthConnect();
    expect(platform.installHealthConnectCallCount, 0);

    await service().installHealthConnect();
    expect(platform.installHealthConnectCallCount, 1);
  });
}
