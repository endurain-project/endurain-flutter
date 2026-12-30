import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/features/health/controllers/daily_health_data_controller.dart';
import 'package:endurain/features/health/models/health_metric_range.dart';
import 'package:endurain/features/health/widgets/health_data_label.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// Chooses how far back daily health data is imported.
class HealthDataRangeTile extends StatelessWidget {
  const HealthDataRangeTile({super.key, required this.controller});

  final DailyHealthDataController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AdaptiveListTile(
      title: l10n.healthDataHowFarBack,
      subtitle: controller.range.localizedLabel(l10n),
      leading: const AdaptiveIcon(
        materialIcon: Icons.date_range,
        cupertinoIcon: CupertinoIcons.calendar,
      ),
      onTap: controller.canChange ? () => _select(context, l10n) : null,
    );
  }

  Future<void> _select(BuildContext context, AppLocalizations l10n) async {
    final range = await showAdaptiveChoicePicker<HealthMetricRange>(
      context: context,
      title: l10n.healthDataHowFarBack,
      cancelLabel: l10n.cancel,
      selected: controller.range,
      choices: [
        for (final range in HealthMetricRange.values)
          AdaptiveChoice(value: range, label: range.localizedLabel(l10n)),
      ],
    );
    if (range != null) await controller.setRange(range);
  }
}
