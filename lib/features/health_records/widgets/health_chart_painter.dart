import 'dart:math' as math;

import 'package:endurain/features/health_records/models/health_chart_series.dart';
import 'package:endurain/features/health_records/widgets/health_chart_data.dart';
import 'package:endurain/features/health_records/widgets/health_chart_scale.dart';
import 'package:flutter/widgets.dart';

/// The colors and the text of a chart.
class HealthChartStyle {
  const HealthChartStyle({
    required this.data,
    required this.target,
    required this.grid,
    required this.surface,
    required this.label,
    required this.textScaler,
  });

  /// The bars or the line.
  final Color data;
  final Color target;
  final Color grid;

  /// What the chart is drawn on.
  final Color surface;
  final TextStyle label;
  final TextScaler textScaler;

  @override
  bool operator ==(Object other) =>
      other is HealthChartStyle &&
      other.data == data &&
      other.target == target &&
      other.grid == grid &&
      other.surface == surface &&
      other.label == label &&
      other.textScaler == textScaler;

  @override
  int get hashCode =>
      Object.hash(data, target, grid, surface, label, textScaler);
}

/// The sizes of a chart's parts, shared by the painter and the finger that
/// points at it.
class HealthChartLayout {
  const HealthChartLayout({
    required this.plot,
    required this.slots,
    required this.scale,
  });

  /// Where the data goes.
  final Rect plot;
  final HealthChartSlots slots;
  final HealthChartScale scale;

  double get slotWidth => plot.width / slots.count;

  double xOf(int slot) => plot.left + (slot + 0.5) * slotWidth;

  double yOf(double value) => plot.bottom - scale.fraction(value) * plot.height;

  /// The point nearest to [x], or `null` without points.
  HealthChartPoint? nearest(double x, List<HealthChartPoint> points) {
    HealthChartPoint? best;
    var bestDistance = double.infinity;
    for (final point in points) {
      final distance = (xOf(slots.indexOf(point.day)) - x).abs();
      if (distance < bestDistance) {
        best = point;
        bestDistance = distance;
      }
    }
    return best;
  }
}

/// Draws a piece of the target's line, for the chart's key.
class HealthTargetLinePainter extends CustomPainter {
  const HealthTargetLinePainter({required this.color});

  static const double _width = 1.5;
  static const double _dash = 5;
  static const double _gap = 4;

  /// The width of a line with two dashes.
  static const double keyWidth = 2 * _dash + _gap;

  final Color color;

  static void paintLine(
    Canvas canvas, {
    required double y,
    required double left,
    required double right,
    required Color color,
  }) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = _width;
    for (var x = left; x < right; x += _dash + _gap) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + _dash, right), y),
        paint,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) => paintLine(
    canvas,
    y: size.height / 2,
    left: 0,
    right: size.width,
    color: color,
  );

  @override
  bool shouldRepaint(HealthTargetLinePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Draws a metric over time as bars or as a line, with its axis and target.
class HealthChartPainter extends CustomPainter {
  const HealthChartPainter({
    required this.layout,
    required this.points,
    required this.isBars,
    required this.joinsGaps,
    required this.style,
    required this.toAxis,
    required this.valueLabels,
    required this.dayLabels,
    this.target,
    this.selected,
  });

  static const double _maxBarWidth = 28;
  static const double _barShare = 0.62;
  static const double _barRadius = 4;
  static const double _lineWidth = 2;
  static const double _dotRadius = 4;

  /// The surface around a dot that lifts it off the line.
  static const double _dotRing = 2;
  static const double _unselectedOpacity = 0.35;
  static const double _areaOpacity = 0.12;
  static const double _labelGap = 6;

  final HealthChartLayout layout;
  final List<HealthChartPoint> points;

  /// Bars from zero, or a line.
  final bool isBars;

  /// Whether the line goes on over a slot without data, for a metric that is
  /// not measured every day.
  final bool joinsGaps;
  final HealthChartStyle style;
  final double Function(double value) toAxis;

  /// The label of each line of the scale.
  final List<String> valueLabels;

  /// The labels below the chart, by slot.
  final Map<int, String> dayLabels;

  /// The user's target, in the unit of [toAxis].
  final double? target;

  /// The point being pointed at.
  final HealthChartPoint? selected;

  @override
  void paint(Canvas canvas, Size size) {
    _paintGrid(canvas, size);
    if (isBars) {
      _paintBars(canvas);
    } else {
      _paintLine(canvas);
    }
    _paintTarget(canvas);
    _paintDayLabels(canvas, size);
  }

  TextPainter _text(String text) => TextPainter(
    text: TextSpan(text: text, style: style.label),
    textDirection: TextDirection.ltr,
    textScaler: style.textScaler,
    maxLines: 1,
  )..layout();

  void _paintGrid(Canvas canvas, Size size) {
    final paint = Paint()..color = style.grid;
    for (final (index, value) in layout.scale.lines.indexed) {
      final y = layout.yOf(value);
      canvas.drawLine(
        Offset(layout.plot.left, y),
        Offset(layout.plot.right, y),
        paint,
      );
      final label = _text(valueLabels[index]);
      label.paint(
        canvas,
        Offset(size.width - label.width, y - label.height / 2),
      );
      label.dispose();
    }
  }

  void _paintBars(Canvas canvas) {
    final width = math.min(layout.slotWidth * _barShare, _maxBarWidth);
    final radius = Radius.circular(math.min(_barRadius, width / 2));
    for (final point in points) {
      final isDimmed = selected != null && !identical(selected, point);
      final x = layout.xOf(layout.slots.indexOf(point.day));
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(
            x - width / 2,
            layout.yOf(toAxis(point.value)),
            x + width / 2,
            layout.plot.bottom,
          ),
          topLeft: radius,
          topRight: radius,
        ),
        Paint()
          ..color = isDimmed
              ? style.data.withValues(alpha: _unselectedOpacity)
              : style.data,
      );
    }
  }

  void _paintLine(Canvas canvas) {
    if (points.isEmpty) return;
    final line = Paint()
      ..color = style.data
      ..strokeWidth = _lineWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final run in healthChartRuns(points, layout.slots, joinsGaps)) {
      final offsets = [for (final point in run) _offsetOf(point)];
      if (offsets.length == 1) {
        canvas.drawCircle(
          offsets.single,
          _lineWidth,
          Paint()..color = style.data,
        );
        continue;
      }
      final area = Path()
        ..moveTo(offsets.first.dx, layout.plot.bottom)
        ..addPolygonAfter(offsets)
        ..lineTo(offsets.last.dx, layout.plot.bottom)
        ..close();
      canvas
        ..drawPath(
          area,
          Paint()..color = style.data.withValues(alpha: _areaOpacity),
        )
        ..drawPath(Path()..addPolygon(offsets, false), line);
    }
    final marked = _offsetOf(selected ?? points.last);
    if (selected != null) {
      canvas.drawLine(
        Offset(marked.dx, layout.plot.top),
        Offset(marked.dx, layout.plot.bottom),
        Paint()..color = style.label.color ?? style.grid,
      );
    }
    canvas
      ..drawCircle(
        marked,
        _dotRadius + _dotRing,
        Paint()..color = style.surface,
      )
      ..drawCircle(marked, _dotRadius, Paint()..color = style.data);
  }

  Offset _offsetOf(HealthChartPoint point) => Offset(
    layout.xOf(layout.slots.indexOf(point.day)),
    layout.yOf(toAxis(point.value)),
  );

  void _paintTarget(Canvas canvas) {
    final target = this.target;
    if (target == null) return;
    HealthTargetLinePainter.paintLine(
      canvas,
      y: layout.yOf(target),
      left: layout.plot.left,
      right: layout.plot.right,
      color: style.target,
    );
  }

  void _paintDayLabels(Canvas canvas, Size size) {
    for (final MapEntry(key: slot, value: text) in dayLabels.entries) {
      final label = _text(text);
      final centered = layout.xOf(slot) - label.width / 2;
      label
        ..paint(
          canvas,
          Offset(
            centered.clamp(
              layout.plot.left,
              math.max(layout.plot.left, layout.plot.right - label.width),
            ),
            layout.plot.bottom + _labelGap,
          ),
        )
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(HealthChartPainter oldDelegate) =>
      !identical(oldDelegate.points, points) ||
      oldDelegate.layout.plot != layout.plot ||
      oldDelegate.style != style ||
      oldDelegate.target != target ||
      !identical(oldDelegate.selected, selected);
}

extension on Path {
  /// Goes on from where the path is through [offsets].
  void addPolygonAfter(List<Offset> offsets) {
    for (final offset in offsets) {
      lineTo(offset.dx, offset.dy);
    }
  }
}

/// [points] split where a slot between two of them is empty, unless
/// [joinsGaps].
List<List<HealthChartPoint>> healthChartRuns(
  List<HealthChartPoint> points,
  HealthChartSlots slots,
  bool joinsGaps,
) {
  final runs = <List<HealthChartPoint>>[];
  int? previous;
  for (final point in points) {
    final slot = slots.indexOf(point.day);
    if (previous == null || (!joinsGaps && slot - previous > 1)) runs.add([]);
    runs.last.add(point);
    previous = slot;
  }
  return runs;
}
