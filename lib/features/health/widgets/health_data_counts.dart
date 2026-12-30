import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_record.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/state/health_value_formatter_scope.dart';
import 'package:material_ui/material_ui.dart';

/// How much of each of [kinds] is among [records].
class HealthDataCounts extends StatelessWidget {
  const HealthDataCounts({
    super.key,
    required this.kinds,
    required this.records,
  });

  final Set<HealthMetricKind> kinds;
  final List<HealthMetricRecord> records;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    return AdaptiveListSection(
      children: [
        Container(
          // As wide as the card, which is as narrow as its rows on iOS.
          width: double.infinity,
          padding: const EdgeInsets.all(UIConstants.paddingStandard),
          child: Wrap(
            spacing: UIConstants.paddingXLarge,
            runSpacing: UIConstants.paddingMedium,
            children: [
              for (final kind in HealthMetricKind.values)
                if (kinds.contains(kind))
                  if (_count(kind) case final count)
                    MergeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            context.healthValues.integer(count),
                            style: textTheme.titleLarge,
                          ),
                          Text(
                            _label(l10n, kind, count),
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
            ],
          ),
        ),
      ],
    );
  }

  /// Two apps can have the same day, which counts once, but as two readings of
  /// the weight.
  int _count(HealthMetricKind kind) {
    final ofKind = records.where((record) => record.kind == kind);
    return kind == HealthMetricKind.weight
        ? ofKind.length
        : ofKind.map((record) => record.day).toSet().length;
  }

  static String _label(
    AppLocalizations l10n,
    HealthMetricKind kind,
    int count,
  ) => switch (kind) {
    HealthMetricKind.steps => l10n.healthDataCountStepDays(count),
    HealthMetricKind.sleep => l10n.healthDataCountNights(count),
    HealthMetricKind.weight => l10n.healthDataCountWeights(count),
    HealthMetricKind.water => l10n.healthDataCountWaterDays(count),
  };
}
