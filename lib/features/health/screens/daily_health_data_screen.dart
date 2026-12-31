import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/services/platform/health_connect_settings_service.dart';
import 'package:endurain/core/utils/dialog_utils.dart';
import 'package:endurain/core/utils/error_localizations.dart';
import 'package:endurain/features/health/controllers/daily_health_data_controller.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/features/health/widgets/health_data_available_view.dart';
import 'package:endurain/features/health/widgets/health_data_import_bar.dart';
import 'package:endurain/features/health/widgets/health_data_imported_view.dart';
import 'package:endurain/features/health/widgets/health_data_setup_view.dart';
import 'package:endurain/features/health/widgets/health_message_body.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:material_ui/material_ui.dart';

/// Imports daily health data (steps, sleep, weight and water) from Apple
/// Health or Health Connect: chooses what, shows what is new before it is
/// sent, and what was sent.
class DailyHealthDataScreen extends StatefulWidget {
  const DailyHealthDataScreen({
    super.key,
    required this.onSignInAgain,
    this.controller,
    this.createController,
    this.settingsService = const PlatformHealthConnectSettingsService(),
  }) : assert(
         controller != null || createController != null,
         'Pass a controller or a factory for one.',
       );

  /// Ends the session, keeps what is on this phone, and opens the sign-in.
  /// Throws `AppException` when the session cannot be ended.
  final Future<void> Function() onSignInAgain;

  /// Injected controller (tests); otherwise one is built with
  /// [createController] and owned by the screen.
  final DailyHealthDataController? controller;
  final DailyHealthDataController Function()? createController;

  /// Opens the Health Connect permission screen, where access is allowed once
  /// Health Connect no longer asks. Injected in tests.
  final HealthConnectSettingsService settingsService;

  @override
  State<DailyHealthDataScreen> createState() => _DailyHealthDataScreenState();
}

class _DailyHealthDataScreenState extends State<DailyHealthDataScreen>
    with WidgetsBindingObserver, OwnedControllers {
  late final DailyHealthDataController _controller;
  bool _isSigningOut = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = registerController(
      widget.controller,
      () => widget.createController!(),
    );
    unawaited(_controller.load());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_controller.recheckAccess());
    }
  }

  Future<void> _signInAgain() async {
    setState(() => _isSigningOut = true);
    try {
      await widget.onSignInAgain();
      // A guest has nothing to import; whoever returns signed in opens it anew.
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      await DialogUtils.showMessage(
        context,
        localizedErrorMessage(error, AppLocalizations.of(context)!),
      );
    } finally {
      if (mounted) setState(() => _isSigningOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AdaptiveScaffold(
      title: l10n.healthDataTitle,
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => _buildBody(l10n),
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_controller.isLoading) {
      return const Center(child: AdaptiveLoadingIndicator());
    }
    if (_controller.loadError case final error?) {
      return HealthMessageBody(
        messages: [localizedErrorMessage(error, l10n)],
        action: AdaptiveButton(
          label: l10n.activityHistoryRefresh,
          onPressed: _controller.load,
        ),
      );
    }
    switch (_controller.platform) {
      case HealthSdkStatus.unsupported:
        return HealthMessageBody(messages: [l10n.healthSyncUnsupported]);
      case HealthSdkStatus.needsProviderInstall:
        return HealthMessageBody(
          icon: const AdaptiveIcon(
            materialIcon: Icons.monitor_heart_outlined,
            cupertinoIcon: CupertinoIcons.heart,
            size: 48,
          ),
          messages: [l10n.healthDataInstallDescription],
          action: AdaptiveButton(
            label: l10n.healthSyncInstallProvider,
            onPressed: _controller.installHealthConnect,
          ),
        );
      case HealthSdkStatus.available:
        break;
    }
    if (!_controller.status.isSetUp) {
      return HealthDataSetupView(controller: _controller);
    }
    if (_controller.status.error?.code ==
        AppErrorCode.healthDataAppIdentityRequired) {
      return _buildSignIn(l10n);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(UIConstants.paddingStandard),
          child: AdaptiveSegmentedControl<DailyHealthDataView>(
            labels: {
              DailyHealthDataView.available: l10n.healthSyncViewAvailable,
              DailyHealthDataView.imported: l10n.healthSyncViewImported,
            },
            selected: _controller.view,
            onChanged: _controller.selectView,
          ),
        ),
        Expanded(
          child: switch (_controller.view) {
            DailyHealthDataView.available => HealthDataAvailableView(
              controller: _controller,
              onOpenHealthConnect: widget.settingsService.openPermissions,
            ),
            DailyHealthDataView.imported => HealthDataImportedView(
              controller: _controller,
            ),
          },
        ),
        HealthDataImportBar(controller: _controller),
      ],
    );
  }

  /// The server takes health data only from a session that named its app when
  /// it began, which only a new sign-in can do.
  Widget _buildSignIn(AppLocalizations l10n) {
    return HealthMessageBody(
      icon: const AdaptiveIcon(
        materialIcon: Icons.login,
        cupertinoIcon: Icons.login,
        size: 48,
      ),
      title: l10n.healthDataSignInTitle,
      messages: [l10n.healthDataSignInMessage, l10n.healthDataSignInKeepsData],
      action: AdaptiveButton(
        label: l10n.healthDataSignInButton,
        onPressed: _isSigningOut ? null : _signInAgain,
        expand: true,
      ),
    );
  }
}
