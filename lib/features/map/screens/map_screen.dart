import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/map_constants.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/location/location_service.dart';
import 'package:endurain/core/location/location_settings.dart';
import 'package:endurain/core/services/map_settings_repository.dart';
import 'package:endurain/core/services/platform/url_launcher_service.dart';
import 'package:endurain/features/activity/controllers/activity_recording_controller.dart';
import 'package:endurain/features/map/controllers/map_sensor_controller.dart';
import 'package:endurain/features/map/controllers/map_state_controller.dart';
import 'package:endurain/features/map/widgets/location_marker.dart';
import 'package:endurain/features/map/widgets/map_sensor_indicators.dart';
import 'package:endurain/features/sensors/models/sensor_measurement.dart';
import 'package:endurain/features/sensors/services/sensor_service.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/pane_divider.dart';
import 'package:endurain/shared/map/map_tile_layer.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({
    super.key,
    required this.activityController,
    required this.recordingOverlayBuilder,
    required this.urlLauncher,
    this.controller,
    this.locationService,
    this.mapSettings,
    this.sensorServices = const {},
    this.sensorControllers,
    this.recoverActiveRecordingOnOpen = false,
  }) : assert(
         controller != null || (locationService != null && mapSettings != null),
         'Pass a controller, or the location service and map settings to '
         'build one.',
       );

  /// The app-lifetime recording the map draws and the overlay drives. The map
  /// only observes it.
  final ActivityRecordingController activityController;

  /// Builds the recording UI, so the map does not depend on the activity
  /// feature's widgets. It floats over the map, keeping
  /// `trailingReservedWidth` free for the location button, or on a wide
  /// window fills a panel docked beside the map when `docked` is set.
  final Widget Function(
    BuildContext context,
    ActivityRecordingController controller, {
    required double trailingReservedWidth,
    required bool docked,
  })
  recordingOverlayBuilder;

  /// Injected controller (tests); otherwise one is built from
  /// [locationService] and [mapSettings] and owned by the screen.
  final MapStateController? controller;
  final LocationService? locationService;
  final MapSettingsRepository? mapSettings;

  /// Opens the tile attribution link.
  final UrlLauncherService urlLauncher;

  /// The sensor coordinators the top-of-map indicators show, one controller
  /// each.
  final Map<SensorMeasurementKind, SensorService> sensorServices;

  /// Injected per-kind controllers (tests); a kind without one gets a
  /// controller built from its entry in [sensorServices].
  final Map<SensorMeasurementKind, MapSensorController>? sensorControllers;

  /// Whether opening the map resumes a recording that was interrupted (the
  /// app was killed mid-activity). The real app's map does; a map shown
  /// beside a stub controller must not.
  final bool recoverActiveRecordingOnOpen;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen>
    with OwnedControllers, WidgetsBindingObserver {
  static const double _activityOverlayTrailingReservedWidth =
      LocationMarkerConstants.buttonSize +
      LocationMarkerConstants.buttonOuterPadding * 2;

  final MapController _mapController = MapController();
  final GlobalKey _recordingOverlayKey = GlobalKey();
  late final MapStateController _controller;
  late final ActivityRecordingController _activityController;
  late final Map<SensorMeasurementKind, MapSensorController> _sensorControllers;
  LatLng? _lastFollowedLocation;
  bool _centeredInitialLocation = false;

  // What the map layers were last built from. The recording controller
  // notifies every second for the elapsed time, which only the stats overlay
  // shows, so the map rebuilds only when one of these changes.
  Object? _builtTrack;
  bool _builtIsActive = false;
  bool _builtShowsStats = true;

  List<Widget> _routeLayers = const [];
  Object? _routeLayersSource;

  /// The layer of every route chunk but the last, and the chunks it draws. A
  /// layer projects all its lines again whenever its widget changes, so this
  /// one is kept while its chunks are the same: a new GPS point only replaces
  /// the layer of the last chunk, however long the route is.
  List<List<LatLng>> _finishedChunks = const [];
  Widget? _finishedLayer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = registerController(
      widget.controller,
      _createController,
      onChanged: _handleControllerChanged,
    );
    _activityController = observeController(
      widget.activityController,
      onChanged: _handleRecordingChanged,
    );
    _rememberBuiltTrack();
    final injectedSensorControllers = widget.sensorControllers;
    final sensorServices = widget.sensorServices;
    _sensorControllers = {
      for (final kind in {
        ...sensorServices.keys,
        ...?injectedSensorControllers?.keys,
      })
        kind: registerController(
          injectedSensorControllers?[kind],
          () => MapSensorController(service: sensorServices[kind]!, kind: kind),
        ),
    };
    // Reconnect any remembered sensors on map open so the user does not have to
    // visit the Sensors screen first; drives the top-of-map indicators (one
    // pill per connected/searching sensor).
    for (final controller in _sensorControllers.values) {
      unawaited(controller.initialize());
    }
    unawaited(_controller.initialize());
    if (widget.recoverActiveRecordingOnOpen) {
      unawaited(_activityController.recoverActiveRecording());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // OwnedControllers.dispose() (via super) tears down the registered
    // controllers; the MapController is owned directly here, so dispose it too.
    _mapController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Off on a hidden tab and under a full-screen page.
    _controller.setMapVisible(TickerMode.valuesOf(context).enabled);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // No map is visible in the background, so the map's own position stream
    // (separate from the native recorder) is paused until the app returns.
    switch (state) {
      case AppLifecycleState.resumed:
        _controller.setAppInForeground(true);
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        _controller.setAppInForeground(false);
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  MapStateController _createController() {
    return MapStateController(
      locationService: widget.locationService!,
      mapSettingsRepository: widget.mapSettings!,
    );
  }

  void _handleControllerChanged() {
    if (!mounted) {
      return;
    }

    _controller.setRecordingActive(_activityController.state.isActive);
    setState(_rememberBuiltTrack);
    _syncMapToLocationState();
  }

  void _handleRecordingChanged() {
    if (!mounted) {
      return;
    }
    final state = _activityController.state;
    final mapChanged =
        !identical(state.track, _builtTrack) ||
        state.isActive != _builtIsActive ||
        _activityController.showsStats != _builtShowsStats;
    if (mapChanged) {
      _handleControllerChanged();
    }
  }

  void _rememberBuiltTrack() {
    final state = _activityController.state;
    _builtTrack = state.track;
    _builtIsActive = state.isActive;
    _builtShowsStats = _activityController.showsStats;
  }

  /// Whether the large recording stats cover the map, in a window too narrow
  /// to dock them beside it.
  bool get _statsCoverMap => _activityController.showsStats;

  void _syncMapToLocationState() {
    if (!_shouldShowLocationMarker) {
      return;
    }

    final displayLocation = _displayLocation;

    if (!_centeredInitialLocation) {
      _centeredInitialLocation = true;
      _lastFollowedLocation = displayLocation;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _mapController.move(displayLocation, MapConstants.initialLoadZoom);
      });
      return;
    }

    if (!_controller.isLocationLocked ||
        _lastFollowedLocation == displayLocation) {
      return;
    }

    _lastFollowedLocation = displayLocation;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mapController.move(displayLocation, _mapController.camera.zoom);
    });
  }

  /// Toggle location lock
  void _toggleLocationLock() {
    _controller.toggleLocationLock();

    // If locking, center on current position
    if (_controller.isLocationLocked && _shouldShowLocationMarker) {
      _mapController.moveAndRotate(
        _displayLocation,
        _mapController.camera.zoom,
        0,
      );
    }
  }

  /// Handle map movement by user - unlock location
  void _onMapMoved() {
    _controller.unlockLocation();
  }

  /// Build map options with common configuration
  MapOptions _buildMapOptions() {
    return MapOptions(
      initialCenter: _controller.currentLocation,
      initialZoom: MapConstants.defaultZoom,
      minZoom: MapConstants.minZoom,
      maxZoom: MapConstants.maxZoom,
      onPositionChanged: (position, hasGesture) {
        // Only unlock if user manually moved the map
        if (hasGesture) {
          _onMapMoved();
        }
      },
    );
  }

  /// Build map layers (tile + marker)
  List<Widget> _buildMapLayers(BuildContext context) {
    return [
      ...buildMapTileLayers(
        tileServerUrl: _controller.tileServerUrl,
        attribution: _controller.tileAttribution,
        urlLauncher: widget.urlLauncher,
      ),
      ..._buildRouteLayers(),
      if (_shouldShowLocationMarker)
        MarkerLayer(
          markers: [
            Marker(
              point: _displayLocation,
              width: LocationMarkerConstants.markerSize,
              height: LocationMarkerConstants.markerSize,
              alignment: Alignment.center,
              child: LocationMarker(heading: _displayHeading),
            ),
          ],
        ),
    ];
  }

  List<Widget> _buildRouteLayers() {
    final route = _activityController.state.track.route;
    if (identical(route, _routeLayersSource)) {
      return _routeLayers;
    }
    _routeLayersSource = route;
    final finished = [if (route.isNotEmpty) ...route.take(route.length - 1)];
    if (!listEquals(finished, _finishedChunks)) {
      _finishedChunks = finished;
      _finishedLayer = _routeLayer(finished);
    }
    return _routeLayers = [
      ?_finishedLayer,
      ?_routeLayer(route.skip(finished.length)),
    ];
  }

  /// A layer drawing [chunks], or `null` when none has a line to draw yet.
  Widget? _routeLayer(Iterable<List<LatLng>> chunks) {
    final polylines = [
      for (final chunk in chunks)
        if (chunk.length > 1)
          Polyline(
            points: chunk,
            strokeWidth: ActivityRouteConstants.strokeWidth,
            color: LocationMarkerConstants.activityBlue,
          ),
    ];
    return polylines.isEmpty ? null : PolylineLayer(polylines: polylines);
  }

  bool get _shouldShowLocationMarker {
    return _controller.hasLocationPermission ||
        _activityController.state.track.lastPoint != null;
  }

  LatLng get _displayLocation {
    final lastPoint = _activityController.state.track.lastPoint;
    if (lastPoint == null) {
      return _controller.currentLocation;
    }
    return LatLng(lastPoint.latitude, lastPoint.longitude);
  }

  double get _displayHeading {
    final lastPoint = _activityController.state.track.lastPoint;
    if (lastPoint == null) {
      return _controller.heading;
    }
    return lastPoint.headingDegrees ?? _controller.heading;
  }

  /// The map with its layers, status and, unless [docked] beside it, the
  /// floating recording controls.
  Widget _buildMapStack(BuildContext context, {required bool docked}) {
    final statsCoverMap = !docked && _statsCoverMap;
    return Stack(
      children: [
        Semantics(
          container: true,
          label: AppLocalizations.of(context)!.mapSemanticsLabel,
          child: FlutterMap(
            mapController: _mapController,
            options: _buildMapOptions(),
            children: _buildMapLayers(context),
          ),
        ),
        if (_controller.isLoadingLocation)
          const Center(child: AdaptiveLoadingIndicator()),
        if (!_activityController.state.isActive)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(
                  LocationMarkerConstants.buttonOuterPadding,
                ),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ListenableBuilder(
                    listenable: Listenable.merge(
                      _sensorControllers.values.toList(),
                    ),
                    builder: (context, _) => MapSensorIndicators(
                      controllers: _sensorControllers.values.toList(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (!docked)
          // Floats just above the tile credit, which the bottom-left controls
          // would otherwise cover; the stats view covers the credit too.
          Padding(
            padding: EdgeInsets.only(
              bottom: statsCoverMap ? 0 : MapAttributionConstants.controlsLift,
            ),
            child: _recordingOverlay(context, docked: false),
          ),
      ],
    );
  }

  /// The recording UI, keyed so it keeps its state (a start flow in progress)
  /// when a resize moves it between the map and the docked panel.
  Widget _recordingOverlay(BuildContext context, {required bool docked}) {
    return KeyedSubtree(
      key: _recordingOverlayKey,
      child: widget.recordingOverlayBuilder(
        context,
        _activityController,
        trailingReservedWidth: docked
            ? 0
            : _activityOverlayTrailingReservedWidth,
        docked: docked,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    _activityController.configureBackgroundTracking(
      BackgroundLocationConfig(
        notificationTitle: l10n.activityTrackingNotificationTitle,
        notificationText: l10n.activityTrackingNotificationText,
      ),
    );

    // On a wide window the recording UI is docked beside the map. The map
    // keeps its place in the tree either way, so a resize (an unfolded or
    // rotated device) never rebuilds it. The scaffold's body spans its full
    // width, so measuring the scaffold measures the body.
    return LayoutBuilder(
      builder: (context, constraints) {
        final docked = constraints.maxWidth >= UIConstants.twoPaneMinWidth;
        final statsCoverMap = !docked && _statsCoverMap;
        return AdaptiveScaffold(
          safeArea: false,
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (docked) ...[
                SizedBox(
                  width: UIConstants.listPaneWidth,
                  child: _recordingOverlay(context, docked: true),
                ),
                const PaneDivider(),
              ],
              Expanded(
                key: const ValueKey('mapPane'),
                child: _buildMapStack(context, docked: docked),
              ),
            ],
          ),
          // Lifted over the tile credit like the floating recording
          // controls, so their bottom edges stay level. Docked, nothing floats
          // over the credit and the button keeps its corner.
          floatingActionButton: statsCoverMap
              ? null
              : Padding(
                  padding: EdgeInsets.only(
                    bottom: docked ? 0 : MapAttributionConstants.controlsLift,
                  ),
                  child: AdaptiveFloatingActionButton(
                    onPressed: _toggleLocationLock,
                    tooltip: l10n.myLocation,
                    materialIcon: _controller.isLocationLocked
                        ? Icons.my_location
                        : Icons.location_searching,
                    cupertinoIcon: _controller.isLocationLocked
                        ? CupertinoIcons.location_solid
                        : CupertinoIcons.location,
                  ),
                ),
        );
      },
    );
  }
}
