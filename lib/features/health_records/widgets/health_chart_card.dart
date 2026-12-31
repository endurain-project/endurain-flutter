import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/core/theme/brand_colors.dart';
import 'package:endurain/core/utils/health_day_labels.dart';
import 'package:endurain/features/health_records/models/health_chart_series.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/widgets/health_chart.dart';
import 'package:endurain/features/health_records/widgets/health_chart_painter.dart';
import 'package:endurain/features/health_records/widgets/health_metric_format.dart';
import 'package:endurain/features/health_records/widgets/health_metric_label.dart';
import 'package:endurain/features/health_records/widgets/health_value_text.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// The headline of a metric over its chart. While a finger is on the chart
/// the headline is the value of that day.
class HealthChartCard extends StatefulWidget {
  const HealthChartCard({
    super.key,
    required this.series,
    required this.first,
    required this.format,
    required this.days,
    this.target,
    this.latest,
  });

  /// Has at least one point.
  final HealthChartSeries series;

  /// The first day of the range, or `null` for the first with data.
  final CalendarDay? first;
  final HealthMetricFormat format;
  final HealthDayLabels days;
  final double? target;

  /// The latest record of the range, as far as it is known.
  final HealthRecord? latest;

  @override
  State<HealthChartCard> createState() => _HealthChartCardState();
}

class _HealthChartCardState extends State<HealthChartCard> {
  HealthChartPoint? _selected;

  @override
  void didUpdateWidget(HealthChartCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.series, widget.series)) _selected = null;
  }

  String _dayOf(HealthChartPoint point) => switch (widget.series.bucket) {
    HealthChartBucket.day => widget.days.day(point.day),
    HealthChartBucket.week => widget.days.period(
      point.day,
      point.day.addDays(DateTime.daysPerWeek - 1),
    ),
    HealthChartBucket.month => widget.days.month(point.day),
  };

  /// The latest value of the range. A point that stands for a week or a month
  /// has none of a day.
  HealthChartPoint? get _latest {
    final HealthChartCard(:latest, :format, :series) = widget;
    if (latest != null) {
      if (format.of(latest) case final value?) {
        return HealthChartPoint(day: latest.day, value: value);
      }
    }
    return series.bucket == HealthChartBucket.day ? series.points.last : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context).textTheme;
    final HealthChartCard(:series, :format, :days) = widget;
    final today = days.today;
    final first = widget.first ?? series.points.first.day;
    final period = days.period(first, today);
    final selected = _selected;
    final latest = _latest;
    final (headline, value) = switch (format.metric) {
      _ when selected != null => (_dayOf(selected), selected.value),
      // Where a weight is now says more than its average.
      HealthMetric.weight when latest != null => (
        l10n.healthLatest(days.day(latest.day)),
        latest.value,
      ),
      _ => (
        // The average of weeks or months is not quite that of their days.
        format.isDailyTotal && series.bucket == HealthChartBucket.day
            ? l10n.healthAveragePerDay(period)
            : l10n.healthAverageOver(period),
        series.average!,
      ),
    };

    return AdaptiveCard(
      child: Padding(
        padding: const EdgeInsets.all(UIConstants.paddingStandard),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(headline, style: theme.bodyMedium),
                  HealthValueText(
                    format.value(value),
                    style: theme.displaySmall,
                  ),
                ],
              ),
            ),
            if (widget.target case final target?)
              Row(
                children: [
                  CustomPaint(
                    size: const Size(
                      HealthTargetLinePainter.keyWidth,
                      UIConstants.paddingSmall,
                    ),
                    painter: HealthTargetLinePainter(
                      color: BrandColors.of(context).goal,
                    ),
                  ),
                  const SizedBox(width: UIConstants.paddingCompact),
                  Flexible(
                    child: Text(
                      l10n.healthTarget(format.value(target)),
                      style: theme.bodySmall,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: UIConstants.paddingStandard),
            Semantics(
              container: true,
              image: true,
              label: l10n.healthChartSummary(
                format.metric.localizedLabel(l10n),
                period,
                format.value(series.average!),
                format.value(series.lowest!.value),
                format.value(series.highest!.value),
              ),
              child: HealthChart(
                series: series,
                first: first,
                last: today,
                format: format,
                days: days,
                target: widget.target,
                selected: selected,
                onSelected: (point) => setState(() => _selected = point),
              ),
            ),
            if (series.bucket != HealthChartBucket.day) ...[
              const SizedBox(height: UIConstants.paddingCompact),
              Text(
                series.bucket == HealthChartBucket.week
                    ? l10n.healthWeeklyAverages
                    : l10n.healthMonthlyAverages,
                style: theme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
