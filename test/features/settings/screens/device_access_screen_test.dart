import 'package:endurain/core/location/location_service.dart';
import 'package:endurain/core/location/location_types.dart';
import 'package:endurain/core/services/platform/location_platform_adapter.dart';
import 'package:endurain/features/health/controllers/health_access_controller.dart';
import 'package:endurain/features/health/models/health_access.dart';
import 'package:endurain/features/health/models/health_data_access_details.dart';
import 'package:endurain/features/health/models/health_data_kind.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/settings/controllers/device_access_controller.dart';
import 'package:endurain/features/settings/models/bluetooth_access_state.dart';
import 'package:endurain/features/settings/screens/device_access_screen.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../health/fakes/fake_health_access_adapter.dart';
import '../../health/fakes/fake_health_access_service.dart';

void main() {
  final l10n = AppLocalizationsEn();

  testWidgets('requests location access when it is not allowed', (
    tester,
  ) async {
    final adapter = _FakeLocationPlatformAdapter(
      permission: LocationAccess.denied,
      requestedPermission: LocationAccess.whileInUse,
    );
    final controller = DeviceAccessController(
      locationService: LocationService(platformAdapter: adapter),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: DeviceAccessScreen(
          controller: controller,
          healthController: _idleHealthController(),
          healthAccess: _healthScreen,
          healthSyncEnabled: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.deviceAccessLocationNotAllowed), findsOneWidget);

    await tester.tap(find.text(l10n.deviceAccessLocationTitle));
    await tester.pumpAndSettle();

    expect(adapter.requestPermissionCalled, isTrue);
    expect(find.text(l10n.deviceAccessLocationWhileUsing), findsOneWidget);
  });

  testWidgets('opens device settings when location services are off', (
    tester,
  ) async {
    final adapter = _FakeLocationPlatformAdapter(
      permission: LocationAccess.whileInUse,
      requestedPermission: LocationAccess.whileInUse,
      locationServiceEnabled: false,
    );
    final controller = DeviceAccessController(
      locationService: LocationService(platformAdapter: adapter),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: DeviceAccessScreen(
          controller: controller,
          healthController: _idleHealthController(),
          healthAccess: _healthScreen,
          healthSyncEnabled: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.deviceAccessLocationServicesOff), findsOneWidget);

    await tester.tap(find.text(l10n.deviceAccessLocationTitle));
    expect(adapter.openLocationSettingsCalled, isTrue);
  });

  testWidgets('opens app settings when location access is blocked', (
    tester,
  ) async {
    final adapter = _FakeLocationPlatformAdapter(
      permission: LocationAccess.deniedForever,
      requestedPermission: LocationAccess.deniedForever,
    );
    final controller = DeviceAccessController(
      locationService: LocationService(platformAdapter: adapter),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: DeviceAccessScreen(
          controller: controller,
          healthController: _idleHealthController(),
          healthAccess: _healthScreen,
          healthSyncEnabled: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.deviceAccessLocationBlocked), findsOneWidget);

    await tester.tap(find.text(l10n.deviceAccessLocationTitle));
    expect(adapter.openAppSettingsCalled, isTrue);
  });

  testWidgets('shows approximate location and opens app settings', (
    tester,
  ) async {
    final adapter = _FakeLocationPlatformAdapter(
      permission: LocationAccess.whileInUse,
      requestedPermission: LocationAccess.whileInUse,
      accuracy: LocationPrecision.reduced,
    );
    final controller = DeviceAccessController(
      locationService: LocationService(platformAdapter: adapter),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: DeviceAccessScreen(
          controller: controller,
          healthController: _idleHealthController(),
          healthAccess: _healthScreen,
          healthSyncEnabled: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.deviceAccessLocationApproximate), findsOneWidget);

    await tester.tap(find.text(l10n.deviceAccessLocationTitle));
    expect(adapter.openAppSettingsCalled, isTrue);
  });

  group('health row', () {
    Future<HealthAccessController> pumpHealth(
      WidgetTester tester,
      FakeHealthAccessService service,
    ) async {
      final controller = DeviceAccessController(
        locationService: LocationService(
          platformAdapter: _FakeLocationPlatformAdapter(
            permission: LocationAccess.always,
            requestedPermission: LocationAccess.always,
          ),
        ),
      );
      final healthController = healthAccessControllerFor(service);
      addTearDown(controller.dispose);
      addTearDown(healthController.dispose);
      await tester.pumpWidget(
        AdaptiveApp(
          title: 'Test',
          home: DeviceAccessScreen(
            controller: controller,
            healthController: healthController,
            healthAccess: _healthScreen,
            healthSyncEnabled: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      return healthController;
    }

    testWidgets('shows unavailable health access', (tester) async {
      await pumpHealth(
        tester,
        FakeHealthAccessService(
          access: const HealthAccess(sdkStatus: HealthSdkStatus.unsupported),
        ),
      );

      expect(find.text(l10n.deviceAccessLocationAlways), findsOneWidget);
      expect(find.text(l10n.deviceAccessHealthUnavailable), findsOneWidget);
    });

    testWidgets('works without an account and shows what is not set up', (
      tester,
    ) async {
      await pumpHealth(
        tester,
        FakeHealthAccessService(
          access: const HealthAccess(
            sdkStatus: HealthSdkStatus.available,
            needsRequest: true,
          ),
        ),
      );

      expect(find.text(l10n.deviceAccessHealthNotAllowed), findsOneWidget);
    });

    testWidgets('flags missing access a request can no longer ask for', (
      tester,
    ) async {
      await pumpHealth(
        tester,
        FakeHealthAccessService(
          access: const HealthAccess(
            sdkStatus: HealthSdkStatus.available,
            write: HealthDataAccessDetails(kinds: [HealthDataKind.workouts]),
          ),
        ),
      );

      expect(find.text(l10n.deviceAccessHealthNeedsAttention), findsOneWidget);
    });

    testWidgets('opens the health access screen and reloads on return', (
      tester,
    ) async {
      final service = FakeHealthAccessService(
        access: const HealthAccess(
          sdkStatus: HealthSdkStatus.available,
          write: allWrites,
        ),
      );
      await pumpHealth(tester, service);
      expect(find.text(l10n.deviceAccessHealthSetUp), findsOneWidget);
      final loadsBefore = service.loadCount;

      await tester.tap(find.text(l10n.healthAccessScreenTitle));
      await tester.pumpAndSettle();
      expect(find.byKey(_healthScreenKey), findsOneWidget);

      Navigator.of(tester.element(find.byKey(_healthScreenKey))).pop();
      await tester.pumpAndSettle();

      expect(service.loadCount, loadsBefore + 1);
    });
  });

  testWidgets('shows the Bluetooth row and requests access when undecided', (
    tester,
  ) async {
    final adapter = _FakeLocationPlatformAdapter(
      permission: LocationAccess.always,
      requestedPermission: LocationAccess.always,
    );
    var state = BluetoothAccessState.notDetermined;
    final controller = DeviceAccessController(
      locationService: LocationService(platformAdapter: adapter),
      checkBluetoothAccess: () async => state,
      requestBluetoothAccess: () async => state = BluetoothAccessState.ready,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: DeviceAccessScreen(
          controller: controller,
          healthController: _idleHealthController(),
          healthAccess: _healthScreen,
          healthSyncEnabled: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.deviceAccessBluetoothNotAllowed), findsOneWidget);

    await tester.tap(find.text(l10n.deviceAccessBluetoothTitle));
    await tester.pumpAndSettle();

    expect(find.text(l10n.deviceAccessBluetoothAllowed), findsOneWidget);
  });

  testWidgets('opens app settings when Bluetooth access is blocked', (
    tester,
  ) async {
    final adapter = _FakeLocationPlatformAdapter(
      permission: LocationAccess.always,
      requestedPermission: LocationAccess.always,
    );
    final controller = DeviceAccessController(
      locationService: LocationService(platformAdapter: adapter),
      checkBluetoothAccess: () async => BluetoothAccessState.blocked,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: DeviceAccessScreen(
          controller: controller,
          healthController: _idleHealthController(),
          healthAccess: _healthScreen,
          healthSyncEnabled: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.deviceAccessBluetoothBlocked), findsOneWidget);

    await tester.tap(find.text(l10n.deviceAccessBluetoothTitle));
    await tester.pumpAndSettle();

    expect(adapter.openAppSettingsCalled, isTrue);
  });
}

class _FakeLocationPlatformAdapter implements LocationPlatformAdapter {
  _FakeLocationPlatformAdapter({
    required this.permission,
    required this.requestedPermission,
    this.locationServiceEnabled = true,
    this.accuracy = LocationPrecision.precise,
  });

  LocationAccess permission;
  final LocationAccess requestedPermission;
  final bool locationServiceEnabled;
  final LocationPrecision accuracy;
  bool requestPermissionCalled = false;
  bool openAppSettingsCalled = false;
  bool openLocationSettingsCalled = false;

  @override
  Future<LocationAccess> checkPermission() async => permission;

  @override
  Future<LocationFix> getCurrentPosition() {
    throw UnimplementedError();
  }

  @override
  Stream<LocationFix> getPositionStream({required int distanceFilterMeters}) {
    return const Stream.empty();
  }

  @override
  Future<bool> isLocationServiceEnabled() async => locationServiceEnabled;

  @override
  Future<bool> openAppSettings() async {
    openAppSettingsCalled = true;
    return true;
  }

  @override
  Future<bool> openLocationSettings() async {
    openLocationSettingsCalled = true;
    return true;
  }

  @override
  Future<LocationAccess> requestPermission() async {
    requestPermissionCalled = true;
    permission = requestedPermission;
    return permission;
  }

  @override
  Future<LocationPrecision> getLocationAccuracy() async => accuracy;

  @override
  Future<LocationPrecision> requestPreciseAccuracy() async => accuracy;
}

/// A health controller for screens that take one but do not show it (Health
/// Sync is off). Never loaded, so it needs no teardown.
HealthAccessController _idleHealthController() =>
    healthAccessControllerFor(FakeHealthAccessService());

const _healthScreenKey = Key('health-access');

Widget _healthScreen(BuildContext context) =>
    const SizedBox(key: _healthScreenKey);
