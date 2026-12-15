import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/features/health/models/health_authorization_status.dart';
import 'package:endurain/features/health/models/health_data_access_details.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/repositories/health_sync_settings_repository.dart';
import 'package:endurain/features/health/services/health_access_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_health_workout_save_adapter.dart';
import '../../../helpers/fake_preferences_store.dart';
import '../fakes/fake_health_platform_adapter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const profile = ConnectionProfile(
    id: 'profile-1',
    origin: 'https://example.test',
    kind: ConnectionKind.selfHosted,
  );

  late FakeHealthPlatformAdapter adapter;
  late FakeHealthWorkoutSaveAdapter saveAdapter;
  late HealthSyncSettingsRepository syncSettings;
  ConnectionProfile? activeProfile;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    adapter = FakeHealthPlatformAdapter(
      authStatus: HealthAuthorizationStatus.granted,
    );
    saveAdapter = FakeHealthWorkoutSaveAdapter();
    syncSettings = HealthSyncSettingsRepository(
      preferences: FakePreferencesStore(),
      storage: SecureStorageService(),
    );
    activeProfile = profile;
  });

  HealthAccessService service({bool enabled = true}) => HealthAccessService(
    adapter: adapter,
    saveAdapter: saveAdapter,
    syncSettings: syncSettings,
    activeConnectionProfile: () async => activeProfile,
    diagnostics: const NoopDiagnosticsRecorder(),
    healthSyncEnabled: enabled,
  );

  group('load', () {
    test('reports saving, reading and whether a request asks', () async {
      saveAdapter.writeAccess = true;
      adapter
        ..needsRequest = true
        ..accessDetails = const HealthDataAccessDetails(
          canInspectIndividualPermissions: true,
          workouts: HealthDataAccessStatus.allowed,
        );

      final access = await service().load();

      expect(access.sdkStatus, HealthSdkStatus.available);
      expect(access.canSave, isTrue);
      expect(access.needsRequest, isTrue);
      expect(access.readDetails.workouts, HealthDataAccessStatus.allowed);
      expect(access.hasMissingAccess, isTrue, reason: 'routes not allowed');
    });

    test('has nothing missing when saving and every read is allowed', () async {
      saveAdapter.writeAccess = true;
      adapter.accessDetails = const HealthDataAccessDetails(
        canInspectIndividualPermissions: true,
        workouts: HealthDataAccessStatus.allowed,
        workoutRoutes: HealthDataAccessStatus.allowed,
        heartRate: HealthDataAccessStatus.allowed,
      );

      expect((await service().load()).hasMissingAccess, isFalse);
    });

    test('does not count reads HealthKit hides as missing', () async {
      saveAdapter.writeAccess = true;

      expect((await service().load()).hasMissingAccess, isFalse);
    });

    test('loads without a signed-in account', () async {
      activeProfile = null;
      saveAdapter.writeAccess = true;

      expect((await service().load()).canSave, isTrue);
    });

    test('stops at a missing Health Connect', () async {
      adapter.sdkStatus = HealthSdkStatus.needsProviderInstall;
      saveAdapter.writeAccess = true;

      final access = await service().load();

      expect(access.sdkStatus, HealthSdkStatus.needsProviderInstall);
      expect(access.canSave, isFalse);
    });

    test('is unsupported when the feature is off', () async {
      final access = await service(enabled: false).load();

      expect(access.sdkStatus, HealthSdkStatus.unsupported);
      expect(adapter.getSdkStatusCallCount, 0);
    });
  });

  group('requestAccess', () {
    test('marks the signed-in account connected once granted', () async {
      expect(
        await service().requestAccess(),
        HealthAuthorizationStatus.granted,
      );

      expect(adapter.requestAuthorizationCallCount, 1);
      expect(await syncSettings.isConnected(profile.id), isTrue);
    });

    test('asks without a signed-in account', () async {
      activeProfile = null;

      expect(
        await service().requestAccess(),
        HealthAuthorizationStatus.granted,
      );
      expect(adapter.requestAuthorizationCallCount, 1);
    });

    test('does not mark the account connected when denied', () async {
      adapter.authStatus = HealthAuthorizationStatus.denied;

      expect(await service().requestAccess(), HealthAuthorizationStatus.denied);
      expect(await syncSettings.isConnected(profile.id), isFalse);
    });

    test('asks for nothing when the feature is off', () async {
      expect(
        await service(enabled: false).requestAccess(),
        HealthAuthorizationStatus.denied,
      );
      expect(adapter.requestAuthorizationCallCount, 0);
    });
  });

  test('installs Health Connect only when the feature is on', () async {
    await service(enabled: false).installHealthConnect();
    expect(adapter.installHealthConnectCallCount, 0);

    await service().installHealthConnect();
    expect(adapter.installHealthConnectCallCount, 1);
  });
}
