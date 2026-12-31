import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// A row of a health list or form: what it is about, and its value at the end.
class HealthValueTile extends StatelessWidget {
  const HealthValueTile({
    super.key,
    required this.title,
    this.value,
    this.subtitle,
    this.leading,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AdaptiveListTile(
      title: title,
      subtitle: subtitle,
      leading: leading,
      onTap: onTap,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: UIConstants.paddingCompact,
        children: [
          if (value case final value?)
            Text(value, style: Theme.of(context).textTheme.titleSmall),
          if (onTap != null && PlatformUtils.isApplePlatform)
            const CupertinoListTileChevron(),
        ],
      ),
    );
  }
}
