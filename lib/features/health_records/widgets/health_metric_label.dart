import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// The name and the icon of a metric.
extension HealthMetricLabel on HealthMetric {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    HealthMetric.sleep => l10n.healthMetricSleep,
    HealthMetric.restingHeartRate => l10n.healthMetricRestingHeartRate,
    HealthMetric.overnightHrv => l10n.healthMetricOvernightHrv,
    HealthMetric.weight => l10n.healthMetricWeight,
    HealthMetric.steps => l10n.healthMetricSteps,
    HealthMetric.water => l10n.healthMetricWater,
    HealthMetric.fasting => l10n.healthMetricFasting,
    HealthMetric.bowelMovements => l10n.healthMetricBowelMovements,
  };

  AdaptiveIcon icon({double? size, Color? color}) {
    final (material, cupertino) = switch (this) {
      HealthMetric.sleep => (Icons.bedtime_outlined, CupertinoIcons.moon),
      HealthMetric.restingHeartRate => (
        Icons.favorite_border,
        CupertinoIcons.heart,
      ),
      HealthMetric.overnightHrv => (
        Icons.monitor_heart_outlined,
        CupertinoIcons.waveform_path_ecg,
      ),
      HealthMetric.weight => (
        Icons.monitor_weight_outlined,
        Icons.monitor_weight_outlined,
      ),
      HealthMetric.steps => (Icons.directions_walk, Icons.directions_walk),
      HealthMetric.water => (Icons.water_drop_outlined, CupertinoIcons.drop),
      HealthMetric.fasting => (Icons.timer_outlined, CupertinoIcons.timer),
      HealthMetric.bowelMovements => (Icons.wc, Icons.wc),
    };
    return AdaptiveIcon(
      materialIcon: material,
      cupertinoIcon: cupertino,
      size: size,
      color: color,
    );
  }
}
