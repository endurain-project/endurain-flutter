import 'package:endurain/core/utils/date_time_formatting.dart';
import 'package:endurain/features/health_records/controllers/health_entry_controller.dart';
import 'package:endurain/features/health_records/models/bowel_movement.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/widgets/bowel_movement_label.dart';
import 'package:endurain/features/health_records/widgets/health_form_fields.dart';
import 'package:endurain/features/health_records/widgets/health_form_sheet.dart';
import 'package:endurain/features/health_records/widgets/health_input.dart';
import 'package:endurain/features/health_records/widgets/health_metric_label.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:flutter/widgets.dart';

/// Logs a bowel movement, or changes one.
class BowelMovementSheet extends StatefulWidget {
  const BowelMovementSheet({
    super.key,
    required this.createController,
    this.now = DateTime.now,
  });

  final HealthEntryController<BowelMovement> Function() createController;
  final DateTime Function() now;

  @override
  State<BowelMovementSheet> createState() => _BowelMovementSheetState();
}

class _BowelMovementSheetState extends State<BowelMovementSheet>
    with OwnedControllers {
  /// Stands for no choice in a picker, where `null` is its cancel button.
  static const int _noType = 0;

  late final HealthEntryController<BowelMovement> _controller;
  final HealthPickedInput<DateTime> _time = HealthPickedInput(
    'date_time',
    (time) => time.toUtc().toIso8601String(),
  );
  final HealthPickedInput<int> _type = HealthPickedInput(
    'bristol_type',
    BowelMovement.bristolWireName,
  );
  final HealthPickedInput<StoolColor> _color = HealthPickedInput(
    'color',
    (color) => color.wireName,
  );
  final HealthNotesInput _notes = HealthNotesInput('notes');

  List<HealthInput> get _inputs => [_time, _type, _color, _notes];

  @override
  void initState() {
    super.initState();
    _controller = registerController(
      null,
      widget.createController,
      onChanged: () => setState(_takeOver),
    );
    _takeOver();
    if (_controller.entry == null) _time.picked = widget.now();
  }

  void _takeOver() {
    final entry = _controller.entry;
    _time.update(entry?.occurredAt.toLocal());
    _type.update(entry?.bristolType);
    _color.update(entry?.color);
    _notes.update(entry?.notes);
  }

  @override
  void dispose() {
    for (final input in _inputs) {
      input.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final changes = changedHealthValues(_inputs);
    if (changes.isNotEmpty) await _controller.save(changes);
  }

  Future<void> _pickTime(AppLocalizations l10n) async {
    final now = widget.now();
    final picked = await showAdaptiveDateTimePicker(
      context: context,
      title: l10n.healthDateTime,
      initial: _time.picked ?? now,
      first: DateTime(2000),
      last: now,
      cancelLabel: l10n.cancel,
      confirmLabel: l10n.ok,
    );
    if (picked != null && mounted) setState(() => _time.picked = picked);
  }

  Future<void> _pickType(AppLocalizations l10n) async {
    final picked = await showAdaptiveChoicePicker<int>(
      context: context,
      title: l10n.healthStoolType,
      selected: _type.picked ?? _noType,
      cancelLabel: l10n.cancel,
      choices: [
        AdaptiveChoice(value: _noType, label: l10n.healthNotSet),
        for (var type = 1; type <= BowelMovement.bristolTypeCount; type++)
          AdaptiveChoice(
            value: type,
            label: bristolTypeDescription(l10n, type)!,
          ),
      ],
    );
    if (picked != null && mounted) {
      setState(() => _type.picked = picked == _noType ? null : picked);
    }
  }

  Future<void> _pickColor(AppLocalizations l10n) async {
    const none = '';
    final picked = await showAdaptiveChoicePicker<String>(
      context: context,
      title: l10n.healthStoolColor,
      selected: _color.picked?.wireName ?? none,
      cancelLabel: l10n.cancel,
      choices: [
        AdaptiveChoice(value: none, label: l10n.healthNotSet),
        for (final color in StoolColor.values)
          AdaptiveChoice(
            value: color.wireName,
            label: color.localizedLabel(l10n),
          ),
      ],
    );
    if (picked != null && mounted) {
      setState(() => _color.picked = StoolColor.fromJson(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final type = _type.picked;
    return HealthFormSheet(
      title: HealthMetric.bowelMovements.localizedLabel(l10n),
      onSave: _save,
      onDelete: _controller.entry == null ? null : _controller.delete,
      children: [
        AdaptiveListSection(
          children: [
            HealthPickerField(
              label: l10n.healthDateTime,
              value: switch (_time.picked) {
                final time? => formatLocalDateTime(context, time),
                null => null,
              },
              onTap: () => _pickTime(l10n),
            ),
            HealthPickerField(
              label: l10n.healthStoolType,
              value: type == null ? null : bristolTypeDescription(l10n, type),
              valueBelow: true,
              onTap: () => _pickType(l10n),
            ),
            HealthPickerField(
              label: l10n.healthStoolColor,
              value: _color.picked?.localizedLabel(l10n),
              onTap: () => _pickColor(l10n),
            ),
          ],
        ),
        HealthNotesField(input: _notes),
      ],
    );
  }
}
