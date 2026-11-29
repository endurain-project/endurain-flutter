import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/widgets/activity_type_label.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

class ActivityTypePicker extends StatelessWidget {
  const ActivityTypePicker({
    super.key,
    required this.selectedType,
    required this.onChanged,
    this.enabled = true,
  });

  final ActivityType selectedType;
  final ValueChanged<ActivityType>? onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (PlatformUtils.isApplePlatform) {
      return _CupertinoActivityTypePicker(
        selectedType: selectedType,
        onChanged: onChanged,
        enabled: enabled,
        l10n: l10n,
      );
    }

    final disabled = !enabled || onChanged == null;

    // A form field, so the whole outlined box (not just the value row) opens
    // the menu: the tap target is the field's full height.
    return DropdownButtonFormField<ActivityType>(
      key: const ValueKey('activityTypePickerMaterialField'),
      initialValue: selectedType,
      isExpanded: true,
      borderRadius: BorderRadius.circular(8),
      decoration: InputDecoration(
        labelText: l10n.activityTypeLabel,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 16,
        ),
      ),
      onChanged: disabled
          ? null
          : (value) {
              if (value != null) {
                onChanged!(value);
              }
            },
      items: [
        for (final type in ActivityType.values)
          DropdownMenuItem<ActivityType>(
            value: type,
            child: Text(type.localizedLabel(l10n)),
          ),
      ],
    );
  }
}

class _CupertinoActivityTypePicker extends StatelessWidget {
  const _CupertinoActivityTypePicker({
    required this.selectedType,
    required this.onChanged,
    required this.enabled,
    required this.l10n,
  });

  final ActivityType selectedType;
  final ValueChanged<ActivityType>? onChanged;
  final bool enabled;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final borderColor = CupertinoDynamicColor.resolve(
      CupertinoColors.systemGrey3,
      context,
    );
    final textColor = CupertinoDynamicColor.resolve(
      enabled ? CupertinoColors.label : CupertinoColors.inactiveGray,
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
          onPressed: enabled && onChanged != null
              ? () => _showTypeActions(context)
              : null,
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

  Future<void> _showTypeActions(BuildContext context) async {
    final selected = await showAdaptiveChoicePicker<ActivityType>(
      context: context,
      title: l10n.activityTypeLabel,
      cancelLabel: l10n.cancel,
      selected: selectedType,
      choices: [
        for (final type in ActivityType.values)
          AdaptiveChoice(value: type, label: type.localizedLabel(l10n)),
      ],
    );

    if (selected != null) {
      onChanged!(selected);
    }
  }
}
