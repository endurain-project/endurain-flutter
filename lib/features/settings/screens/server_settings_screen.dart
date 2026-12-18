import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/utils/dialog_utils.dart';
import 'package:endurain/core/utils/error_localizations.dart';
import 'package:endurain/core/utils/server_url_resolver.dart';
import 'package:endurain/features/settings/controllers/server_settings_controller.dart';
import 'package:endurain/features/settings/repositories/server_settings_repository.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:material_ui/material_ui.dart';

class ServerSettingsScreen extends StatefulWidget {
  const ServerSettingsScreen({
    super.key,
    required this.repository,
    this.onLogout,
    this.deleteAccount,
  });

  final VoidCallback? onLogout;
  final ServerSettingsRepository repository;

  /// Builds the screen that deletes the account; the entry is hidden without
  /// it. Composed by the app, since that screen belongs to the auth feature.
  final WidgetBuilder? deleteAccount;

  @override
  State<ServerSettingsScreen> createState() => _ServerSettingsScreenState();
}

class _ServerSettingsScreenState extends State<ServerSettingsScreen>
    with OwnedControllers {
  late final ServerSettingsController _controller;

  @override
  void initState() {
    super.initState();
    // The screen always owns the controller; its seam is the repository
    // rather than the controller itself.
    _controller = registerController(
      null,
      () => ServerSettingsController(repository: widget.repository),
    );
    unawaited(_controller.load());
  }

  /// Logs out, after a confirmation; with [deleteLocalData], also deletes
  /// what this device keeps for its users.
  Future<void> _handleLogout({required bool deleteLocalData}) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await DialogUtils.showConfirmDialog(
      context,
      title: deleteLocalData
          ? l10n.logoutAndDeleteLocalData
          : l10n.logoutConfirmTitle,
      message: deleteLocalData
          ? l10n.logoutAndDeleteLocalDataConfirmMessage
          : l10n.logoutConfirmMessage,
      confirmText: deleteLocalData
          ? l10n.logoutAndDeleteLocalData
          : l10n.logout,
      isDestructive: true,
    );

    if (confirmed && mounted) {
      // The server sign-out and some local data deletes can fail; the app
      // still leaves the session and the message says what went wrong. It
      // stays signed in while the session is still on the device: a recording
      // blocked the sign-out, or secure storage could not delete the
      // credentials, which every part of the app would go on reading as the
      // account signed in.
      String? warning;
      try {
        final signedOutOfServer = deleteLocalData
            ? await _controller.logoutAndDeleteLocalData()
            : await _controller.logout();
        if (!signedOutOfServer) {
          warning = l10n.logoutServerFailedWarning;
        }
      } catch (error) {
        if (error is AppException &&
            (error.code == AppErrorCode.localDataDeleteRecordingInProgress ||
                error.code == AppErrorCode.secureStorageDeleteFailed)) {
          if (mounted) {
            await DialogUtils.showMessage(
              context,
              localizedErrorMessage(error, l10n),
            );
          }
          return;
        }
        warning = localizedErrorMessage(error, l10n);
      }
      if (warning != null && mounted) {
        await DialogUtils.showMessage(context, warning);
      }
      // Pop back to the settings screen (when still shown), then log out.
      if (mounted) {
        Navigator.pop(context);
      }
      widget.onLogout?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AdaptiveScaffold(
      title: l10n.serverSettingsTitle,
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          if (_controller.isLoading) {
            return const Center(child: AdaptiveLoadingIndicator());
          }
          return ListView(
            padding: readableContentPadding(context),
            children: [
              AdaptiveListSection(
                header: l10n.loggedIn,
                children: [
                  AdaptiveListTile(
                    title: l10n.serverUrl,
                    subtitle: _controller.serverUrl ?? l10n.notConfigured,
                  ),
                  if (ServerUrlResolver.isPlainHttp(_controller.serverUrl))
                    AdaptiveListTile(
                      key: const ValueKey('serverNotSecureTile'),
                      leading: AdaptiveIcon(
                        materialIcon: Icons.warning_amber_rounded,
                        cupertinoIcon:
                            CupertinoIcons.exclamationmark_triangle_fill,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      title: l10n.serverNotSecure,
                    ),
                  AdaptiveListTile(
                    title: l10n.username,
                    subtitle: _controller.username ?? l10n.notLoggedIn,
                  ),
                  AdaptiveListTile(
                    leading: AdaptiveIcon(
                      materialIcon: Icons.logout,
                      cupertinoIcon: CupertinoIcons.square_arrow_right,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    title: l10n.logout,
                    destructive: true,
                    onTap: () => _handleLogout(deleteLocalData: false),
                  ),
                  AdaptiveListTile(
                    leading: AdaptiveIcon(
                      materialIcon: Icons.delete_forever,
                      cupertinoIcon: CupertinoIcons.trash,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    title: l10n.logoutAndDeleteLocalData,
                    destructive: true,
                    onTap: () => _handleLogout(deleteLocalData: true),
                  ),
                  if (widget.deleteAccount case final deleteAccount?)
                    AdaptiveListTile(
                      leading: AdaptiveIcon(
                        materialIcon: Icons.person_remove,
                        cupertinoIcon:
                            CupertinoIcons.person_crop_circle_badge_xmark,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      title: l10n.deleteAccount,
                      destructive: true,
                      onTap: () => adaptivePush<void>(context, deleteAccount),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
