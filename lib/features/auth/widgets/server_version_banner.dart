import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/models/server_version.dart';
import 'package:endurain/features/auth/controllers/server_compatibility_controller.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a warning above [child] while the signed-in server is older than
/// this app supports, and nothing otherwise.
class ServerVersionBanner extends StatelessWidget {
  /// Wraps [child], the app's home shell, in the warning driven by
  /// [controller].
  const ServerVersionBanner({
    super.key,
    required this.controller,
    required this.child,
  });

  /// Says whether the signed-in server is older than this app supports.
  final ServerCompatibilityController controller;

  /// The app below the warning; it keeps its state as the warning comes and
  /// goes.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      child: child,
      builder: (context, child) {
        final warn = controller.unsupportedVersion != null;
        // One tree shape either way, so showing or hiding the warning does not
        // rebuild the app below (which would, for one, reset its tab).
        return Column(
          children: [
            if (warn) const _Warning(),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                // The warning already sits under the status bar.
                removeTop: warn,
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
    final message = AppLocalizations.of(context)!
        .serverVersionUnsupportedBanner(
          ServerVersion.minimumSupported.toString(),
        );
    return Material(
      color: colors.errorContainer,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(UIConstants.paddingMedium),
          child: Row(
            children: [
              AdaptiveIcon(
                materialIcon: Icons.warning_amber_rounded,
                cupertinoIcon: CupertinoIcons.exclamationmark_triangle_fill,
                color: colors.onErrorContainer,
              ),
              const SizedBox(width: UIConstants.paddingMedium),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(color: colors.onErrorContainer),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
