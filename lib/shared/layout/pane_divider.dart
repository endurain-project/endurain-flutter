import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

/// The line between two side-by-side panes of a large-screen layout.
class PaneDivider extends StatelessWidget {
  const PaneDivider({super.key});

  @override
  Widget build(BuildContext context) {
    if (PlatformUtils.isApplePlatform) {
      return SizedBox(
        width: 0.5,
        child: ColoredBox(
          color: CupertinoDynamicColor.resolve(
            CupertinoColors.separator,
            context,
          ),
        ),
      );
    }
    return const VerticalDivider(width: 1);
  }
}
