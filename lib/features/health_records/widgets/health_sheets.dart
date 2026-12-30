import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health_records/controllers/health_day_controller.dart';
import 'package:endurain/features/health_records/controllers/health_entry_controller.dart';
import 'package:endurain/features/health_records/controllers/health_target_controller.dart';
import 'package:endurain/features/health_records/models/bowel_movement.dart';
import 'package:endurain/features/health_records/models/fasting_session.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/repositories/health_repositories.dart';
import 'package:endurain/features/health_records/widgets/bowel_movement_sheet.dart';
import 'package:endurain/features/health_records/widgets/fast_sheet.dart';
import 'package:endurain/features/health_records/widgets/health_day_sheet.dart';
import 'package:endurain/features/health_records/widgets/health_metric_label.dart';
import 'package:endurain/features/health_records/widgets/health_target_sheet.dart';
import 'package:endurain/features/health_records/widgets/health_values_sheet.dart';
import 'package:endurain/features/health_records/widgets/sleep_sheet.dart';
import 'package:endurain/features/health_records/widgets/water_sheet.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter/widgets.dart';

/// What can be logged. The resting heart rate goes with the night, and heart
/// rate variability takes a device.
const List<HealthMetric> loggableHealthMetrics = [
  HealthMetric.weight,
  HealthMetric.steps,
  HealthMetric.water,
  HealthMetric.sleep,
  HealthMetric.fasting,
  HealthMetric.bowelMovements,
];

/// Opens the sheets of the health screens.
///
/// None of them reports back: what it changes is announced by
/// [HealthRepositories.changes].
class HealthSheets {
  const HealthSheets(this.repositories, {this.now = DateTime.now});

  final HealthRepositories repositories;
  final DateTime Function() now;

  /// Asks what to log, then logs it.
  Future<void> logAny(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final metric = await showAdaptiveChoicePicker<HealthMetric>(
      context: context,
      title: l10n.healthLogTitle,
      cancelLabel: l10n.cancel,
      choices: [
        for (final metric in loggableHealthMetrics)
          AdaptiveChoice(value: metric, label: metric.localizedLabel(l10n)),
      ],
    );
    if (metric != null && context.mounted) await log(context, metric);
  }

  /// Logs [metric]: the user's entry of [day], or of today, for a metric with
  /// one per day, and otherwise a new entry.
  Future<void> log(
    BuildContext context,
    HealthMetric metric, {
    CalendarDay? day,
  }) {
    HealthDayController dayController() => _dayController(metric, day);
    return showAdaptiveSheet<void>(
      context: context,
      builder: (_) => switch (metric) {
        HealthMetric.water => WaterSheet(createController: dayController),
        HealthMetric.sleep ||
        HealthMetric.restingHeartRate ||
        HealthMetric.overnightHrv => SleepSheet(
          createController: dayController,
          now: now,
        ),
        HealthMetric.weight || HealthMetric.steps => HealthValuesSheet(
          createController: dayController,
        ),
        HealthMetric.fasting => _fastSheet(null),
        HealthMetric.bowelMovements => _bowelMovementSheet(null),
      },
    );
  }

  Future<void> editFast(BuildContext context, FastingSession fast) =>
      showAdaptiveSheet<void>(
        context: context,
        builder: (_) => _fastSheet(fast),
      );

  Future<void> editBowelMovement(BuildContext context, BowelMovement entry) =>
      showAdaptiveSheet<void>(
        context: context,
        builder: (_) => _bowelMovementSheet(entry),
      );

  Future<void> setTarget(BuildContext context, HealthMetric metric) =>
      showAdaptiveSheet<void>(
        context: context,
        builder: (_) => HealthTargetSheet(
          metric: metric,
          createController: () =>
              HealthTargetController(repositories: repositories),
        ),
      );

  /// Shows what every source says of [day]. [onOrderSources] opens their
  /// order.
  Future<void> showDay(
    BuildContext context,
    HealthMetric metric,
    CalendarDay day, {
    required VoidCallback onOrderSources,
  }) async {
    final action = await showAdaptiveSheet<HealthDayAction>(
      context: context,
      builder: (_) =>
          HealthDaySheet(createController: () => _dayController(metric, day)),
    );
    if (!context.mounted) return;
    switch (action) {
      case HealthDayAction.logOwn:
        await log(context, metric, day: day);
      case HealthDayAction.orderSources:
        onOrderSources();
      case null:
        break;
    }
  }

  HealthDayController _dayController(HealthMetric metric, CalendarDay? day) =>
      HealthDayController(
        metric: metric,
        repositories: repositories,
        day: day,
        now: now,
      );

  Widget _fastSheet(FastingSession? fast) => FastSheet(
    now: now,
    createController: () => HealthEntryController(
      metric: HealthMetric.fasting,
      log: repositories.log,
      entry: fast,
      read: repositories.records.fast,
    ),
  );

  Widget _bowelMovementSheet(BowelMovement? entry) => BowelMovementSheet(
    now: now,
    createController: () => HealthEntryController(
      metric: HealthMetric.bowelMovements,
      log: repositories.log,
      entry: entry,
      read: repositories.records.bowelMovement,
    ),
  );
}
