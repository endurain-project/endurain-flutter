import 'dart:async';

import 'package:endurain/core/constants/map_constants.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/location/location_service.dart';
import 'package:endurain/core/location/location_types.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/services/map_settings_repository.dart';
import 'package:endurain/core/services/platform/url_launcher_service.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/activity/controllers/activity_recording_controller.dart';
import 'package:endurain/features/activity/controllers/recording_start_controller.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/audio_announcement_settings.dart';
import 'package:endurain/features/activity/models/favorite_activity_types.dart';
import 'package:endurain/features/activity/models/recorded_track.dart';
import 'package:endurain/features/activity/models/split_settings.dart';
import 'package:endurain/features/activity/repositories/start_countdown_settings_repository.dart';
import 'package:endurain/features/activity/services/activity_recording_service.dart';
import 'package:endurain/features/activity/services/activity_upload_service.dart';
import 'package:endurain/features/activity/widgets/activity_recording_overlay.dart';
import 'package:endurain/features/map/controllers/map_sensor_controller.dart';
import 'package:endurain/features/map/controllers/map_state_controller.dart';
import 'package:endurain/features/map/screens/map_screen.dart';
import 'package:endurain/features/map/widgets/location_marker.dart';
import 'package:endurain/features/sensors/models/sensor_connection_status.dart';
import 'package:endurain/features/sensors/models/sensor_measurement.dart';
import 'package:endurain/features/sensors/repositories/sensor_preferences_repository.dart';
import 'package:endurain/features/sensors/services/sensor_service.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive_floating_action_button.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../../helpers/fake_location_platform_adapter.dart';
import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/fake_start_countdown_platform.dart';
import '../../../helpers/geolocator_activity_location_recorder.dart';
import '../../../helpers/health_heart_rate_factory.dart';
import '../../../helpers/in_memory_active_activity_store.dart';
import '../../../helpers/recording_controller_factory.dart';
import '../../../helpers/widget_test_app.dart';
import '../../sensors/fakes/fake_sensor_connection_adapter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final l10n = AppLocalizationsEn();
  // The recording's view toggle is a floating button too.
  final locationButton = find.byWidgetPredicate(
    (widget) =>
        widget is AdaptiveFloatingActionButton &&
        widget.tooltip == l10n.myLocation,
  );

  setUp(() {
    debugDefaultTargetPlatformOverride = null;
    PlatformUtils.debugIsApplePlatformOverride = false;
    // The map screen builds a MapSensorController per sensor kind from the
    // sensor services, which reach the (non-secret) preferences store, so the
    // async shared-preferences platform must be mocked here.
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    PlatformUtils.debugResetOverrides();
  });

  group('MapScreen', () {
    testWidgets('renders map controls and toggles location lock', (
      tester,
    ) async {
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(
          latitude: 41.1579,
          longitude: -8.6291,
          heading: 30,
        ),
      );
      final mapController = await _mapController(platform);
      final activityController = _activityController(platform);

      await tester.pumpWidget(
        _MapTestApp(
          child: MapScreen(
            urlLauncher: const UrlLauncherService(),
            recordingOverlayBuilder: _defaultOverlay,
            controller: mapController,
            activityController: activityController,
          ),
        ),
      );

      await _pumpMapFrame(tester);

      expect(find.byTooltip(l10n.myLocation), findsOneWidget);
      expect(find.byIcon(Icons.my_location), findsOneWidget);

      await tester.tap(find.byTooltip(l10n.myLocation));
      await tester.pump();

      expect(find.byIcon(Icons.location_searching), findsOneWidget);
      expect(mapController.isLocationLocked, isFalse);

      activityController.dispose();
      mapController.dispose();
      await platform.close();
    });

    testWidgets('shows a live pill for each connected sensor', (tester) async {
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(latitude: 41.1579, longitude: -8.6291),
      );
      final mapController = await _mapController(platform);
      final activityController = _activityController(platform);

      final heartRate = _fakeSensor(
        SensorPreferencesRepository.rememberedHeartRateSensorKey,
      );
      final power = _fakeSensor(
        SensorPreferencesRepository.rememberedPowerSensorKey,
      );
      addTearDown(() async {
        await heartRate.service.dispose();
        await power.service.dispose();
      });

      await tester.pumpWidget(
        _MapTestApp(
          child: MapScreen(
            urlLauncher: const UrlLauncherService(),
            recordingOverlayBuilder: _defaultOverlay,
            controller: mapController,
            activityController: activityController,
            sensorControllers: {
              SensorMeasurementKind.heartRate: MapSensorController(
                service: heartRate.service,
                kind: SensorMeasurementKind.heartRate,
              ),
              SensorMeasurementKind.power: MapSensorController(
                service: power.service,
                kind: SensorMeasurementKind.power,
              ),
            },
          ),
        ),
      );
      await _pumpMapFrame(tester);

      heartRate.adapter.emitStatus(SensorConnectionStatus.connected);
      heartRate.adapter.emitMeasurement(
        SensorMeasurement(
          kind: SensorMeasurementKind.heartRate,
          value: 142,
          timestamp: DateTime(2026, 1, 1, 12),
        ),
      );
      power.adapter.emitStatus(SensorConnectionStatus.connected);
      power.adapter.emitMeasurement(
        SensorMeasurement(
          kind: SensorMeasurementKind.power,
          value: 210,
          timestamp: DateTime(2026, 1, 1, 12),
        ),
      );
      await tester.pump();
      await tester.pump();

      // One pill per connected sensor, each formatted for its own unit.
      expect(find.text(l10n.sensorsBpm('142')), findsOneWidget);
      expect(find.text(l10n.sensorsWatts('210')), findsOneWidget);

      activityController.dispose();
      mapController.dispose();
      await platform.close();
    });

    testWidgets('recentering resets the map direction to north', (
      tester,
    ) async {
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(latitude: 41.1579, longitude: -8.6291),
      );
      final mapStateController = await _mapController(platform);
      final activityController = _activityController(platform);

      await tester.pumpWidget(
        _MapTestApp(
          child: MapScreen(
            urlLauncher: const UrlLauncherService(),
            recordingOverlayBuilder: _defaultOverlay,
            controller: mapStateController,
            activityController: activityController,
          ),
        ),
      );
      await _pumpMapFrame(tester);

      final flutterMap = tester.widget<FlutterMap>(find.byType(FlutterMap));
      final flutterMapController = flutterMap.mapController!;
      flutterMapController.rotate(45);
      await tester.pump();
      expect(flutterMapController.camera.rotation, closeTo(45, 0.0001));

      await tester.tap(find.byTooltip(l10n.myLocation));
      await tester.pump();
      expect(mapStateController.isLocationLocked, isFalse);

      await tester.tap(find.byTooltip(l10n.myLocation));
      await tester.pump();

      expect(mapStateController.isLocationLocked, isTrue);
      expect(flutterMapController.camera.rotation, closeTo(0, 0.0001));

      activityController.dispose();
      mapStateController.dispose();
      await platform.close();
    });

    testWidgets(
      'an active recording shows the stats over the map until toggled',
      (tester) async {
        final platform = FakeLocationPlatformAdapter(
          currentPosition: testPosition(latitude: 41.1579, longitude: -8.6291),
        );
        final mapController = await _mapController(platform);
        final activityController = _activityController(platform);

        await tester.pumpWidget(
          _MapTestApp(
            child: MapScreen(
              urlLauncher: const UrlLauncherService(),
              recordingOverlayBuilder: _defaultOverlay,
              controller: mapController,
              activityController: activityController,
            ),
          ),
        );
        await _pumpMapFrame(tester);
        // Idle: the map with the floating controls, which can show the stats.
        expect(locationButton, findsOneWidget);
        expect(
          find.byKey(const ValueKey('activityRecordingStatsView')),
          findsNothing,
        );
        activityController.toggleScreenView();
        await tester.pump();
        expect(
          find.byKey(const ValueKey('activityRecordingStatsView')),
          findsOneWidget,
        );
        activityController.toggleScreenView();
        await tester.pump();

        await activityController.start(ActivityType.run);
        await tester.pump();

        expect(
          find.byKey(const ValueKey('activityRecordingStatsView')),
          findsOneWidget,
        );
        expect(locationButton, findsNothing);

        activityController.toggleScreenView();
        await tester.pump();

        expect(
          find.byKey(const ValueKey('activityRecordingStatsView')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('activityRecordingControlsSurface')),
          findsOneWidget,
        );
        expect(locationButton, findsOneWidget);

        activityController.dispose();
        mapController.dispose();
        await platform.close();
      },
    );

    testWidgets('renders recorded route after two points', (tester) async {
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(latitude: 41.1579, longitude: -8.6291),
      );
      final mapController = await _mapController(platform);
      final activityController = _activityController(platform);

      await tester.pumpWidget(
        _MapTestApp(
          child: MapScreen(
            urlLauncher: const UrlLauncherService(),
            recordingOverlayBuilder: _defaultOverlay,
            controller: mapController,
            activityController: activityController,
          ),
        ),
      );
      await _pumpMapFrame(tester);

      expect(find.byType(PolylineLayer), findsNothing);

      await activityController.start(ActivityType.run);
      platform.addPosition(testPosition(latitude: 41.1, longitude: -8.6));
      await tester.pump();

      expect(find.byType(PolylineLayer), findsNothing);

      platform.addPosition(testPosition(latitude: 41.2, longitude: -8.7));
      await tester.pump();

      expect(find.byType(PolylineLayer), findsOneWidget);
      final layer = tester.widget<PolylineLayer>(find.byType(PolylineLayer));
      expect(layer.polylines, hasLength(1));
      expect(
        layer.polylines.single.color,
        LocationMarkerConstants.activityBlue,
      );

      activityController.dispose();
      mapController.dispose();
      await platform.close();
    });

    testWidgets('updates marker cone heading while recording', (tester) async {
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(
          latitude: 41.1579,
          longitude: -8.6291,
          heading: 5,
        ),
      );
      final mapController = await _mapController(platform);
      final activityController = _activityController(platform);

      await tester.pumpWidget(
        _MapTestApp(
          child: MapScreen(
            urlLauncher: const UrlLauncherService(),
            recordingOverlayBuilder: _defaultOverlay,
            controller: mapController,
            activityController: activityController,
          ),
        ),
      );
      await _pumpMapFrame(tester);

      await activityController.start(ActivityType.run);
      platform.addPosition(
        testPosition(latitude: 41.11, longitude: -8.61, heading: 25),
      );
      await tester.pump();

      expect(_markerHeading(tester), closeTo(25, 0.0001));

      platform.addPosition(
        testPosition(latitude: 41.12, longitude: -8.62, heading: 140),
      );
      await tester.pump();

      expect(_markerHeading(tester), closeTo(140, 0.0001));

      activityController.dispose();
      mapController.dispose();
      await platform.close();
    });

    testWidgets('an elapsed-only update does not rebuild the map layers', (
      tester,
    ) async {
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(latitude: 41.1579, longitude: -8.6291),
      );
      final mapController = await _mapController(platform);
      final activityController = _activityController(platform);

      await tester.pumpWidget(
        _MapTestApp(
          child: MapScreen(
            urlLauncher: const UrlLauncherService(),
            recordingOverlayBuilder: _defaultOverlay,
            controller: mapController,
            activityController: activityController,
          ),
        ),
      );
      await _pumpMapFrame(tester);

      await activityController.start(ActivityType.run);
      platform.addPosition(testPosition(latitude: 41.10, longitude: -8.60));
      await tester.pump();
      platform.addPosition(testPosition(latitude: 41.11, longitude: -8.61));
      await tester.pump();

      final flutterMap = tester.widget<FlutterMap>(find.byType(FlutterMap));
      final layer = tester.widget<PolylineLayer>(find.byType(PolylineLayer));
      final tiles = tester.widget<TileLayer>(find.byType(TileLayer));

      // Same track, new notification: what the 1 Hz elapsed timer produces.
      var notifications = 0;
      activityController.addListener(() => notifications++);
      activityController.notifyListeners();
      activityController.notifyListeners();
      await tester.pump();

      expect(notifications, 2);
      expect(
        identical(
          tester.widget<FlutterMap>(find.byType(FlutterMap)),
          flutterMap,
        ),
        isTrue,
      );
      expect(
        identical(
          tester.widget<PolylineLayer>(find.byType(PolylineLayer)),
          layer,
        ),
        isTrue,
      );
      expect(
        identical(tester.widget<TileLayer>(find.byType(TileLayer)), tiles),
        isTrue,
      );

      // A new point still redraws the route.
      platform.addPosition(testPosition(latitude: 41.12, longitude: -8.62));
      await tester.pump();
      await tester.pump();
      expect(
        tester
            .widget<PolylineLayer>(find.byType(PolylineLayer))
            .polylines
            .single
            .points,
        hasLength(3),
      );

      activityController.dispose();
      mapController.dispose();
      await platform.close();
    });

    testWidgets('pauses the map position stream while backgrounded', (
      tester,
    ) async {
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(latitude: 41.1579, longitude: -8.6291),
      );
      final mapController = await _mapController(platform);
      final activityController = _activityController(platform);

      await tester.pumpWidget(
        _MapTestApp(
          child: MapScreen(
            urlLauncher: const UrlLauncherService(),
            recordingOverlayBuilder: _defaultOverlay,
            controller: mapController,
            activityController: activityController,
          ),
        ),
      );
      await _pumpMapFrame(tester);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      platform.addPosition(testPosition(latitude: 50.0, longitude: 10.0));
      await tester.pump();
      expect(mapController.currentLocation.latitude, closeTo(41.1579, 1e-6));

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      platform.addPosition(testPosition(latitude: 51.0, longitude: 11.0));
      await tester.pump();
      expect(mapController.currentLocation.latitude, closeTo(51.0, 1e-6));

      activityController.dispose();
      mapController.dispose();
      await platform.close();
    });

    testWidgets('pauses the map position stream under a full-screen page', (
      tester,
    ) async {
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(latitude: 41.1579, longitude: -8.6291),
      );
      final mapController = await _mapController(platform);
      final activityController = _activityController(platform);

      await tester.pumpWidget(
        _MapTestApp(
          child: MapScreen(
            urlLauncher: const UrlLauncherService(),
            recordingOverlayBuilder: _defaultOverlay,
            controller: mapController,
            activityController: activityController,
          ),
        ),
      );
      await _pumpMapFrame(tester);

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(builder: (_) => const Scaffold()),
        ),
      );
      await tester.pumpAndSettle();
      platform.addPosition(testPosition(latitude: 50.0, longitude: 10.0));
      await _pumpMapFrame(tester);
      expect(mapController.currentLocation.latitude, closeTo(41.1579, 1e-6));

      navigator.pop();
      await tester.pumpAndSettle();
      platform.addPosition(testPosition(latitude: 51.0, longitude: 11.0));
      await _pumpMapFrame(tester);
      expect(mapController.currentLocation.latitude, closeTo(51.0, 1e-6));

      activityController.dispose();
      mapController.dispose();
      await platform.close();
    });

    testWidgets('shows your location once location is turned on', (
      tester,
    ) async {
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(latitude: 41.1579, longitude: -8.6291),
        serviceEnabled: false,
      );
      final mapController = await _mapController(platform);
      final activityController = _activityController(platform);

      await tester.pumpWidget(
        _MapTestApp(
          child: MapScreen(
            urlLauncher: const UrlLauncherService(),
            recordingOverlayBuilder: _defaultOverlay,
            controller: mapController,
            activityController: activityController,
          ),
        ),
      );
      await _pumpMapFrame(tester);
      expect(find.byType(LocationMarker), findsNothing);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      platform.serviceEnabled = true;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _pumpMapFrame(tester);
      expect(find.byType(LocationMarker), findsOneWidget);

      activityController.dispose();
      mapController.dispose();
      await platform.close();
    });

    testWidgets('renders separate polylines without bridging a paused gap', (
      tester,
    ) async {
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(latitude: 41.1579, longitude: -8.6291),
      );
      final mapController = await _mapController(platform);
      final activityController = _activityController(platform);

      await tester.pumpWidget(
        _MapTestApp(
          child: MapScreen(
            urlLauncher: const UrlLauncherService(),
            recordingOverlayBuilder: _defaultOverlay,
            controller: mapController,
            activityController: activityController,
          ),
        ),
      );
      await _pumpMapFrame(tester);

      await activityController.start(ActivityType.run);
      platform.addPosition(testPosition(latitude: 41.10, longitude: -8.60));
      await tester.pump();
      platform.addPosition(testPosition(latitude: 41.11, longitude: -8.61));
      await tester.pump();

      expect(activityController.state.track.pointCount, 2);
      await _completeRecorderCommand(tester, activityController.pause);
      await _completeRecorderCommand(tester, activityController.resume);

      platform.addPosition(testPosition(latitude: 41.30, longitude: -8.80));
      await tester.pump();
      platform.addPosition(testPosition(latitude: 41.31, longitude: -8.81));
      await tester.pump();

      final polylines = [
        for (final layer in _routeLayers(tester)) ...layer.polylines,
      ];
      // Two separate segments render as two polylines; the paused gap is never
      // bridged with a fake straight line.
      expect(polylines, hasLength(2));
      expect(polylines.first.points, hasLength(2));
      expect(polylines.last.points, hasLength(2));

      activityController.dispose();
      mapController.dispose();
      await platform.close();
    });

    testWidgets('a new point redraws only the open end of the route', (
      tester,
    ) async {
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(latitude: 41.1579, longitude: -8.6291),
      );
      final mapController = await _mapController(platform);
      final activityController = _activityController(platform);

      await tester.pumpWidget(
        _MapTestApp(
          child: MapScreen(
            urlLauncher: const UrlLauncherService(),
            recordingOverlayBuilder: _defaultOverlay,
            controller: mapController,
            activityController: activityController,
          ),
        ),
      );
      await _pumpMapFrame(tester);

      await activityController.start(ActivityType.run);
      // One full chunk, then two points of the next one.
      for (var i = 0; i < RecordedTrack.routeChunkLength + 1; i++) {
        platform.addPosition(
          testPosition(latitude: 41.1 + i * 0.0001, longitude: -8.6),
        );
      }
      await tester.pump();
      await tester.pump();

      final before = _routeLayers(tester);
      expect(before, hasLength(2));
      expect(
        before.first.polylines.single.points,
        hasLength(RecordedTrack.routeChunkLength),
      );
      expect(before.last.polylines.single.points, hasLength(2));

      platform.addPosition(testPosition(latitude: 41.2, longitude: -8.6));
      await tester.pump();
      await tester.pump();

      final after = _routeLayers(tester);
      // flutter_map projects every line of a layer again when its widget
      // changes, so the finished part must keep the same widget.
      expect(after.first, same(before.first));
      expect(after.last.polylines.single.points, hasLength(3));

      activityController.dispose();
      mapController.dispose();
      await platform.close();
    });

    testWidgets('shows the loading indicator while location loads', (
      tester,
    ) async {
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(latitude: 41.1579, longitude: -8.6291),
        completeCurrentPosition: false,
      );
      final mapController = await _mapController(platform);
      final activityController = _activityController(platform);

      await tester.pumpWidget(
        _MapTestApp(
          child: MapScreen(
            urlLauncher: const UrlLauncherService(),
            recordingOverlayBuilder: _defaultOverlay,
            controller: mapController,
            activityController: activityController,
          ),
        ),
      );

      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      platform.completePosition();
      await _pumpMapFrame(tester);

      expect(find.byType(CircularProgressIndicator), findsNothing);

      activityController.dispose();
      mapController.dispose();
      await platform.close();
    });

    testWidgets('starts an iOS recording with while-in-use access', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      PlatformUtils.debugIsApplePlatformOverride = true;
      addTearDown(() {
        debugDefaultTargetPlatformOverride = null;
        PlatformUtils.debugIsApplePlatformOverride = false;
      });
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(latitude: 41.1579, longitude: -8.6291),
        permission: LocationAccess.whileInUse,
      );
      final mapController = await _mapController(platform);
      final activityController = _activityController(platform);

      await tester.pumpWidget(
        _MapTestApp(
          child: MapScreen(
            urlLauncher: const UrlLauncherService(),
            recordingOverlayBuilder: _defaultOverlay,
            controller: mapController,
            activityController: activityController,
          ),
        ),
      );
      await _pumpMapFrame(tester);

      await tester.tap(_startButton);
      await _pumpUntil(
        tester,
        () =>
            activityController.state.status ==
            ActivityRecordingStatus.recording,
      );

      // No Always prompt and no detour to Settings: the native recorder keeps
      // recording with the screen locked under while-in-use access.
      expect(
        activityController.state.status,
        ActivityRecordingStatus.recording,
      );
      expect(platform.openAppSettingsCallCount, 0);

      await _completeRecorderCommand(tester, activityController.discard);
      activityController.dispose();
      mapController.dispose();
      await platform.close();
    });

    testWidgets('says why a recording did not start when the account cannot be '
        'read, and starts on the next try', (tester) async {
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(latitude: 41.1579, longitude: -8.6291),
      );
      final mapController = await _mapController(platform);
      var storageAvailable = false;
      final activityController = _activityController(
        platform,
        activeConnectionProfile: () async => storageAvailable
            ? null
            : throw const AppException(AppErrorCode.secureStorageReadFailed),
      );

      await tester.pumpWidget(
        _MapTestApp(
          child: MapScreen(
            urlLauncher: const UrlLauncherService(),
            recordingOverlayBuilder: _defaultOverlay,
            controller: mapController,
            activityController: activityController,
          ),
        ),
      );
      await _pumpMapFrame(tester);

      await tester.tap(_startButton);
      final message = find.text(l10n.errorSecureStorageReadFailed);
      await _pumpUntil(tester, () => message.evaluate().isNotEmpty);

      expect(activityController.state.status, ActivityRecordingStatus.idle);

      await tester.tap(find.text(l10n.ok));
      await _pumpUntil(tester, () => message.evaluate().isEmpty);
      storageAvailable = true;
      await tester.tap(_startButton);
      await _pumpUntil(
        tester,
        () =>
            activityController.state.status ==
            ActivityRecordingStatus.recording,
      );

      await _completeRecorderCommand(tester, activityController.discard);
      activityController.dispose();
      mapController.dispose();
      await platform.close();
    });

    testWidgets('counts down before recording when the countdown is on', (
      tester,
    ) async {
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(latitude: 41.1579, longitude: -8.6291),
      );
      final mapController = await _mapController(platform);
      final activityController = _activityController(platform);
      final countdownPlatform = FakeStartCountdownPlatform();
      final countdownSettings = await _countdownSettings(seconds: 3);

      await tester.pumpWidget(
        _MapTestApp(
          child: MapScreen(
            urlLauncher: const UrlLauncherService(),
            controller: mapController,
            activityController: activityController,
            recordingOverlayBuilder:
                (
                  context,
                  controller, {
                  required trailingReservedWidth,
                  required docked,
                }) => ActivityRecordingOverlay(
                  controller: controller,
                  trailingReservedWidth: trailingReservedWidth,
                  docked: docked,
                  createStartController: () => RecordingStartController(
                    recording: controller,
                    countdownSettings: countdownSettings,
                    platform: countdownPlatform,
                    healthHeartRate: createTestHealthHeartRate(),
                  ),
                  readAudioAnnouncementSettings:
                      AudioAnnouncementSettings.defaults,
                  readSplitSettings: _defaultSplitSettings,
                  readFavoriteActivityTypes: () =>
                      FavoriteActivityTypes.defaults.types,
                  historyBuilder: _noHistory,
                  countdownClock: tester.binding.clock.now,
                ),
          ),
        ),
      );
      await _pumpMapFrame(tester);

      await tester.tap(_startButton);
      await _pumpUntil(
        tester,
        () => find
            .byKey(const ValueKey('startCountdownRemaining'))
            .evaluate()
            .isNotEmpty,
      );

      expect(activityController.state.status, ActivityRecordingStatus.idle);
      expect(countdownPlatform.warmUpsStarted, 1);
      expect(countdownPlatform.warmUpCountdownSeconds, [3]);
      expect(countdownPlatform.cues, ['3']);

      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await _pumpUntil(
        tester,
        () =>
            activityController.state.status ==
                ActivityRecordingStatus.recording &&
            countdownPlatform.cues.length == 4,
      );

      expect(countdownPlatform.cues, [
        '3',
        '2',
        '1',
        l10n.audioAnnouncementsRecordingStarted,
      ]);
      expect(countdownPlatform.warmUpsEnded, 1);
      // Let the countdown route finish fading out.
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.byKey(const ValueKey('startCountdownRemaining')),
        findsNothing,
      );

      await _completeRecorderCommand(tester, activityController.discard);
      activityController.dispose();
      mapController.dispose();
      await platform.close();
    });

    testWidgets(
      'a second tap during the start flow opens no second countdown',
      (tester) async {
        final platform = FakeLocationPlatformAdapter(
          currentPosition: testPosition(latitude: 41.1579, longitude: -8.6291),
        );
        final mapController = await _mapController(platform);
        final activityController = _activityController(platform);
        final countdownPlatform = FakeStartCountdownPlatform();
        final countdownSettings = await _countdownSettings(seconds: 10);

        await tester.pumpWidget(
          _MapTestApp(
            child: MapScreen(
              urlLauncher: const UrlLauncherService(),
              controller: mapController,
              activityController: activityController,
              recordingOverlayBuilder:
                  (
                    context,
                    controller, {
                    required trailingReservedWidth,
                    required docked,
                  }) => ActivityRecordingOverlay(
                    controller: controller,
                    trailingReservedWidth: trailingReservedWidth,
                    docked: docked,
                    createStartController: () => RecordingStartController(
                      recording: controller,
                      countdownSettings: countdownSettings,
                      platform: countdownPlatform,
                      healthHeartRate: createTestHealthHeartRate(),
                    ),
                    readAudioAnnouncementSettings:
                        AudioAnnouncementSettings.defaults,
                    readSplitSettings: _defaultSplitSettings,
                    readFavoriteActivityTypes: () =>
                        FavoriteActivityTypes.defaults.types,
                    historyBuilder: _noHistory,
                    countdownClock: tester.binding.clock.now,
                  ),
            ),
          ),
        );
        await _pumpMapFrame(tester);

        // Both taps land before the first one has finished its awaits.
        await tester.tap(_startButton);
        await tester.tap(_startButton);
        await _pumpUntil(
          tester,
          () => find
              .byKey(const ValueKey('startCountdownCancel'))
              .evaluate()
              .isNotEmpty,
        );
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.byKey(const ValueKey('startCountdownRemaining')), findsOne);
        expect(countdownPlatform.warmUpsStarted, 1);

        await tester.tap(find.byKey(const ValueKey('startCountdownCancel')));
        await tester.pumpAndSettle();
        expect(activityController.state.status, ActivityRecordingStatus.idle);

        activityController.dispose();
        mapController.dispose();
        await platform.close();
      },
    );

    testWidgets('cancelling the countdown does not record', (tester) async {
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(latitude: 41.1579, longitude: -8.6291),
      );
      final mapController = await _mapController(platform);
      final activityController = _activityController(platform);
      final countdownPlatform = FakeStartCountdownPlatform();
      final countdownSettings = await _countdownSettings(seconds: 10);

      await tester.pumpWidget(
        _MapTestApp(
          child: MapScreen(
            urlLauncher: const UrlLauncherService(),
            controller: mapController,
            activityController: activityController,
            recordingOverlayBuilder:
                (
                  context,
                  controller, {
                  required trailingReservedWidth,
                  required docked,
                }) => ActivityRecordingOverlay(
                  controller: controller,
                  trailingReservedWidth: trailingReservedWidth,
                  docked: docked,
                  createStartController: () => RecordingStartController(
                    recording: controller,
                    countdownSettings: countdownSettings,
                    platform: countdownPlatform,
                    healthHeartRate: createTestHealthHeartRate(),
                  ),
                  readAudioAnnouncementSettings:
                      AudioAnnouncementSettings.defaults,
                  readSplitSettings: _defaultSplitSettings,
                  readFavoriteActivityTypes: () =>
                      FavoriteActivityTypes.defaults.types,
                  historyBuilder: _noHistory,
                  countdownClock: tester.binding.clock.now,
                ),
          ),
        ),
      );
      await _pumpMapFrame(tester);

      await tester.tap(_startButton);
      await _pumpUntil(
        tester,
        () => find
            .byKey(const ValueKey('startCountdownCancel'))
            .evaluate()
            .isNotEmpty,
      );
      await tester.tap(find.byKey(const ValueKey('startCountdownCancel')));
      await tester.pumpAndSettle();

      expect(activityController.state.status, ActivityRecordingStatus.idle);
      expect(countdownPlatform.warmUpsStarted, 1);
      expect(countdownPlatform.warmUpsEnded, 1);
      expect(countdownPlatform.cues, isEmpty);
      expect(
        find.byKey(const ValueKey('startCountdownRemaining')),
        findsNothing,
      );

      activityController.dispose();
      mapController.dispose();
      await platform.close();
    });

    testWidgets('closing the map during the countdown does not record', (
      tester,
    ) async {
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(latitude: 41.1579, longitude: -8.6291),
      );
      final mapController = await _mapController(platform);
      final activityController = _activityController(platform);
      final countdownPlatform = FakeStartCountdownPlatform();
      final countdownSettings = await _countdownSettings(seconds: 10);
      final showsMap = ValueNotifier(true);
      addTearDown(showsMap.dispose);

      await tester.pumpWidget(
        _MapTestApp(
          child: ValueListenableBuilder(
            valueListenable: showsMap,
            builder: (context, shown, _) => !shown
                ? const SizedBox()
                : MapScreen(
                    urlLauncher: const UrlLauncherService(),
                    controller: mapController,
                    activityController: activityController,
                    recordingOverlayBuilder:
                        (
                          context,
                          controller, {
                          required trailingReservedWidth,
                          required docked,
                        }) => ActivityRecordingOverlay(
                          controller: controller,
                          trailingReservedWidth: trailingReservedWidth,
                          docked: docked,
                          createStartController: () => RecordingStartController(
                            recording: controller,
                            countdownSettings: countdownSettings,
                            platform: countdownPlatform,
                            healthHeartRate: createTestHealthHeartRate(),
                          ),
                          readAudioAnnouncementSettings:
                              AudioAnnouncementSettings.defaults,
                          readSplitSettings: _defaultSplitSettings,
                          readFavoriteActivityTypes: () =>
                              FavoriteActivityTypes.defaults.types,
                          historyBuilder: _noHistory,
                          countdownClock: tester.binding.clock.now,
                        ),
                  ),
          ),
        ),
      );
      await _pumpMapFrame(tester);
      await tester.tap(_startButton);
      final startNow = find.byKey(const ValueKey('startCountdownStartNow'));
      await _pumpUntil(tester, () => startNow.evaluate().isNotEmpty);
      await tester.pump(const Duration(milliseconds: 500));

      showsMap.value = false;
      await tester.pump();
      await tester.tap(startNow);
      await _pumpUntil(tester, () => countdownPlatform.warmUpsEnded == 1);
      await tester.pumpAndSettle();

      expect(activityController.state.status, ActivityRecordingStatus.idle);

      activityController.dispose();
      mapController.dispose();
      await platform.close();
    });

    testWidgets('skips the countdown when location is not permitted', (
      tester,
    ) async {
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(latitude: 41.1579, longitude: -8.6291),
        permission: LocationAccess.deniedForever,
      );
      final mapController = await _mapController(platform);
      final activityController = _activityController(platform);
      final countdownPlatform = FakeStartCountdownPlatform();
      final countdownSettings = await _countdownSettings(seconds: 10);

      await tester.pumpWidget(
        _MapTestApp(
          child: MapScreen(
            urlLauncher: const UrlLauncherService(),
            controller: mapController,
            activityController: activityController,
            recordingOverlayBuilder:
                (
                  context,
                  controller, {
                  required trailingReservedWidth,
                  required docked,
                }) => ActivityRecordingOverlay(
                  controller: controller,
                  trailingReservedWidth: trailingReservedWidth,
                  docked: docked,
                  createStartController: () => RecordingStartController(
                    recording: controller,
                    countdownSettings: countdownSettings,
                    platform: countdownPlatform,
                    healthHeartRate: createTestHealthHeartRate(),
                  ),
                  readAudioAnnouncementSettings:
                      AudioAnnouncementSettings.defaults,
                  readSplitSettings: _defaultSplitSettings,
                  readFavoriteActivityTypes: () =>
                      FavoriteActivityTypes.defaults.types,
                  historyBuilder: _noHistory,
                  countdownClock: tester.binding.clock.now,
                ),
          ),
        ),
      );
      await _pumpMapFrame(tester);

      await tester.tap(_startButton);
      await _pumpUntil(
        tester,
        () => activityController.state.lastError != null,
      );

      // Straight to the usual permission error, without a countdown.
      expect(
        find.byKey(const ValueKey('startCountdownRemaining')),
        findsNothing,
      );
      expect(countdownPlatform.warmUpsStarted, 0);
      expect(
        activityController.state.status,
        isNot(ActivityRecordingStatus.recording),
      );

      activityController.dispose();
      mapController.dispose();
      await platform.close();
    });

    testWidgets(
      'bottom-aligns the activity overlay with the iOS location button',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        PlatformUtils.debugIsApplePlatformOverride = true;
        final platform = FakeLocationPlatformAdapter(
          currentPosition: testPosition(latitude: 41.1579, longitude: -8.6291),
        );
        final mapController = await _mapController(platform);
        final activityController = _activityController(platform);

        await tester.pumpWidget(
          _MapTestApp(
            child: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  padding: const EdgeInsets.only(bottom: 34),
                  viewPadding: const EdgeInsets.only(bottom: 34),
                ),
                child: MapScreen(
                  urlLauncher: const UrlLauncherService(),
                  recordingOverlayBuilder: _defaultOverlay,
                  controller: mapController,
                  activityController: activityController,
                ),
              ),
            ),
          ),
        );
        await _pumpMapFrame(tester);

        final surfaceRect = tester.getRect(
          find.byKey(const ValueKey('activityRecordingControlsSurface')),
        );
        final buttonRect = tester.getRect(locationButton);

        // With a home-indicator inset the overlay and the floating control must
        // share the same bottom edge instead of only matching when the inset is
        // zero.
        expect(buttonRect.bottom, greaterThan(0));
        expect(surfaceRect.bottom, moreOrLessEquals(buttonRect.bottom));

        debugDefaultTargetPlatformOverride = null;
        PlatformUtils.debugIsApplePlatformOverride = false;

        activityController.dispose();
        mapController.dispose();
        await platform.close();
      },
    );

    testWidgets(
      'bottom-aligns the activity overlay with the Android location button',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        PlatformUtils.debugIsApplePlatformOverride = false;
        final platform = FakeLocationPlatformAdapter(
          currentPosition: testPosition(latitude: 41.1579, longitude: -8.6291),
        );
        final mapController = await _mapController(platform);
        final activityController = _activityController(platform);

        await tester.pumpWidget(
          _MapTestApp(
            child: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  padding: const EdgeInsets.only(bottom: 24),
                  viewPadding: const EdgeInsets.only(bottom: 24),
                ),
                child: MapScreen(
                  urlLauncher: const UrlLauncherService(),
                  recordingOverlayBuilder: _defaultOverlay,
                  controller: mapController,
                  activityController: activityController,
                ),
              ),
            ),
          ),
        );
        await _pumpMapFrame(tester);

        final surfaceRect = tester.getRect(
          find.byKey(const ValueKey('activityRecordingControlsSurface')),
        );
        final buttonRect = tester.getRect(locationButton);

        // The overlay and the floating location button must share the same
        // bottom edge so the controls line up as a single row, matching iOS.
        expect(buttonRect.bottom, greaterThan(0));
        expect(surfaceRect.bottom, moreOrLessEquals(buttonRect.bottom));

        debugDefaultTargetPlatformOverride = null;
        PlatformUtils.debugIsApplePlatformOverride = false;

        activityController.dispose();
        mapController.dispose();
        await platform.close();
      },
    );
  });

  group('MapScreen large screens and accessibility', () {
    Future<
      ({
        MapStateController map,
        ActivityRecordingController activity,
        FakeLocationPlatformAdapter platform,
      })
    >
    pumpMap(WidgetTester tester, Size size) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final platform = FakeLocationPlatformAdapter(
        currentPosition: testPosition(latitude: 41.1579, longitude: -8.6291),
      );
      final map = await _mapController(platform);
      final activity = _activityController(platform);
      addTearDown(() async {
        activity.dispose();
        map.dispose();
        await platform.close();
      });
      await tester.pumpWidget(
        _MapTestApp(
          child: MapScreen(
            urlLauncher: const UrlLauncherService(),
            recordingOverlayBuilder: _defaultOverlay,
            controller: map,
            activityController: activity,
          ),
        ),
      );
      await _pumpMapFrame(tester);
      return (map: map, activity: activity, platform: platform);
    }

    testWidgets('floats the recording controls over the map on a phone', (
      tester,
    ) async {
      await pumpMap(tester, const Size(390, 844));

      expect(
        find.byKey(const ValueKey('activityRecordingControlsSurface')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('activityRecordingControlsPanel')),
        findsNothing,
      );
    });

    testWidgets('floats the controls just above the tile credit', (
      tester,
    ) async {
      await pumpMap(tester, const Size(390, 844));

      final chip = tester.getRect(
        find.byKey(const ValueKey('mapTileCreditChip')),
      );
      final controls = tester.getRect(
        find.byKey(const ValueKey('activityRecordingControlsSurface')),
      );
      final button = tester.getRect(locationButton);
      expect(
        controls.bottom,
        moreOrLessEquals(chip.top - UIConstants.paddingCompact),
      );
      expect(button.bottom, moreOrLessEquals(controls.bottom));
    });

    testWidgets('docks the recording controls beside the map on a wide '
        'window', (tester) async {
      await pumpMap(tester, const Size(1200, 800));

      final panel = tester.getRect(
        find.byKey(const ValueKey('activityRecordingControlsPanel')),
      );
      final map = tester.getRect(find.byType(FlutterMap));
      expect(panel.right, lessThanOrEqualTo(map.left));
      expect(panel.height, 800);
      expect(
        find.byKey(const ValueKey('activityRecordingControlsSurface')),
        findsNothing,
      );
    });

    testWidgets('keeps the location button in its corner when docked', (
      tester,
    ) async {
      await pumpMap(tester, const Size(1200, 800));

      final button = tester.getRect(locationButton);
      expect(
        button.bottom,
        moreOrLessEquals(800 - LocationMarkerConstants.buttonOuterPadding),
      );
    });

    testWidgets('keeps the map and the recording UI across a resize', (
      tester,
    ) async {
      await pumpMap(tester, const Size(390, 844));
      final mapState = tester.state(find.byType(FlutterMap));
      final overlayState = tester.state(find.byType(ActivityRecordingOverlay));

      await tester.binding.setSurfaceSize(const Size(1200, 800));
      await _pumpMapFrame(tester);

      expect(tester.state(find.byType(FlutterMap)), same(mapState));
      expect(
        tester.state(find.byType(ActivityRecordingOverlay)),
        same(overlayState),
      );
    });

    testWidgets('labels the map for screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpMap(tester, const Size(390, 844));

      expect(find.bySemanticsLabel(l10n.mapSemanticsLabel), findsOneWidget);
      handle.dispose();
    });

    for (final size in const [Size(390, 844), Size(1200, 800)]) {
      testWidgets('meets the tap target and label guidelines at $size', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpMap(tester, size);

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });

      testWidgets('lays out at twice the text size at $size', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await pumpMap(tester, size);

        expect(tester.takeException(), isNull);
      });
    }
  });
}

Future<StartCountdownSettingsRepository> _countdownSettings({
  required int seconds,
}) async {
  final repository = StartCountdownSettingsRepository(
    preferences: FakePreferencesStore(),
  );
  await repository.setEnabled(true);
  await repository.setSeconds(seconds);
  return repository;
}

/// Pumps frames, letting real async work run, until [condition] holds.
Future<void> _pumpUntil(WidgetTester tester, bool Function() condition) async {
  for (var frame = 0; frame < 40 && !condition(); frame++) {
    await tester.pump(const Duration(milliseconds: 50));
    await tester.runAsync(() async {});
  }
  expect(condition(), isTrue, reason: 'Condition never held.');
}

Future<MapStateController> _mapController(
  FakeLocationPlatformAdapter platform,
) async {
  final prefs = FakePreferencesStore();
  await prefs.write(
    key: 'tile_server_url',
    value: 'https://tiles.example.test/{z}/{x}/{y}.png',
  );

  final controller = MapStateController(
    locationService: LocationService(platformAdapter: platform),
    mapSettingsRepository: MapSettingsRepository(preferences: prefs),
  );
  return controller;
}

ActivityRecordingController _activityController(
  FakeLocationPlatformAdapter platform, {
  Future<ConnectionProfile?> Function()? activeConnectionProfile,
}) {
  final locationService = LocationService(platformAdapter: platform);
  return createTestRecordingController(
    recordingService: ActivityRecordingService(
      locationService: locationService,
      recorder: GeolocatorActivityLocationRecorder(
        store: InMemoryActiveActivityStore(),
        positions: platform.positions,
      ),
    ),
    uploadService: ActivityUploadService(
      config: const ActivityUploadConfig(endpoint: '', fieldName: ''),
    ),
    activeConnectionProfile: activeConnectionProfile,
    ownsService: true,
  );
}

/// The recording overlay with in-memory settings and a platform that does
/// nothing, for tests that are not about the recording flow.
Widget _defaultOverlay(
  BuildContext context,
  ActivityRecordingController controller, {
  required double trailingReservedWidth,
  required bool docked,
}) {
  return ActivityRecordingOverlay(
    controller: controller,
    trailingReservedWidth: trailingReservedWidth,
    docked: docked,
    createStartController: () => RecordingStartController(
      recording: controller,
      countdownSettings: StartCountdownSettingsRepository(
        preferences: FakePreferencesStore(),
      ),
      platform: FakeStartCountdownPlatform(),
      healthHeartRate: createTestHealthHeartRate(),
    ),
    readAudioAnnouncementSettings: AudioAnnouncementSettings.defaults,
    readSplitSettings: _defaultSplitSettings,
    readFavoriteActivityTypes: () => FavoriteActivityTypes.defaults.types,
    historyBuilder: _noHistory,
  );
}

SplitSettings _defaultSplitSettings() => const SplitSettings();

Widget _noHistory(BuildContext context) => const SizedBox();

class _MapTestApp extends TestMaterialApp {
  const _MapTestApp({required super.child});
}

({SensorService service, FakeSensorConnectionAdapter adapter}) _fakeSensor(
  String rememberedKey,
) {
  final adapter = FakeSensorConnectionAdapter();
  final service = SensorService(
    adapter: adapter,
    preferences: SensorPreferencesRepository(
      preferences: FakePreferencesStore(),
    ),
    rememberedKey: rememberedKey,
  );
  return (service: service, adapter: adapter);
}

/// The route's layers, in drawing order.
List<PolylineLayer> _routeLayers(WidgetTester tester) =>
    tester.widgetList<PolylineLayer>(find.byType(PolylineLayer)).toList();

Future<void> _pumpMapFrame(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

Future<void> _completeRecorderCommand(
  WidgetTester tester,
  Future<void> Function() command,
) async {
  var completed = false;
  final result = command().whenComplete(() => completed = true);
  for (var frame = 0; frame < 20 && !completed; frame++) {
    await tester.pump();
    await tester.runAsync(() async {});
  }
  expect(completed, isTrue, reason: 'Recorder command did not complete.');
  await result;
  await tester.pump();
}

double _markerHeading(WidgetTester tester) {
  final markerLayer = tester.widget<MarkerLayer>(find.byType(MarkerLayer));
  final marker = markerLayer.markers.single;
  return (marker.child as LocationMarker).heading;
}

/// The start button, found by key: its tooltip stays out of the semantics
/// tree so a screen reader does not repeat the label.
final _startButton = find.byKey(const ValueKey('activityStartButton'));
