import 'package:endurain/core/constants/map_constants.dart';
import 'package:endurain/core/location/location_service.dart';
import 'package:endurain/core/location/location_types.dart';
import 'package:endurain/core/models/server_settings.dart';
import 'package:endurain/core/services/map_settings_repository.dart';
import 'package:endurain/features/map/controllers/map_state_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_location_platform_adapter.dart';
import '../../../helpers/fake_preferences_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  MapSettingsRepository makeSettings() {
    return MapSettingsRepository(preferences: FakePreferencesStore());
  }

  group('MapStateController', () {
    test('loads tile settings and current location', () async {
      final settings = makeSettings();
      await settings.saveTileServerUrl(
        'https://tiles.example.test/{z}/{x}/{y}.png',
      );
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(
          latitude: 41.1,
          longitude: -8.6,
          heading: 45,
        ),
      );
      final controller = MapStateController(
        locationService: LocationService(platformAdapter: platform),
        mapSettingsRepository: settings,
      );

      await controller.initialize();

      expect(
        controller.tileServerUrl,
        'https://tiles.example.test/{z}/{x}/{y}.png',
      );
      expect(controller.hasLocationPermission, isTrue);
      expect(controller.currentLocation.latitude, 41.1);
      expect(controller.currentLocation.longitude, -8.6);
      expect(controller.heading, 45);
      controller.dispose();
    });

    test('reloads the tile URL when it changes', () async {
      final changes = TileServerUrlChanges();
      addTearDown(changes.dispose);
      final settings = MapSettingsRepository(
        preferences: FakePreferencesStore(),
        changes: changes,
      );
      final controller = MapStateController(
        locationService: LocationService(
          platformAdapter: FakeLocationPlatformAdapter(),
        ),
        mapSettingsRepository: settings,
      );
      addTearDown(controller.dispose);
      await controller.initialize();
      expect(controller.tileServerUrl, MapConstants.defaultTileServerUrl);

      // Saved on the Map tiles screen while the map tab stays alive.
      await settings.saveTileServerUrl(
        'https://tiles.example.test/{z}/{x}/{y}.png',
      );
      await pumpEventQueue();

      expect(
        controller.tileServerUrl,
        'https://tiles.example.test/{z}/{x}/{y}.png',
      );
    });

    test('reloads the tile URL when the connection changes', () async {
      final changes = TileServerUrlChanges();
      addTearDown(changes.dispose);
      final prefs = FakePreferencesStore();
      const origin = 'https://endurain.example.test';
      String? activeOrigin = origin;
      final settings = MapSettingsRepository(
        preferences: prefs,
        activeConnectionOrigin: () async => activeOrigin,
        changes: changes,
      );
      await settings.saveTileServerUrl(
        'https://tiles.example.test/{z}/{x}/{y}.png',
      );
      final controller = MapStateController(
        locationService: LocationService(
          platformAdapter: FakeLocationPlatformAdapter(),
        ),
        mapSettingsRepository: settings,
      );
      addTearDown(controller.dispose);
      await controller.initialize();
      expect(
        controller.tileServerUrl,
        'https://tiles.example.test/{z}/{x}/{y}.png',
      );

      // Signing out drops the origin; the app signals the change.
      activeOrigin = null;
      changes.notifyChanged();
      await pumpEventQueue();

      expect(controller.tileServerUrl, MapConstants.defaultTileServerUrl);
    });

    test('leaves the previous tile server when the settings of the new '
        'connection cannot be read', () async {
      final changes = TileServerUrlChanges();
      addTearDown(changes.dispose);
      var readable = true;
      final settings = MapSettingsRepository(
        preferences: FakePreferencesStore(),
        activeConnectionOrigin: () async => readable
            ? 'https://endurain.example.test'
            : throw StateError('Storage unavailable'),
        changes: changes,
      );
      await settings.saveFromServerSettings(
        ServerSettings.fromJson({
          'tileserver_url': 'https://tiles.example.test/{z}/{x}/{y}.png',
          'tileserver_attribution': 'Example tiles',
        }),
        origin: 'https://endurain.example.test',
      );
      final controller = MapStateController(
        locationService: LocationService(
          platformAdapter: FakeLocationPlatformAdapter(),
        ),
        mapSettingsRepository: settings,
      );
      addTearDown(controller.dispose);
      await controller.initialize();
      expect(controller.tileAttribution, 'Example tiles');

      readable = false;
      changes.notifyChanged();
      await pumpEventQueue();

      expect(controller.tileServerUrl, MapConstants.defaultTileServerUrl);
      expect(controller.tileAttribution, isNull);
    });

    test('stops listening for tile URL changes once disposed', () async {
      final changes = _CountingTileServerUrlChanges();
      addTearDown(changes.dispose);
      final controller = MapStateController(
        locationService: LocationService(
          platformAdapter: FakeLocationPlatformAdapter(),
        ),
        mapSettingsRepository: MapSettingsRepository(
          preferences: FakePreferencesStore(),
          changes: changes,
        ),
      );
      await controller.initialize();

      expect(changes.listenerCount, 1);

      controller.dispose();

      expect(changes.listenerCount, 0);
    });

    test('updates location from the position stream', () async {
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(latitude: 41.1, longitude: -8.6),
      );
      final controller = MapStateController(
        locationService: LocationService(platformAdapter: platform),
        mapSettingsRepository: makeSettings(),
      );

      await controller.initialize();
      platform.addPosition(
        testPosition(latitude: 42.0, longitude: -9.0, heading: 180),
      );
      await Future<void>.delayed(Duration.zero);

      expect(controller.currentLocation.latitude, 42.0);
      expect(controller.currentLocation.longitude, -9.0);
      expect(controller.heading, 180);
      controller.dispose();
      await platform.close();
    });

    test('surfaces position stream errors without throwing', () async {
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(latitude: 41.1, longitude: -8.6),
      );
      final controller = MapStateController(
        locationService: LocationService(platformAdapter: platform),
        mapSettingsRepository: makeSettings(),
      );

      await controller.initialize();
      platform.addPositionError(StateError('stream stopped'));
      await pumpEventQueue();

      expect(controller.hasLocationPermission, isFalse);
      expect(controller.isLoadingLocation, isFalse);
      controller.dispose();
      await platform.close();
    });

    test('clears the loading flag when the platform throws', () async {
      final controller = MapStateController(
        locationService: LocationService(
          platformAdapter: FakeLocationPlatformAdapter(
            platformError: PlatformException(code: 'channel-error'),
          ),
        ),
        mapSettingsRepository: makeSettings(),
      );

      await controller.initialize();

      expect(controller.isLoadingLocation, isFalse);
      expect(controller.hasLocationPermission, isFalse);
      controller.dispose();
    });

    test('ignores recording and foreground changes after dispose', () async {
      final platform = FakeLocationPlatformAdapter();
      final controller = MapStateController(
        locationService: LocationService(platformAdapter: platform),
        mapSettingsRepository: makeSettings(),
      );
      await controller.initialize();
      controller.dispose();

      expect(() => controller.setRecordingActive(false), returnsNormally);
      expect(() => controller.setAppInForeground(true), returnsNormally);
      await platform.close();
    });

    test('toggles and unlocks location lock', () {
      final controller = MapStateController(
        locationService: LocationService(
          platformAdapter: FakeLocationPlatformAdapter(),
        ),
        mapSettingsRepository: makeSettings(),
      );

      expect(controller.isLocationLocked, isTrue);
      controller.toggleLocationLock();
      expect(controller.isLocationLocked, isFalse);
      controller.unlockLocation();
      expect(controller.isLocationLocked, isFalse);
      controller.dispose();
    });

    test(
      'setRecordingActive(true) stops position updates from stream',
      () async {
        final platform = FakeLocationPlatformAdapter(
          currentPosition: testPosition(latitude: 41.1, longitude: -8.6),
        );
        final controller = MapStateController(
          locationService: LocationService(platformAdapter: platform),
          mapSettingsRepository: makeSettings(),
        );

        await controller.initialize();
        final locationAfterInit = controller.currentLocation;

        controller.setRecordingActive(true);

        // Emit a new position; the stream is cancelled so it must not update.
        platform.addPosition(testPosition(latitude: 99.0, longitude: 0.0));
        await Future<void>.delayed(Duration.zero);

        expect(controller.currentLocation, locationAfterInit);
        controller.dispose();
        await platform.close();
      },
    );

    test(
      'setRecordingActive(false) resumes position updates from stream',
      () async {
        final platform = FakeLocationPlatformAdapter(
          currentPosition: testPosition(latitude: 41.1, longitude: -8.6),
        );
        final controller = MapStateController(
          locationService: LocationService(platformAdapter: platform),
          mapSettingsRepository: makeSettings(),
        );

        await controller.initialize();

        controller.setRecordingActive(true);
        controller.setRecordingActive(false);

        // Stream is re-subscribed; new positions must be applied.
        platform.addPosition(testPosition(latitude: 52.0, longitude: 13.0));
        await Future<void>.delayed(Duration.zero);

        expect(controller.currentLocation.latitude, closeTo(52.0, 0.001));
        expect(controller.currentLocation.longitude, closeTo(13.0, 0.001));
        controller.dispose();
        await platform.close();
      },
    );

    group('a map without a location', () {
      Future<(MapStateController, FakeLocationPlatformAdapter)> make({
        bool serviceEnabled = true,
        LocationAccess permission = LocationAccess.whileInUse,
      }) async {
        final platform = FakeLocationPlatformAdapter(
          currentPosition: testPosition(latitude: 41.1, longitude: -8.6),
          serviceEnabled: serviceEnabled,
          permission: permission,
          requestedPermission: permission,
        );
        final controller = MapStateController(
          locationService: LocationService(platformAdapter: platform),
          mapSettingsRepository: makeSettings(),
        );
        await controller.initialize();
        addTearDown(() async {
          controller.dispose();
          await platform.close();
        });
        return (controller, platform);
      }

      test('finds it once location is on and the app is back', () async {
        final (controller, platform) = await make(serviceEnabled: false);
        expect(controller.hasLocationPermission, isFalse);

        controller.setAppInForeground(false);
        platform.serviceEnabled = true;
        await pumpEventQueue();
        expect(controller.hasLocationPermission, isFalse);

        controller.setAppInForeground(true);
        await pumpEventQueue();

        expect(controller.hasLocationPermission, isTrue);
        expect(controller.currentLocation.latitude, closeTo(41.1, 0.001));
        platform.addPosition(testPosition(latitude: 52.0, longitude: 13.0));
        await pumpEventQueue();
        expect(controller.currentLocation.latitude, closeTo(52.0, 0.001));
      });

      test('looks again after a recording', () async {
        final (controller, platform) = await make(serviceEnabled: false);

        controller.setRecordingActive(true);
        platform.serviceEnabled = true;
        controller.setRecordingActive(false);
        await pumpEventQueue();

        expect(controller.hasLocationPermission, isTrue);
      });

      test('looks again when the map is back on screen', () async {
        final (controller, platform) = await make(serviceEnabled: false);

        controller.setMapVisible(false);
        platform.serviceEnabled = true;
        await pumpEventQueue();
        expect(controller.hasLocationPermission, isFalse);

        controller.setMapVisible(true);
        await pumpEventQueue();

        expect(controller.hasLocationPermission, isTrue);
      });

      test('asks for permission only at the start', () async {
        final (controller, platform) = await make(
          permission: LocationAccess.denied,
        );
        expect(platform.requestPermissionCallCount, 1);

        controller.setAppInForeground(false);
        controller.setAppInForeground(true);
        await pumpEventQueue();
        expect(platform.requestPermissionCallCount, 1);
        expect(controller.hasLocationPermission, isFalse);

        // Allowed in the system settings.
        controller.setAppInForeground(false);
        platform.permission = LocationAccess.whileInUse;
        controller.setAppInForeground(true);
        await pumpEventQueue();
        expect(platform.requestPermissionCallCount, 1);
        expect(controller.hasLocationPermission, isTrue);
      });

      test('looks again after the position stream failed', () async {
        final (controller, platform) = await make();
        platform.addPositionError(StateError('location turned off'));
        await pumpEventQueue();
        expect(controller.hasLocationPermission, isFalse);

        controller.setAppInForeground(false);
        controller.setAppInForeground(true);
        await pumpEventQueue();

        expect(controller.hasLocationPermission, isTrue);
      });

      test('takes the next position after the stream failed', () async {
        final (controller, platform) = await make();
        // As the map screen does on every change.
        controller.addListener(() => controller.setRecordingActive(false));
        platform.addPositionError(StateError('location turned off'));
        await pumpEventQueue();
        expect(controller.hasLocationPermission, isFalse);

        platform.addPosition(testPosition(latitude: 52.0, longitude: 13.0));
        await pumpEventQueue();

        expect(controller.hasLocationPermission, isTrue);
        expect(controller.currentLocation.latitude, closeTo(52.0, 0.001));
      });
    });

    group('app lifecycle', () {
      Future<(MapStateController, FakeLocationPlatformAdapter)> make() async {
        final platform = FakeLocationPlatformAdapter(
          currentPosition: testPosition(latitude: 41.1, longitude: -8.6),
        );
        final controller = MapStateController(
          locationService: LocationService(platformAdapter: platform),
          mapSettingsRepository: makeSettings(),
        );
        await controller.initialize();
        addTearDown(() async {
          controller.dispose();
          await platform.close();
        });
        return (controller, platform);
      }

      test('setAppInForeground(false) stops position updates', () async {
        final (controller, platform) = await make();

        controller.setAppInForeground(false);
        platform.addPosition(testPosition(latitude: 99.0, longitude: 0.0));
        await pumpEventQueue();

        expect(controller.currentLocation.latitude, closeTo(41.1, 0.001));
      });

      test('setAppInForeground(true) resumes position updates', () async {
        final (controller, platform) = await make();

        controller.setAppInForeground(false);
        controller.setAppInForeground(true);
        platform.addPosition(testPosition(latitude: 52.0, longitude: 13.0));
        await pumpEventQueue();

        expect(controller.currentLocation.latitude, closeTo(52.0, 0.001));
      });

      test('a hidden map takes no positions until it is back', () async {
        final (controller, platform) = await make();

        controller.setMapVisible(false);
        platform.addPosition(testPosition(latitude: 99.0, longitude: 0.0));
        await pumpEventQueue();
        expect(controller.currentLocation.latitude, closeTo(41.1, 0.001));

        // Returning to the app on another tab does not start it either.
        controller.setAppInForeground(false);
        controller.setAppInForeground(true);
        platform.addPosition(testPosition(latitude: 99.0, longitude: 0.0));
        await pumpEventQueue();
        expect(controller.currentLocation.latitude, closeTo(41.1, 0.001));

        controller.setMapVisible(true);
        platform.addPosition(testPosition(latitude: 52.0, longitude: 13.0));
        await pumpEventQueue();
        expect(controller.currentLocation.latitude, closeTo(52.0, 0.001));
      });

      test(
        'returning to the foreground does not resume while recording',
        () async {
          final (controller, platform) = await make();

          controller.setRecordingActive(true);
          controller.setAppInForeground(false);
          controller.setAppInForeground(true);
          platform.addPosition(testPosition(latitude: 99.0, longitude: 0.0));
          await pumpEventQueue();

          expect(controller.currentLocation.latitude, closeTo(41.1, 0.001));
        },
      );

      test(
        'a recording ending while backgrounded keeps the stream off',
        () async {
          final (controller, platform) = await make();

          controller.setAppInForeground(false);
          controller.setRecordingActive(true);
          controller.setRecordingActive(false);
          platform.addPosition(testPosition(latitude: 99.0, longitude: 0.0));
          await pumpEventQueue();

          expect(controller.currentLocation.latitude, closeTo(41.1, 0.001));
        },
      );
    });
  });
}

class _CountingTileServerUrlChanges extends TileServerUrlChanges {
  int listenerCount = 0;

  @override
  void addListener(VoidCallback listener) {
    listenerCount++;
    super.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    listenerCount--;
    super.removeListener(listener);
  }
}
