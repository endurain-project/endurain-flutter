import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/widgets/activity_type_label.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// Asks the user to pick one of every [ActivityType], grouped by sport, with
/// [selected] marked. Resolves to `null` when dismissed.
Future<ActivityType?> showAllActivityTypesPicker(
  BuildContext context, {
  required ActivityType selected,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showAdaptiveChoicePicker<ActivityType>(
    context: context,
    title: l10n.activityTypeLabel,
    cancelLabel: l10n.cancel,
    selected: selected,
    choices: [
      for (final type in ActivityType.values)
        AdaptiveChoice(
          value: type,
          label: type.localizedLabel(l10n),
          sectionTitle: type.group.localizedLabel(l10n),
        ),
    ],
  );
}

/// A field that shows the selected [ActivityType] and opens the favorite
/// types, with "More activities" leading to every type grouped by sport, to
/// change it.
class ActivityTypePicker extends StatelessWidget {
  const ActivityTypePicker({
    super.key,
    required this.selectedType,
    required this.readFavoriteTypes,
    required this.onChanged,
    this.enabled = true,
  });

  final ActivityType selectedType;

  /// The favorite types, read each time the picker opens so a change made in
  /// Settings shows the next time.
  final List<ActivityType> Function() readFavoriteTypes;

  final ValueChanged<ActivityType>? onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onSelected = enabled ? onChanged : null;
    final open = onSelected == null
        ? null
        : () async {
            final choice = await showAdaptiveChoicePicker<_PickerChoice>(
              context: context,
              title: l10n.activityTypeLabel,
              cancelLabel: l10n.cancel,
              selected: _PickerChoice(selectedType),
              choices: [
                for (final type in readFavoriteTypes())
                  AdaptiveChoice(
                    value: _PickerChoice(type),
                    label: type.localizedLabel(l10n),
                  ),
                AdaptiveChoice(
                  value: const _PickerChoice(null),
                  label: l10n.activityTypeMore,
                ),
              ],
            );
            if (choice == null || !context.mounted) {
              return;
            }
            final selected =
                choice.type ??
                await showAllActivityTypesPicker(
                  context,
                  selected: selectedType,
                );
            if (selected != null) {
              onSelected(selected);
            }
          };

    if (PlatformUtils.isApplePlatform) {
      return _CupertinoActivityTypeField(
        selectedType: selectedType,
        onPressed: open,
        l10n: l10n,
      );
    }

    // The whole outlined box (not just the value row) opens the list: the tap
    // target is the field's full height.
    return Semantics(
      button: true,
      enabled: open != null,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: open,
        child: InputDecorator(
          key: const ValueKey('activityTypePickerMaterialField'),
          isEmpty: false,
          decoration: InputDecoration(
            labelText: l10n.activityTypeLabel,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 16,
            ),
            enabled: open != null,
            suffixIcon: const Icon(Icons.arrow_drop_down),
          ),
          child: Text(
            selectedType.localizedLabel(l10n),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}

class _CupertinoActivityTypeField extends StatelessWidget {
  const _CupertinoActivityTypeField({
    required this.selectedType,
    required this.onPressed,
    required this.l10n,
  });

  final ActivityType selectedType;
  final VoidCallback? onPressed;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final borderColor = CupertinoDynamicColor.resolve(
      CupertinoColors.systemGrey3,
      context,
    );
    final textColor = CupertinoDynamicColor.resolve(
      onPressed != null ? CupertinoColors.label : CupertinoColors.inactiveGray,
      context,
    );

    return Semantics(
      button: true,
      label: l10n.activityTypeLabel,
      value: selectedType.localizedLabel(l10n),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: borderColor),
          borderRadius: BorderRadius.circular(8),
        ),
        child: CupertinoButton(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          onPressed: onPressed,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.activityTypeLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      selectedType.localizedLabel(l10n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: textColor),
                    ),
                  ],
                ),
              ),
              Icon(CupertinoIcons.chevron_down, color: textColor, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

/// An entry of the favorites list: a favorite type, or "More activities"
/// when [type] is `null`.
class _PickerChoice {
  const _PickerChoice(this.type);

  final ActivityType? type;

  @override
  bool operator ==(Object other) =>
      other is _PickerChoice && other.type == type;

  @override
  int get hashCode => type.hashCode;
}
