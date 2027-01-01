import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/models/server_version.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/auth/controllers/auth_session_controller.dart';
import 'package:endurain/features/auth/controllers/server_compatibility_controller.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a strip above [child] about the server: a warning while the
/// signed-in server is older than this app supports, a notice when the server
/// ended the session, a hint to sign in while no server is signed in, and
/// nothing otherwise.
class ServerBanner extends StatefulWidget {
  /// Wraps [child], the app's home shell, in the strip driven by [session]
  /// and [compatibility].
  const ServerBanner({
    super.key,
    required this.session,
    required this.compatibility,
    required this.onSignIn,
    required this.child,
  });

  /// Says whether a server is signed in.
  final AuthSessionController session;

  /// Says whether the signed-in server is older than this app supports.
  final ServerCompatibilityController compatibility;

  /// Opens sign-in, from a tap on the hint.
  final VoidCallback onSignIn;

  /// The app below the strip; it keeps its state as the strip comes and goes.
  final Widget child;

  @override
  State<ServerBanner> createState() => _ServerBannerState();
}

class _ServerBannerState extends State<ServerBanner> {
  /// Lives as long as the home shell, so a hint the user hid stays hidden
  /// until the app next starts.
  bool _hintDismissed = false;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.session, widget.compatibility]),
      child: widget.child,
      builder: (context, child) {
        final l10n = AppLocalizations.of(context)!;
        final session = widget.session;
        final strip = widget.compatibility.unsupportedVersion != null
            ? const _Warning()
            : session.isGuest && session.sessionExpired
            ? _SignInHint(
                message: l10n.errorSessionExpired,
                onSignIn: widget.onSignIn,
                onDismiss: () {
                  // The plain hint would take its place; hide both.
                  setState(() => _hintDismissed = true);
                  session.dismissSessionExpired();
                },
              )
            : session.isGuest && !_hintDismissed
            ? _SignInHint(
                message: l10n.serverSignInHintBanner,
                onSignIn: widget.onSignIn,
                onDismiss: () => setState(() => _hintDismissed = true),
              )
            : null;
        // One tree shape either way, so showing or hiding the strip does not
        // rebuild the app below (which would, for one, reset its tab).
        return Column(
          children: [
            ?strip,
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                // The strip already sits under the status bar.
                removeTop: strip != null,
                child: child!,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Warning extends StatelessWidget {
  const _Warning();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return _Strip(
      background: colors.errorContainer,
      foreground: colors.onErrorContainer,
      materialIcon: Icons.warning_amber_rounded,
      cupertinoIcon: CupertinoIcons.exclamationmark_triangle_fill,
      message: AppLocalizations.of(context)!.serverVersionUnsupportedBanner(
        ServerVersion.minimumSupported.toString(),
      ),
    );
  }
}

class _SignInHint extends StatelessWidget {
  const _SignInHint({
    required this.message,
    required this.onSignIn,
    required this.onDismiss,
  });

  final String message;
  final VoidCallback onSignIn;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final dismissIcon = PlatformUtils.isApplePlatform
        ? CupertinoButton(
            padding: EdgeInsets.zero,
            minimumSize: const Size.square(32),
            onPressed: onDismiss,
            child: Icon(
              CupertinoIcons.xmark,
              color: colors.onSecondaryContainer,
            ),
          )
        : IconButton(
            onPressed: onDismiss,
            color: colors.onSecondaryContainer,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.close),
          );
    return _Strip(
      background: colors.secondaryContainer,
      foreground: colors.onSecondaryContainer,
      materialIcon: Icons.info_outline,
      cupertinoIcon: CupertinoIcons.info_circle,
      message: message,
      onTap: onSignIn,
      trailing: Tooltip(
        message: l10n.serverSignInHintDismiss,
        child: dismissIcon,
      ),
    );
  }
}

/// A full-width coloured strip under the status bar with an icon and a
/// message.
class _Strip extends StatelessWidget {
  const _Strip({
    required this.background,
    required this.foreground,
    required this.materialIcon,
    required this.cupertinoIcon,
    required this.message,
    this.onTap,
    this.trailing,
  });

  final Color background;
  final Color foreground;
  final IconData materialIcon;
  final IconData cupertinoIcon;
  final String message;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      child: InkWell(
        onTap: onTap,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.all(UIConstants.paddingMedium),
            child: Row(
              children: [
                AdaptiveIcon(
                  materialIcon: materialIcon,
                  cupertinoIcon: cupertinoIcon,
                  color: foreground,
                ),
                const SizedBox(width: UIConstants.paddingMedium),
                Expanded(
                  child: Text(message, style: TextStyle(color: foreground)),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
