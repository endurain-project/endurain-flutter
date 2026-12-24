import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/widgets/activity_type_picker.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The idle state's controls: the activity type picker beside the start
/// button.
class ActivityIdleStartControls extends StatelessWidget {
  /// Height of the picker and the start button.
  static const double controlHeight = 56;

  const ActivityIdleStartControls({
    super.key,
    required this.selectedActivityType,
    required this.readFavoriteActivityTypes,
    required this.onActivityTypeChanged,
    required this.onStart,
  });

  final ActivityType selectedActivityType;

  /// The favorite activity types the picker lists first
  /// ([ActivityTypePicker.readFavoriteTypes]).
  final List<ActivityType> Function() readFavoriteActivityTypes;

  final ValueChanged<ActivityType>? onActivityTypeChanged;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // At least the standard control height, and taller when large text
          // needs it, with the start button matching the picker's height.
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: ActivityIdleStartControls.controlHeight,
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ActivityTypePicker(
                      selectedType: selectedActivityType,
                      readFavoriteTypes: readFavoriteActivityTypes,
                      onChanged: onActivityTypeChanged,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StartActivityIconButton(
                    onPressed: onStart,
                    label: l10n.activityStart,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StartActivityIconButton extends StatelessWidget {
  const _StartActivityIconButton({
    required this.onPressed,
    required this.label,
  });

  final VoidCallback? onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    final button = PlatformUtils.isApplePlatform
        ? CupertinoButton(
            key: const ValueKey('activityStartButton'),
            padding: EdgeInsets.zero,
            borderRadius: BorderRadius.circular(8),
            color: CupertinoTheme.of(context).primaryColor,
            disabledColor: CupertinoColors.quaternarySystemFill,
            onPressed: onPressed,
            child: Icon(
              CupertinoIcons.play_arrow,
              color: onPressed == null
                  ? CupertinoColors.inactiveGray
                  : CupertinoTheme.of(context).primaryContrastingColor,
              size: 26,
              semanticLabel: label,
            ),
          )
        : FilledButton(
            key: const ValueKey('activityStartButton'),
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              fixedSize: const Size.square(
                ActivityIdleStartControls.controlHeight,
              ),
              minimumSize: const Size.square(
                ActivityIdleStartControls.controlHeight,
              ),
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Icon(
              Icons.play_arrow,
              color: Theme.of(context).colorScheme.onPrimary,
              size: 28,
              semanticLabel: label,
            ),
          );

    return Tooltip(
      message: label,
      // The icon's semanticLabel names the button itself; wrapping it in a
      // separate Semantics node would leave the real button unlabeled, and
      // the tooltip would repeat the label.
      excludeFromSemantics: true,
      child: SizedBox.square(
        dimension: ActivityIdleStartControls.controlHeight,
        child: button,
      ),
    );
  }
}
