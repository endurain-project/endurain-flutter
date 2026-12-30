import 'package:endurain/core/utils/health_value_formatter.dart';
import 'package:endurain/features/health_records/models/health_chart_series.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/widgets/health_metric_format.dart';
import 'package:endurain/features/health_records/widgets/health_stats_card.dart';
import 'package:endurain/l10n/app_localizations.dart';

/// The figures below a metric's chart.
///
/// [latest] is the latest record of the range, for what is measured along
/// with a weight. [target] is the user's.
List<HealthStat> healthMetricStats({
  required AppLocalizations l10n,
  required HealthValueFormatter values,
  required HealthMetricFormat format,
  required HealthChartSeries series,
  required double? target,
  HealthRecord? latest,
}) {
  final points = series.points;
  if (points.isEmpty) return const [];
  final highest = (
    label: switch ((format.metric, series.bucket)) {
      (HealthMetric.restingHeartRate || HealthMetric.overnightHrv, _) =>
        l10n.healthHighest,
      (HealthMetric.sleep, HealthChartBucket.day) => l10n.healthLongestNight,
      (HealthMetric.bowelMovements, _) => l10n.healthHighest,
      (_, HealthChartBucket.day) => l10n.healthBestDay,
      (_, HealthChartBucket.week) => l10n.healthBestWeek,
      (_, HealthChartBucket.month) => l10n.healthBestMonth,
    },
    value: format.value(series.highest!.value),
  );
  return switch (format.metric) {
    HealthMetric.weight => [
      if (points.length > 1)
        (
          label: l10n.healthWeightChange,
          value: values.weightChange(points.last.value - points.first.value),
        ),
      if (latest is WeightRecord) ...[
        if (latest.bmi case final bmi?)
          (label: l10n.healthBmi, value: values.decimal(bmi)),
        if (latest.bodyFatPercent case final fat?)
          (label: l10n.healthBodyFat, value: values.percent(fat, decimals: 1)),
      ],
    ],
    HealthMetric.restingHeartRate || HealthMetric.overnightHrv => [
      (label: l10n.healthLowest, value: format.value(series.lowest!.value)),
      highest,
    ],
    _ => [
      highest,
      // A week's average says nothing of its days.
      if (target != null &&
          target > 0 &&
          series.bucket == HealthChartBucket.day)
        (
          label: l10n.healthDaysOnTarget,
          value: l10n.healthDaysOnTargetValue(
            values.integer(
              points.where((point) => point.value >= target).length,
            ),
            values.integer(points.length),
          ),
        ),
    ],
  };
}
