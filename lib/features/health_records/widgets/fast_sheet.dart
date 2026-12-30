import 'package:endurain/core/utils/date_time_formatting.dart';
import 'package:endurain/features/health_records/controllers/health_entry_controller.dart';
import 'package:endurain/features/health_records/models/fasting_session.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/widgets/fasting_label.dart';
import 'package:endurain/features/health_records/widgets/health_form_fields.dart';
import 'package:endurain/features/health_records/widgets/health_form_sheet.dart';
import 'package:endurain/features/health_records/widgets/health_input.dart';
import 'package:endurain/features/health_records/widgets/health_metric_label.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/state/health_value_formatter_scope.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:flutter/widgets.dart';

/// Starts a fast, or changes one.
class FastSheet extends StatefulWidget {
  const FastSheet({
    super.key,
    required this.createController,
    this.now = DateTime.now,
  });

  /// The longest fast the server takes a target for.
  static const Duration longest = Duration(hours: 72);

  final HealthEntryController<FastingSession> Function() createController;
  final DateTime Function() now;

  @override
  State<FastSheet> createState() => _FastSheetState();
}

class _FastSheetState extends State<FastSheet> with OwnedControllers {
  late final HealthEntryController<FastingSession> _controller;
  final HealthPickedInput<FastingType> _type = HealthPickedInput(
    'fasting_type',
    (type) => type.wireName,
  );
  final HealthDurationInput _target = HealthDurationInput(
    'target_duration_seconds',
  );
  final HealthPickedInput<DateTime> _start = HealthPickedInput(
    'fast_start_time',
    _instant,
  );
  final HealthPickedInput<DateTime> _end = HealthPickedInput(
    'fast_end_time',
    _instant,
  );
  final HealthPickedInput<FastingStatus> _status = HealthPickedInput(
    'status',
    (status) => status.wireName,
  );
  final HealthNotesInput _notes = HealthNotesInput('notes');

  List<HealthInput> get _inputs => [
    _type,
    _target,
    _start,
    _end,
    _status,
    _notes,
  ];

  static String _instant(DateTime time) => time.toUtc().toIso8601String();

  /// Whether the fast is over, so that it has an end and a result.
  bool get _hasEnded => !(_controller.entry?.isInProgress ?? true);

  @override
  void initState() {
    super.initState();
    _controller = registerController(
      null,
      widget.createController,
      onChanged: () => setState(_takeOver),
    );
    _takeOver();
    if (_controller.entry == null) {
      _start.picked = widget.now();
      _setType(FastingType.sixteenEight);
    }
  }

  void _takeOver() {
    final fast = _controller.entry;
    _type.update(fast?.type);
    _target.update(fast?.targetSeconds);
    _start.update(fast?.startedAt.toLocal());
    _end.update(fast?.endedAt?.toLocal());
    _status.update(fast?.status);
    _notes.update(fast?.notes);
  }

  /// A protocol brings its length; a custom fast starts from the one before.
  void _setType(FastingType type) {
    _type.picked = type;
    if (type.hours case final hours?) {
      _target.fill(hours * Duration.secondsPerHour);
    }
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

  Future<void> _pickTime(
    AppLocalizations l10n,
    HealthPickedInput<DateTime> input,
    String title,
  ) async {
    final now = widget.now();
    final picked = await showAdaptiveDateTimePicker(
      context: context,
      title: title,
      initial: input.picked ?? now,
      first: DateTime(2000),
      last: now,
      cancelLabel: l10n.cancel,
      confirmLabel: l10n.ok,
    );
    if (picked != null && mounted) setState(() => input.picked = picked);
  }

  Future<void> _pickType(AppLocalizations l10n) async {
    final values = context.healthValues;
    final picked = await showAdaptiveChoicePicker<FastingType>(
      context: context,
      title: l10n.healthFastType,
      selected: _type.picked,
      cancelLabel: l10n.cancel,
      choices: [
        for (final type in FastingType.values)
          AdaptiveChoice(value: type, label: type.localizedLabel(l10n, values)),
      ],
    );
    if (picked != null && mounted) setState(() => _setType(picked));
  }

  Future<void> _pickStatus(AppLocalizations l10n) async {
    final picked = await showAdaptiveChoicePicker<FastingStatus>(
      context: context,
      title: l10n.healthFastResult,
      selected: _status.picked,
      cancelLabel: l10n.cancel,
      choices: [
        for (final status in FastingStatus.values)
          if (status != FastingStatus.inProgress)
            AdaptiveChoice(value: status, label: status.localizedLabel(l10n)),
      ],
    );
    if (picked != null && mounted) setState(() => _status.picked = picked);
  }

  String? _checkEnd(AppLocalizations l10n) {
    final start = _start.picked;
    final end = _end.picked;
    final counts =
        _status.picked == FastingStatus.completed ||
        _status.picked == FastingStatus.broken;
    if (end == null && counts) return l10n.healthFieldRequired;
    return start != null && end != null && !end.isAfter(start)
        ? l10n.healthFastEndBeforeStart
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isNew = _controller.entry == null;
    return HealthFormSheet(
      title: isNew
          ? HealthMetric.fasting.localizedLabel(l10n)
          : l10n.healthEditFast,
      saveLabel: isNew ? l10n.healthStartFast : null,
      onSave: _save,
      onDelete: isNew ? null : _controller.delete,
      children: [
        AdaptiveListSection(
          children: [
            HealthPickerField(
              label: l10n.healthFastType,
              value: _type.picked?.localizedLabel(l10n, context.healthValues),
              onTap: () => _pickType(l10n),
            ),
            _timeField(l10n, _start, l10n.healthFastStart),
            if (_hasEnded) ...[
              _timeField(
                l10n,
                _end,
                l10n.healthFastEnd,
                validator: () => _checkEnd(l10n),
              ),
              HealthPickerField(
                label: l10n.healthFastResult,
                value: _status.picked?.localizedLabel(l10n),
                onTap: () => _pickStatus(l10n),
              ),
            ],
          ],
        ),
        if (_type.picked == FastingType.custom)
          HealthDurationField(
            input: _target,
            label: l10n.healthFastLength,
            shortest: const Duration(minutes: 1),
            longest: FastSheet.longest,
            isRequired: true,
          ),
        HealthNotesField(input: _notes),
      ],
    );
  }

  Widget _timeField(
    AppLocalizations l10n,
    HealthPickedInput<DateTime> input,
    String label, {
    String? Function()? validator,
  }) => HealthPickerField(
    label: label,
    value: switch (input.picked) {
      final time? => formatLocalDateTime(context, time),
      null => null,
    },
    onTap: () => _pickTime(l10n, input, label),
    validator: validator,
  );
}
