import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/widgets/health_metric_label.dart';
import 'package:endurain/features/health_records/widgets/health_sheets.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// The title bar buttons of a metric's page: its target, and a new entry.
/// Whatever can be logged can have a target.
List<Widget> healthMetricActions(
  BuildContext context,
  HealthSheets sheets,
  HealthMetric metric,
) {
  if (!loggableHealthMetrics.contains(metric)) return const [];
  final l10n = AppLocalizations.of(context)!;
  return [
    AdaptiveBarButton(
      label: l10n.healthSetTarget,
      materialIcon: Icons.flag_outlined,
      cupertinoIcon: CupertinoIcons.flag,
      onPressed: () => sheets.setTarget(context, metric),
    ),
    AdaptiveBarButton(
      label: l10n.healthLogMetric(metric.localizedLabel(l10n)),
      materialIcon: Icons.add,
      cupertinoIcon: CupertinoIcons.add,
      onPressed: () => sheets.log(context, metric),
    ),
  ];
}
