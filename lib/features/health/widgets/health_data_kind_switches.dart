import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/health/controllers/daily_health_data_controller.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/widgets/health_data_label.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// Chooses which daily health data is imported.
class HealthDataKindSwitches extends StatelessWidget {
  const HealthDataKindSwitches({super.key, required this.controller});

  final DailyHealthDataController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AdaptiveListSection(
      children: [
        for (final kind in HealthMetricKind.values)
          AdaptiveSwitchListTile(
            title: kind == HealthMetricKind.sleep
                ? l10n.healthDataSleepAndRecovery
                : kind.localizedLabel(l10n),
            subtitle: switch (kind) {
              HealthMetricKind.steps ||
              HealthMetricKind.water => l10n.healthDataTotalPerDay,
              HealthMetricKind.sleep => l10n.healthDataSleepDescription,
              HealthMetricKind.weight =>
                // Apple Health has no body water.
                PlatformUtils.isApplePlatform
                    ? l10n.healthDataWeightDescription
                    : l10n.healthDataWeightDescriptionAndroid,
            },
            leading: kind.icon,
            value: controller.kinds.contains(kind),
            onChanged: controller.canChange
                ? (isOn) => controller.setKind(kind, isOn: isOn)
                : null,
          ),
      ],
    );
  }
}
