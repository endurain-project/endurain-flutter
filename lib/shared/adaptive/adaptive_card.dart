import 'package:endurain/core/theme/app_theme_tokens.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

/// A card for content that is not a list of rows, such as a chart or a
/// number.
class AdaptiveCard extends StatelessWidget {
  const AdaptiveCard({
    super.key,
    required this.child,
    this.onTap,
    this.selected = false,
  });

  final Widget child;

  /// Makes the whole card a button.
  final VoidCallback? onTap;

  /// Whether this card is the one whose content is shown beside it.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final onTap = this.onTap;
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: selected
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppThemeTokens.radiusCard),
              side: BorderSide(
                color: colors.primary,
                width: AppThemeTokens.focusedBorderWidth,
              ),
            )
          : null,
      child: onTap == null
          ? child
          // One button that reads everything on the card.
          : MergeSemantics(
              child: Semantics(
                button: true,
                selected: selected,
                child: PlatformUtils.isApplePlatform
                    ? GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onTap,
                        child: child,
                      )
                    : InkWell(onTap: onTap, child: child),
              ),
            ),
    );
  }
}
