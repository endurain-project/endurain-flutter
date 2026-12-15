import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/location/location_service.dart';
import 'package:endurain/core/location/location_types.dart';
import 'package:endurain/features/health/controllers/health_access_controller.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/settings/controllers/device_access_controller.dart';
import 'package:endurain/features/settings/models/bluetooth_access_state.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:material_ui/material_ui.dart';

class DeviceAccessScreen extends StatefulWidget {
  const DeviceAccessScreen({
    super.key,
    this.controller,
    this.locationService,
    this.healthController,
    this.createHealthController,
    required this.healthAccess,
    this.checkBluetoothAccess,
    this.requestBluetoothAccess,
    required this.healthSyncEnabled,
  }) : assert(
         controller != null || locationService != null,
         'Pass a controller or the location service to build one.',
       ),
       assert(
         healthController != null || createHealthController != null,
         'Pass a health controller or a factory for one.',
       );

  /// Injected controller (tests); otherwise one is built from
  /// [locationService] and owned by the screen.
  final DeviceAccessController? controller;
  final LocationService? locationService;

  /// Injected health controller (tests); otherwise built with
  /// [createHealthController] and owned by the screen.
  final HealthAccessController? healthController;
  final HealthAccessController Function()? createHealthController;
  final bool healthSyncEnabled;

  /// The Health access screen the Health row opens.
  final WidgetBuilder healthAccess;

  /// Read and request Bluetooth access, supplied by the composition root when
  /// the Bluetooth row is offered. Used only when this screen builds its own
  /// controller.
  final Future<BluetoothAccessState> Function()? checkBluetoothAccess;
  final Future<BluetoothAccessState> Function()? requestBluetoothAccess;

  @override
  State<DeviceAccessScreen> createState() => _DeviceAccessScreenState();
}

class _DeviceAccessScreenState extends State<DeviceAccessScreen>
    with WidgetsBindingObserver, OwnedControllers {
  late final DeviceAccessController _controller;
  late final HealthAccessController _healthController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = registerController(
      widget.controller,
      () => DeviceAccessController(
        locationService: widget.locationService!,
        checkBluetoothAccess: widget.checkBluetoothAccess,
        requestBluetoothAccess: widget.requestBluetoothAccess,
      ),
    );
    _healthController = registerController(
      widget.healthController,
      () => widget.createHealthController!(),
    );
    unawaited(_refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_refresh());
    }
  }

  Future<void> _refresh() async {
    await _controller.load();
    if (widget.healthSyncEnabled) {
      await _healthController.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AnimatedBuilder(
      animation: Listenable.merge([_controller, _healthController]),
      builder: (context, _) {
        return AdaptiveScaffold(
          title: l10n.deviceAccessTitle,
          body: RefreshIndicator.adaptive(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: readableContentPadding(context),
              children: [
                AdaptiveListSection(
                  header: l10n.deviceAccessLocationSection,
                  children: [_buildLocationTile(l10n)],
                ),
                if (_controller.hasBluetooth) ...[
                  const SizedBox(height: UIConstants.paddingStandard),
                  AdaptiveListSection(
                    header: l10n.deviceAccessBluetoothSection,
                    children: [_buildBluetoothTile(l10n)],
                  ),
                ],
                if (widget.healthSyncEnabled) ...[
                  const SizedBox(height: UIConstants.paddingStandard),
                  AdaptiveListSection(
                    header: l10n.deviceAccessHealthSection,
                    children: [_buildHealthTile(context, l10n)],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLocationTile(AppLocalizations l10n) {
    final permission = _controller.locationPermission;
    final locationEnabled = _controller.isLocationServiceEnabled;
    final status = _locationStatus(l10n, locationEnabled, permission);
    final action = _locationAction(locationEnabled, permission);

    return AdaptiveListTile(
      leading: const AdaptiveIcon(
        materialIcon: Icons.location_on_outlined,
        cupertinoIcon: CupertinoIcons.location,
      ),
      title: l10n.deviceAccessLocationTitle,
      subtitle: _controller.isLoading ? l10n.deviceAccessChecking : status,
      trailing: _controller.isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator.adaptive(strokeWidth: 2),
            )
          : null,
      onTap: _controller.isLoading ? null : action,
    );
  }

  Widget _buildBluetoothTile(AppLocalizations l10n) {
    final state = _controller.bluetoothAccess;
    return AdaptiveListTile(
      leading: const AdaptiveIcon(
        materialIcon: Icons.bluetooth,
        cupertinoIcon: CupertinoIcons.bluetooth,
      ),
      title: l10n.deviceAccessBluetoothTitle,
      subtitle: _controller.isLoading
          ? l10n.deviceAccessChecking
          : _bluetoothStatus(l10n, state),
      onTap: _controller.isLoading ? null : _bluetoothAction(state),
    );
  }

  String _bluetoothStatus(AppLocalizations l10n, BluetoothAccessState state) {
    return switch (state) {
      BluetoothAccessState.ready => l10n.deviceAccessBluetoothAllowed,
      BluetoothAccessState.off => l10n.deviceAccessBluetoothOff,
      BluetoothAccessState.notDetermined =>
        l10n.deviceAccessBluetoothNotAllowed,
      BluetoothAccessState.blocked => l10n.deviceAccessBluetoothBlocked,
      BluetoothAccessState.unavailable => l10n.deviceAccessBluetoothUnavailable,
    };
  }

  VoidCallback? _bluetoothAction(BluetoothAccessState state) {
    return switch (state) {
      BluetoothAccessState.notDetermined => _controller.requestBluetoothAccess,
      BluetoothAccessState.unavailable => null,
      BluetoothAccessState.ready ||
      BluetoothAccessState.off ||
      BluetoothAccessState.blocked => _controller.openAppSettings,
    };
  }

  Widget _buildHealthTile(BuildContext context, AppLocalizations l10n) {
    return AdaptiveListTile(
      leading: const AdaptiveIcon(
        materialIcon: Icons.monitor_heart_outlined,
        cupertinoIcon: CupertinoIcons.heart,
      ),
      title: l10n.deviceAccessHealthTitle,
      subtitle: _healthStatus(l10n),
      onTap: () async {
        await adaptivePush<void>(context, widget.healthAccess);
        await _healthController.load();
      },
    );
  }

  String _locationStatus(
    AppLocalizations l10n,
    bool locationEnabled,
    LocationAccess permission,
  ) {
    if (!locationEnabled) return l10n.deviceAccessLocationServicesOff;
    if (_controller.isLocationApproximate) {
      return l10n.deviceAccessLocationApproximate;
    }
    return switch (permission) {
      LocationAccess.always => l10n.deviceAccessLocationAlways,
      LocationAccess.whileInUse => l10n.deviceAccessLocationWhileUsing,
      LocationAccess.deniedForever => l10n.deviceAccessLocationBlocked,
      LocationAccess.denied ||
      LocationAccess.unableToDetermine => l10n.deviceAccessLocationNotAllowed,
    };
  }

  VoidCallback _locationAction(
    bool locationEnabled,
    LocationAccess permission,
  ) {
    if (!locationEnabled) return _controller.openLocationSettings;
    return switch (permission) {
      LocationAccess.denied ||
      LocationAccess.unableToDetermine => _controller.requestLocationAccess,
      LocationAccess.deniedForever ||
      LocationAccess.always ||
      LocationAccess.whileInUse => _controller.openAppSettings,
    };
  }

  String _healthStatus(AppLocalizations l10n) {
    final access = _healthController.access;
    if (access == null) return l10n.deviceAccessChecking;
    if (_healthController.error != null) {
      return l10n.deviceAccessHealthNeedsAttention;
    }
    return switch (access.sdkStatus) {
      HealthSdkStatus.unsupported => l10n.deviceAccessHealthUnavailable,
      HealthSdkStatus.needsProviderInstall => l10n.deviceAccessHealthRequired,
      HealthSdkStatus.available when access.needsRequest =>
        l10n.deviceAccessHealthNotConnected,
      HealthSdkStatus.available when access.hasMissingAccess =>
        l10n.deviceAccessHealthNeedsAttention,
      HealthSdkStatus.available => l10n.deviceAccessHealthSetUp,
    };
  }
}
