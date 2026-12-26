import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/services/platform/health_connect_settings_service.dart';
import 'package:endurain/core/utils/dialog_utils.dart';
import 'package:endurain/core/utils/error_localizations.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/health/controllers/health_access_controller.dart';
import 'package:endurain/features/health/models/health_access.dart';
import 'package:endurain/features/health/models/health_data_access_details.dart';
import 'package:endurain/features/health/models/health_data_kind.dart';
import 'package:endurain/features/health/models/health_sdk_status.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The one place for the app's access to Apple Health or Health Connect:
/// saving recordings, which works signed out, and importing workouts, which
/// needs an account. Both share one access request.
class HealthAccessScreen extends StatefulWidget {
  const HealthAccessScreen({
    super.key,
    this.importScreen,
    this.controller,
    this.createController,
    this.settingsService = const PlatformHealthConnectSettingsService(),
  }) : assert(
         controller != null || createController != null,
         'Pass a controller or a factory for one.',
       );

  /// The import page; null when no account is signed in, since the import
  /// uploads to a server.
  final WidgetBuilder? importScreen;

  /// Injected controller (tests); otherwise one is built with
  /// [createController] and owned by the screen.
  final HealthAccessController? controller;
  final HealthAccessController Function()? createController;

  /// Opens the Health Connect permission screen on Android, where access is
  /// changed once its dialog no longer shows. Injected in tests.
  final HealthConnectSettingsService settingsService;

  @override
  State<HealthAccessScreen> createState() => _HealthAccessScreenState();
}

class _HealthAccessScreenState extends State<HealthAccessScreen>
    with WidgetsBindingObserver, OwnedControllers {
  late final HealthAccessController _controller;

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

  /// Access is changed in the Health app or Health Connect, so it is read
  /// again on return.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_controller.isRequesting) {
      unawaited(_controller.load());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final access = _controller.access;
        return AdaptiveScaffold(
          title: l10n.healthAccessScreenTitle,
          body: access == null
              ? switch (_controller.error) {
                  null => const Center(child: AdaptiveLoadingIndicator()),
                  final error => _LoadFailedBody(
                    message: localizedErrorMessage(error, l10n),
                    onRetry: _controller.load,
                  ),
                }
              : switch (access.sdkStatus) {
                  HealthSdkStatus.unsupported => _CenteredMessage(
                    message: l10n.healthSyncUnsupported,
                  ),
                  HealthSdkStatus.needsProviderInstall => _InstallProviderBody(
                    onInstall: _controller.installHealthConnect,
                  ),
                  HealthSdkStatus.available => _buildAvailableBody(
                    l10n,
                    access,
                  ),
                },
        );
      },
    );
  }

  Widget _buildAvailableBody(AppLocalizations l10n, HealthAccess access) {
    final textTheme = Theme.of(context).textTheme;
    final importScreen = widget.importScreen;
    return RefreshIndicator.adaptive(
      onRefresh: _controller.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: readableContentPadding(context),
        children: [
          AdaptiveListSection(
            header: l10n.healthAccessSaveSection,
            children: [
              AdaptiveSwitchListTile(
                title: l10n.healthSaveToggleLabel,
                subtitle: PlatformUtils.isApplePlatform
                    ? l10n.healthSaveToggleDescriptionIos
                    : l10n.healthSaveToggleDescriptionAndroid,
                value: _controller.saveEnabled,
                onChanged: _controller.isRequesting
                    ? null
                    : (enabled) => DialogUtils.showErrorOnFailure(
                        context,
                        _controller.setSaveEnabled(enabled),
                      ),
              ),
              if (_controller.saveEnabled) ...[
                if (!access.canSave)
                  AdaptiveListTile(title: l10n.healthSaveAccessMissing),
                for (final kind in access.write.kinds)
                  _accessTile(l10n, kind, access.write),
              ],
            ],
          ),
          const SizedBox(height: UIConstants.paddingStandard),
          AdaptiveListSection(
            header: l10n.healthAccessImportSection,
            children: [
              if (importScreen == null)
                AdaptiveListTile(title: l10n.healthAccessImportSignedOut)
              else ...[
                for (final kind in access.read.kinds)
                  _accessTile(l10n, kind, access.read),
                AdaptiveListTile(
                  leading: const AdaptiveIcon(
                    materialIcon: Icons.monitor_heart,
                    cupertinoIcon: CupertinoIcons.heart,
                  ),
                  title: l10n.healthSyncSettingsTitle,
                  subtitle: l10n.healthSyncSettingsSubtitle,
                  onTap: () => adaptivePush<void>(context, importScreen),
                ),
              ],
            ],
          ),
          if (importScreen != null &&
              !access.read.canInspectIndividualPermissions)
            Padding(
              padding: const EdgeInsets.only(top: UIConstants.paddingStandard),
              child: Text(
                l10n.healthAccessReadNoticeIos,
                style: textTheme.bodyMedium,
              ),
            ),
          const SizedBox(height: UIConstants.paddingLarge),
          _buildAction(l10n, access),
          if (_controller.error case final error?) ...[
            const SizedBox(height: UIConstants.paddingSmall),
            Text(
              localizedErrorMessage(error, l10n),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  /// Asks for access while a request can still ask for something; otherwise
  /// points to where access is changed: the Health app has no page an app
  /// can open, so iOS gets directions.
  Widget _buildAction(AppLocalizations l10n, HealthAccess access) {
    if (access.needsRequest) {
      return AdaptiveButton(
        label: l10n.healthAccessAllow,
        onPressed: _controller.isRequesting ? null : _allowAccess,
      );
    }
    if (!access.read.canInspectIndividualPermissions) {
      return AdaptiveButton(
        label: l10n.healthAccessHowToChange,
        variant: AdaptiveButtonVariant.secondary,
        onPressed: () =>
            DialogUtils.showMessage(context, l10n.healthAccessHowToChangeIos),
      );
    }
    return AdaptiveButton(
      label: l10n.healthAccessOpenHealthConnect,
      variant: AdaptiveButtonVariant.secondary,
      onPressed: widget.settingsService.openPermissions,
    );
  }

  Future<void> _allowAccess() async {
    final l10n = AppLocalizations.of(context)!;
    final settingsNeeded = await _controller.requestAccess();
    if (!mounted ||
        !settingsNeeded ||
        defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    // Health Connect stops showing its dialog after two denials, so point the
    // user at the screen where access can still be allowed.
    final open = await DialogUtils.showConfirmDialog(
      context,
      title: l10n.healthAccessBlockedTitle,
      message: l10n.healthAccessBlockedMessage,
      confirmText: l10n.healthAccessOpenHealthConnect,
    );
    if (open) {
      await widget.settingsService.openPermissions();
    }
  }

  /// One kind of data the app reads or writes, with its status where the
  /// platform tells it: HealthKit never tells whether reading is allowed.
  AdaptiveListTile _accessTile(
    AppLocalizations l10n,
    HealthDataKind kind,
    HealthDataAccessDetails details,
  ) {
    return AdaptiveListTile(
      title: switch (kind) {
        HealthDataKind.workouts => l10n.healthAccessWorkouts,
        HealthDataKind.workoutRoutes => l10n.healthAccessWorkoutRoutes,
        HealthDataKind.heartRate => l10n.healthAccessHeartRate,
        HealthDataKind.distance => l10n.healthAccessDistance,
        HealthDataKind.energy => l10n.healthAccessEnergy,
      },
      subtitle: details.canInspectIndividualPermissions
          ? switch (details.statusOf(kind)) {
              HealthDataAccessStatus.allowed => l10n.healthAccessAllowed,
              HealthDataAccessStatus.needsAttention =>
                l10n.healthAccessNeedsAttention,
            }
          : l10n.healthAccessManagedBySystem,
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(child: AdaptiveEmptyStateText(message: message));
  }
}

class _LoadFailedBody extends StatelessWidget {
  const _LoadFailedBody({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(UIConstants.paddingStandard),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AdaptiveEmptyStateText(message: message),
            const SizedBox(height: UIConstants.paddingStandard),
            AdaptiveButton(
              label: AppLocalizations.of(context)!.tryAgain,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

class _InstallProviderBody extends StatelessWidget {
  const _InstallProviderBody({required this.onInstall});

  final VoidCallback onInstall;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(UIConstants.paddingStandard),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.monitor_heart_outlined, size: 48),
            const SizedBox(height: UIConstants.paddingStandard),
            AdaptiveEmptyStateText(
              message: l10n.healthSyncInstallProviderDescription,
            ),
            AdaptiveButton(
              label: l10n.healthSyncInstallProvider,
              onPressed: onInstall,
            ),
          ],
        ),
      ),
    );
  }
}
