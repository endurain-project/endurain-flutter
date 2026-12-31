import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/shared/adaptive/adaptive_icon.dart';
import 'package:material_ui/material_ui.dart';

/// An icon button with the size of a title bar's, for the bar itself
/// (`AdaptiveScaffold.actions`) and for the head of a card.
class AdaptiveBarButton extends StatelessWidget {
  const AdaptiveBarButton({
    super.key,
    required this.label,
    required this.materialIcon,
    required this.cupertinoIcon,
    required this.onPressed,
  });

  /// What the button does, for screen readers and the Material tooltip.
  final String label;
  final IconData materialIcon;
  final IconData cupertinoIcon;

  /// Disabled when `null`.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final icon = AdaptiveIcon(
      materialIcon: materialIcon,
      cupertinoIcon: cupertinoIcon,
    );
    if (PlatformUtils.isApplePlatform) {
      return CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        child: Semantics(label: label, child: icon),
      );
    }
    return IconButton(tooltip: label, onPressed: onPressed, icon: icon);
  }
}
