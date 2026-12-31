import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

/// A small button for one of a few quick choices beside each other.
class AdaptiveChip extends StatelessWidget {
  const AdaptiveChip({
    super.key,
    required this.label,
    required this.onPressed,
    this.semanticLabel,
  });

  final String label;

  /// Read by screen readers instead of [label].
  final String? semanticLabel;

  /// Disabled when `null`.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final text = Text(label, semanticsLabel: semanticLabel);
    if (PlatformUtils.isApplePlatform) {
      return CupertinoButton.tinted(
        sizeStyle: CupertinoButtonSize.medium,
        padding: const EdgeInsets.symmetric(
          horizontal: UIConstants.paddingStandard,
        ),
        onPressed: onPressed,
        child: text,
      );
    }
    return ActionChip(label: text, onPressed: onPressed);
  }
}
