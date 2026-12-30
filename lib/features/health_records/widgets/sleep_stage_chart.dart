import 'dart:math' as math;

import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/theme/brand_colors.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/widgets/sleep_stage_label.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The stages of a night over time, each stage in a row of its own that
/// carries its name.
class SleepStageChart extends StatelessWidget {
  const SleepStageChart({super.key, required this.stages, required this.clock});

  /// Not empty, oldest first.
  final List<SleepStage> stages;

  /// Writes an instant as the clock showed it where the person slept.
  final String Function(DateTime instant) clock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final start = stages.first.start;
    final end = stages.fold(
      start,
      (end, stage) => stage.end.isAfter(end) ? stage.end : end,
    );
    final style = theme.textTheme.bodySmall!;
    final textScaler = MediaQuery.textScalerOf(context);
    TextPainter text(String text) => TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
    final names = {
      for (final type in SleepStageType.values)
        type: text(type.localizedLabel(l10n)),
    };
    final times = [
      for (var i = 0; i <= _SleepStagePainter.timeLabels; i++)
        text(
          clock(
            start.add(
              end.difference(start) * (i / _SleepStagePainter.timeLabels),
            ),
          ),
        ),
    ];
    final rowHeight = math.max(
      _SleepStagePainter.minRowHeight,
      names.values.first.height + UIConstants.paddingSmall,
    );

    return Semantics(
      image: true,
      label: l10n.healthStageChart(clock(start), clock(end)),
      child: CustomPaint(
        size: Size(
          double.infinity,
          rowHeight * SleepStageType.values.length +
              UIConstants.paddingSmall +
              times.first.height,
        ),
        painter: _SleepStagePainter(
          stages: stages,
          start: start,
          length: end.difference(start),
          names: names,
          times: times,
          rowHeight: rowHeight,
          colors: {
            for (final type in SleepStageType.values) type: type.color(context),
          },
          grid: BrandColors.of(context).hairline,
        ),
      ),
    );
  }
}

class _SleepStagePainter extends CustomPainter {
  const _SleepStagePainter({
    required this.stages,
    required this.start,
    required this.length,
    required this.names,
    required this.times,
    required this.rowHeight,
    required this.colors,
    required this.grid,
  });

  static const double minRowHeight = 30;

  /// How many parts the time labels cut the night into.
  static const int timeLabels = 3;
  static const double _barShare = 0.72;

  /// The narrowest a stage is drawn, so a short waking is not lost.
  static const double _minBarWidth = 2;
  static const Radius _radius = Radius.circular(2);

  final List<SleepStage> stages;
  final DateTime start;
  final Duration length;
  final Map<SleepStageType, TextPainter> names;
  final List<TextPainter> times;
  final double rowHeight;
  final Map<SleepStageType, Color> colors;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    final left =
        names.values.fold(0.0, (width, name) => math.max(width, name.width)) +
        UIConstants.paddingCompact;
    final width = size.width - left;
    final line = Paint()..color = grid;
    for (final type in SleepStageType.values) {
      final bottom = (type.index + 1) * rowHeight;
      final name = names[type]!;
      name.paint(canvas, Offset(0, bottom - (rowHeight + name.height) / 2));
      canvas.drawLine(Offset(left, bottom), Offset(size.width, bottom), line);
    }
    double x(DateTime time) =>
        left +
        width * time.difference(start).inMilliseconds / length.inMilliseconds;
    for (final stage in stages) {
      final from = x(stage.start);
      final top = (stage.type.index + (1 - _barShare) / 2) * rowHeight;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            from,
            top,
            math.max(_minBarWidth, x(stage.end) - from),
            rowHeight * _barShare,
          ),
          _radius,
        ),
        Paint()..color = colors[stage.type]!,
      );
    }
    final timeTop =
        rowHeight * SleepStageType.values.length + UIConstants.paddingSmall;
    var free = left;
    for (final (index, time) in times.indexed) {
      if (time.width > width) continue;
      final at = (left + width * index / timeLabels - time.width / 2)
          .clamp(left, size.width - time.width)
          .toDouble();
      // Large text leaves room for fewer.
      final isLast = index == times.length - 1;
      final fits =
          at >= free &&
          (isLast ||
              at + time.width + UIConstants.paddingCompact <=
                  size.width - times.last.width);
      if (!fits) continue;
      time.paint(canvas, Offset(at, timeTop));
      free = at + time.width + UIConstants.paddingCompact;
    }
  }

  @override
  bool shouldRepaint(_SleepStagePainter oldDelegate) => true;
}
