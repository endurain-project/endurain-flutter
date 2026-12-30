import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health_records/controllers/health_day_controller.dart';
import 'package:endurain/features/health_records/widgets/health_day_label.dart';
import 'package:endurain/features/health_records/widgets/health_form_fields.dart';
import 'package:endurain/features/health_records/widgets/health_form_sheet.dart';
import 'package:endurain/features/health_records/widgets/health_load_state.dart';
import 'package:endurain/features/health_records/widgets/health_metric_label.dart';
import 'package:endurain/features/health_records/widgets/health_source_label.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter/widgets.dart';

/// The form of a metric with one entry of the user's own per day: its fields,
/// the day, and what the entry means for what other sources say of that day.
class HealthDayForm extends StatelessWidget {
  const HealthDayForm({
    super.key,
    required this.controller,
    required this.values,
    required this.fields,
    this.moreFields = const [],
    this.dayLabel,
    this.saveLabel,
    this.canSave = true,
  });

  final HealthDayController controller;

  /// What to save, by the server's names.
  final Map<String, Object?> Function() values;

  /// Above the day.
  final List<Widget> fields;

  /// Below the day.
  final List<Widget> moreFields;

  /// "Day" without one.
  final String? dayLabel;
  final String? saveLabel;
  final bool canSave;

  /// Nobody logs a day before this one.
  static final CalendarDay _earliestDay = CalendarDay(2000, 1, 1);

  Future<void> _pickDay(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final picked = await showAdaptiveDatePicker(
      context: context,
      title: dayLabel ?? l10n.healthDay,
      initial: controller.day.localStart,
      first: (controller.firstDay ?? _earliestDay).localStart,
      last: controller.today.localStart,
      cancelLabel: l10n.cancel,
      confirmLabel: l10n.ok,
    );
    if (picked != null) await controller.setDay(CalendarDay.ofLocal(picked));
  }

  Future<void> _save() async {
    final values = this.values();
    if (values.isNotEmpty) await controller.save(values);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = controller.metric.localizedLabel(l10n);
    final error = controller.error;
    if (error != null && !controller.isLoaded) {
      return HealthLoadingSheet(
        title: title,
        child: HealthLoadState(error: error, onRetry: controller.load),
      );
    }
    final own = controller.ownEntry;
    final used = controller.records.firstOrNull;
    final replaced = used == null || used.isOwnEntry
        ? null
        : controller.source(used.sourceId)?.localizedLabel(l10n);
    return HealthFormSheet(
      title: title,
      onSave: controller.isLoaded && canSave ? _save : null,
      saveLabel: saveLabel,
      onDelete: own == null ? null : () => controller.delete(own),
      note: replaced == null ? null : l10n.healthOwnEntryNote(replaced),
      children: [
        ...fields,
        AdaptiveListSection(
          children: [
            HealthPickerField(
              label: dayLabel ?? l10n.healthDay,
              value: HealthDayLabels.of(
                context,
                controller.today,
              ).day(controller.day),
              onTap: () => _pickDay(context),
            ),
          ],
        ),
        ...moreFields,
      ],
    );
  }
}
