import 'dart:math' as math;

import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/core/theme/brand_colors.dart';
import 'package:endurain/features/health_records/models/health_chart_series.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/widgets/health_chart_data.dart';
import 'package:endurain/features/health_records/widgets/health_chart_painter.dart';
import 'package:endurain/features/health_records/widgets/health_chart_scale.dart';
import 'package:endurain/features/health_records/widgets/health_day_label.dart';
import 'package:endurain/features/health_records/widgets/health_metric_format.dart';
import 'package:material_ui/material_ui.dart';

/// A metric over time. Touching it points at a day, whose value the owner
/// shows through [onSelected].
class HealthChart extends StatelessWidget {
  const HealthChart({
    super.key,
    required this.series,
    required this.first,
    required this.last,
    required this.format,
    required this.days,
    required this.onSelected,
    this.target,
    this.selected,
  });

  static const double _height = 220;

  /// The most labels under the chart that fit any width.
  static const int _maxDayLabels = 3;

  final HealthChartSeries series;
  final CalendarDay first;
  final CalendarDay last;
  final HealthMetricFormat format;
  final HealthDayLabels days;

  /// The user's target, as the server has it.
  final double? target;

  /// The point being pointed at.
  final HealthChartPoint? selected;

  /// Called with the point under the finger, or `null` when it is let go.
  final ValueChanged<HealthChartPoint?> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = BrandColors.of(context);
    final target = switch (this.target) {
      final value? => format.toAxis(value),
      null => null,
    };
    final style = HealthChartStyle(
      data: theme.colorScheme.primary,
      target: brand.goal,
      grid: brand.hairline,
      surface: theme.cardTheme.color ?? theme.colorScheme.surface,
      label: theme.textTheme.bodySmall!,
      textScaler: MediaQuery.textScalerOf(context),
    );
    final scale = HealthChartScale.fit(
      [for (final point in series.points) format.toAxis(point.value), ?target],
      fromZero: format.isDailyTotal,
      smallestStep: format.smallestAxisStep,
    );
    final slots = HealthChartSlots.of(series, first: first, last: last);
    final valueLabels = [
      for (final value in scale.lines) format.axisLabel(value),
    ];
    final labelSize = _widest(valueLabels, style);

    return SizedBox(
      height: _height + 2 * labelSize.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final layout = HealthChartLayout(
            slots: slots,
            scale: scale,
            plot: Rect.fromLTRB(
              0,
              labelSize.height / 2,
              constraints.maxWidth -
                  labelSize.width -
                  UIConstants.paddingCompact,
              constraints.maxHeight -
                  labelSize.height -
                  UIConstants.paddingCompact,
            ),
          );
          void point(Offset position) =>
              onSelected(layout.nearest(position.dx, series.points));
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapDown: (details) => point(details.localPosition),
            onTapUp: (_) => onSelected(null),
            onHorizontalDragStart: (details) => point(details.localPosition),
            onHorizontalDragUpdate: (details) => point(details.localPosition),
            onHorizontalDragEnd: (_) => onSelected(null),
            onHorizontalDragCancel: () => onSelected(null),
            child: CustomPaint(
              size: Size.infinite,
              painter: HealthChartPainter(
                layout: layout,
                points: series.points,
                isBars: format.isDailyTotal,
                joinsGaps: format.metric == HealthMetric.weight,
                style: style,
                toAxis: format.toAxis,
                valueLabels: valueLabels,
                dayLabels: _dayLabels(slots),
                target: target,
                selected: selected,
              ),
            ),
          );
        },
      ),
    );
  }

  /// Every day of a week; otherwise the ends and the middle.
  Map<int, String> _dayLabels(HealthChartSlots slots) {
    if (slots.bucket == HealthChartBucket.day &&
        slots.count <= DateTime.daysPerWeek) {
      return {
        for (var slot = 0; slot < slots.count; slot++)
          slot: days.dayOfMonth(slots.dayAt(slot)),
      };
    }
    final labels = math.min(_maxDayLabels, slots.count);
    return {
      for (var i = 0; i < labels; i++)
        if (labels == 1 ? 0 : (slots.count - 1) * i ~/ (labels - 1)
            case final slot)
          slot: slots.bucket == HealthChartBucket.month
              ? days.month(slots.dayAt(slot))
              : days.date(slots.dayAt(slot)),
    };
  }

  static Size _widest(List<String> labels, HealthChartStyle style) {
    var size = Size.zero;
    for (final label in labels) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style.label),
        textDirection: TextDirection.ltr,
        textScaler: style.textScaler,
        maxLines: 1,
      )..layout();
      size = Size(
        math.max(size.width, painter.width),
        math.max(size.height, painter.height),
      );
      painter.dispose();
    }
    return size;
  }
}
