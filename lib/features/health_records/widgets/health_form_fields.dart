import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/features/health_records/widgets/health_day_tile.dart';
import 'package:endurain/features/health_records/widgets/health_input.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/state/health_value_formatter_scope.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Types a [HealthNumberInput].
class HealthNumberField extends StatelessWidget {
  const HealthNumberField({
    super.key,
    required this.input,
    required this.label,
    required this.lowest,
    required this.highest,
    this.isRequired = false,
    this.autofocus = false,
    this.helper,
    this.onChanged,
  });

  final HealthNumberInput input;

  /// Without the unit.
  final String label;

  /// What the server takes, in its unit.
  final double lowest;
  final double highest;
  final bool isRequired;
  final bool autofocus;
  final String? helper;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isWhole = input.quantity.isWhole;
    return AdaptiveTextFormField(
      label: input.labelWithUnit(l10n, label),
      controller: input.controller,
      autofocus: autofocus,
      helper: helper,
      keyboardType: TextInputType.numberWithOptions(decimal: !isWhole),
      inputFormatters: [
        if (isWhole)
          FilteringTextInputFormatter.digitsOnly
        else
          FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
      ],
      onChanged: onChanged == null ? null : (_) => onChanged!(),
      validator: (_) => _error(l10n),
    );
  }

  String? _error(AppLocalizations l10n) {
    if (input.controller.text.trim().isEmpty) {
      return isRequired ? l10n.healthFieldRequired : null;
    }
    // A value of the server's own is not the user's to correct.
    if (!input.isChanged) return null;
    final number = input.number;
    return number == null || number < lowest || number > highest
        ? l10n.healthFieldRange(input.bound(lowest), input.bound(highest))
        : null;
  }
}

/// Types a [HealthDurationInput].
class HealthDurationField extends StatelessWidget {
  const HealthDurationField({
    super.key,
    required this.input,
    required this.label,
    required this.longest,
    this.shortest = Duration.zero,
    this.isRequired = false,
    this.helper,
    this.onChanged,
    this.check,
  });

  final HealthDurationInput input;
  final String label;
  final Duration shortest;
  final Duration longest;
  final bool isRequired;
  final String? helper;
  final VoidCallback? onChanged;

  /// Says what is wrong with the length in the light of the other fields.
  final String? Function(int seconds)? check;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context).textTheme;
    Widget field(String label, TextEditingController controller) => Expanded(
      child: AdaptiveTextFormField(
        label: label,
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(3),
        ],
        onChanged: onChanged == null ? null : (_) => onChanged!(),
      ),
    );
    return FormField<void>(
      validator: (_) => _error(context, l10n),
      builder: (state) => Semantics(
        container: true,
        explicitChildNodes: true,
        label: label,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UIConstants.paddingCompact,
          children: [
            ExcludeSemantics(child: Text(label, style: theme.titleSmall)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: UIConstants.paddingMedium,
              children: [
                field(l10n.healthHours, input.hours),
                field(l10n.healthMinutes, input.minutes),
              ],
            ),
            if (state.errorText case final error?)
              HealthFieldError(error)
            else if (helper case final helper?)
              Text(helper, style: theme.bodySmall),
          ],
        ),
      ),
    );
  }

  String? _error(BuildContext context, AppLocalizations l10n) {
    final seconds = input.value;
    if (seconds == null) return isRequired ? l10n.healthFieldRequired : null;
    if (input.isChanged &&
        (seconds < shortest.inSeconds || seconds > longest.inSeconds)) {
      final values = context.healthValues;
      return l10n.healthFieldRange(
        values.duration(shortest.inSeconds),
        values.duration(longest.inSeconds),
      );
    }
    return check?.call(seconds);
  }
}

/// Types a [HealthNotesInput].
class HealthNotesField extends StatelessWidget {
  const HealthNotesField({super.key, required this.input});

  final HealthNotesInput input;

  @override
  Widget build(BuildContext context) => AdaptiveTextFormField(
    label: AppLocalizations.of(context)!.healthNotes,
    controller: input.controller,
    keyboardType: TextInputType.multiline,
    maxLines: 3,
    inputFormatters: [
      LengthLimitingTextInputFormatter(HealthNotesInput.maxLength),
    ],
  );
}

/// A row of a form that opens a picker.
class HealthPickerField extends StatelessWidget {
  const HealthPickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.valueBelow = false,
    this.validator,
  });

  final String label;

  /// `null` before something is picked.
  final String? value;

  /// Puts the value below the label, where a long one has room.
  final bool valueBelow;
  final VoidCallback onTap;
  final String? Function()? validator;

  @override
  Widget build(BuildContext context) {
    final value = this.value ?? AppLocalizations.of(context)!.healthNotSet;
    return FormField<void>(
      validator: (_) => validator?.call(),
      builder: (state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HealthValueTile(
            title: label,
            subtitle: valueBelow ? value : null,
            value: valueBelow ? null : value,
            onTap: onTap,
          ),
          if (state.errorText case final error?)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                UIConstants.paddingStandard,
                0,
                UIConstants.paddingStandard,
                UIConstants.paddingCompact,
              ),
              child: HealthFieldError(error),
            ),
        ],
      ),
    );
  }
}

/// Fields few people fill in: a row that brings them, and then they.
class HealthOptionalFields extends StatelessWidget {
  const HealthOptionalFields({
    super.key,
    required this.label,
    required this.isOpen,
    required this.onOpen,
    required this.children,
  });

  final String label;
  final bool isOpen;
  final VoidCallback onOpen;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => isOpen
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UIConstants.paddingStandard,
          children: children,
        )
      : AdaptiveListSection(
          children: [AdaptiveListTile(title: label, onTap: onOpen)],
        );
}

/// What is wrong with a field, below it.
class HealthFieldError extends StatelessWidget {
  const HealthFieldError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: Text(
        message,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.error,
        ),
      ),
    );
  }
}
