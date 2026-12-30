import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/core/utils/health_day_labels.dart';
import 'package:endurain/core/utils/health_value_formatter.dart';
import 'package:endurain/features/health_records/models/fasting_session.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_overview.dart';
import 'package:endurain/features/health_records/models/health_range.dart';
import 'package:endurain/features/health_records/widgets/health_card.dart';
import 'package:endurain/features/health_records/widgets/health_metric_format.dart';
import 'package:endurain/features/health_records/widgets/health_metric_label.dart';
import 'package:endurain/features/health_records/widgets/health_progress_bar.dart';
import 'package:endurain/features/health_records/widgets/health_sparkline.dart';
import 'package:endurain/features/health_records/widgets/hrv_status_label.dart';
import 'package:endurain/features/health_records/widgets/running_clock.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/state/health_value_formatter_scope.dart';
import 'package:material_ui/material_ui.dart';

/// The cards of the Health tab, in the groups of the web's dashboard.
class HealthOverviewCards extends StatelessWidget {
  const HealthOverviewCards({
    super.key,
    required this.overview,
    required this.onOpen,
    required this.onLog,
    this.selected,
  });

  final HealthOverview overview;

  /// Opens a metric's page.
  final ValueChanged<HealthMetric> onOpen;

  /// Logs an entry of a metric.
  final ValueChanged<HealthMetric> onLog;

  /// What people log by hand, which gets a button on its card.
  static const Set<HealthMetric> _loggedOften = {
    HealthMetric.weight,
    HealthMetric.water,
    HealthMetric.bowelMovements,
  };

  /// The metric shown beside the cards, or `null`.
  final HealthMetric? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final values = context.healthValues;
    final skinTemperature = overview.dashboard.skinTemperatureDeviation;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (overview.recoveryMetrics.isNotEmpty || skinTemperature != null) ...[
          HealthGroupHeader(l10n.healthGroupRecovery),
          HealthCardGrid(
            children: [
              for (final metric in overview.recoveryMetrics)
                _recoveryCard(l10n, values, metric),
              if (skinTemperature != null)
                HealthCard(
                  icon: const AdaptiveIcon(
                    materialIcon: Icons.device_thermostat,
                    cupertinoIcon: CupertinoIcons.thermometer,
                  ),
                  title: l10n.healthMetricSkinTemperature,
                  value: values.temperatureDifference(skinTemperature),
                  caption: l10n.healthFromBaseline,
                  // It has no page of its own: it belongs to the night.
                  onTap: () => onOpen(HealthMetric.sleep),
                ),
            ],
          ),
        ],
        HealthGroupHeader(l10n.healthGroupBody),
        _weightCard(context, l10n, values),
        HealthGroupHeader(l10n.healthGroupHabits),
        HealthCardGrid(
          children: [
            _dailyTotalCard(
              l10n,
              values,
              HealthMetric.steps,
              overview.dashboard.steps?.toDouble(),
            ),
            _dailyTotalCard(
              l10n,
              values,
              HealthMetric.water,
              overview.dashboard.waterMl,
            ),
            _fastingCard(context, l10n, values),
            _bowelMovementsCard(l10n, values),
          ],
        ),
      ],
    );
  }

  HealthCard _card(
    AppLocalizations l10n,
    HealthMetric metric, {
    required String? value,
    String? caption,
    Widget? context,
    bool contextBeside = false,
  }) => HealthCard(
    icon: metric.icon(),
    title: metric.localizedLabel(l10n),
    value: value,
    caption: caption,
    context: context,
    contextBeside: contextBeside,
    selected: metric == selected,
    onTap: () => onOpen(metric),
    onAdd: _loggedOften.contains(metric) ? () => onLog(metric) : null,
    addLabel: l10n.healthLogMetric(metric.localizedLabel(l10n)),
  );

  /// The line of [metric] over [range], or `null` without enough for one.
  Widget? _trend(
    AppLocalizations l10n,
    HealthMetric metric, {
    HealthRange range = HealthRange.week,
    bool joinsGaps = false,
  }) {
    final series = overview.trends[metric];
    if (series == null || series.points.length < 2) return null;
    return HealthSparkline(
      series: series,
      first: range.startFrom(overview.today)!,
      last: overview.today,
      joinsGaps: joinsGaps,
      label: l10n.healthTrendSummary(metric.localizedLabel(l10n)),
    );
  }

  Widget _recoveryCard(
    AppLocalizations l10n,
    HealthValueFormatter values,
    HealthMetric metric,
  ) {
    final dashboard = overview.dashboard;
    final format = HealthMetricFormat(metric, values);
    final value = switch (metric) {
      HealthMetric.sleep => dashboard.sleepSeconds?.toDouble(),
      HealthMetric.restingHeartRate => dashboard.restingHeartRate?.toDouble(),
      _ => dashboard.overnightHrvMs,
    };
    final target = format.target(dashboard.targets);
    return _card(
      l10n,
      metric,
      value: value == null ? null : format.value(value),
      caption: switch (target) {
        _ when value == null => l10n.healthNoDataToday,
        final target? => l10n.healthTarget(format.value(target)),
        null when metric == HealthMetric.overnightHrv =>
          dashboard.hrvStatus?.localizedLabel(l10n),
        null => null,
      },
      context: _trend(l10n, metric),
    );
  }

  Widget _weightCard(
    BuildContext context,
    AppLocalizations l10n,
    HealthValueFormatter values,
  ) {
    final dashboard = overview.dashboard;
    final weight = dashboard.weightKg;
    final day = dashboard.weightDay;
    final bmi = dashboard.bmi;
    return _card(
      l10n,
      HealthMetric.weight,
      value: weight == null ? null : values.weight(weight),
      caption: weight == null
          ? l10n.healthNoDataYet
          : [
              if (day != null)
                HealthDayLabels.of(context, overview.today).day(day),
              if (bmi != null) l10n.healthBmiValue(values.decimal(bmi)),
            ].join(' \u00b7 '),
      // Few people weigh themselves every day, so the line goes on.
      context: _trend(
        l10n,
        HealthMetric.weight,
        range: HealthRange.month,
        joinsGaps: true,
      ),
      contextBeside: true,
    );
  }

  Widget _dailyTotalCard(
    AppLocalizations l10n,
    HealthValueFormatter values,
    HealthMetric metric,
    double? value,
  ) {
    final format = HealthMetricFormat(metric, values);
    final target = format.target(overview.dashboard.targets);
    final hasTarget = target != null && target > 0;
    return _card(
      l10n,
      metric,
      value: value == null ? null : format.value(value),
      caption: hasTarget
          ? _share(l10n, values, value ?? 0, target, format.value(target))
          : value == null
          ? l10n.healthNoDataToday
          : l10n.healthNoTarget,
      context: hasTarget
          ? HealthProgressBar(share: (value ?? 0) / target)
          : _trend(l10n, metric),
    );
  }

  Widget _fastingCard(
    BuildContext context,
    AppLocalizations l10n,
    HealthValueFormatter values,
  ) {
    final fast = overview.latestFast;
    if (fast == null) {
      return _card(
        l10n,
        HealthMetric.fasting,
        value: null,
        caption: l10n.healthNotFasting,
      );
    }
    if (!fast.isInProgress) {
      return _card(
        l10n,
        HealthMetric.fasting,
        value: values.duration(fast.secondsAt(fast.startedAt)),
        caption: [
          l10n.healthLastFast,
          HealthDayLabels.of(
            context,
            overview.today,
          ).day(CalendarDay.ofLocal(fast.startedAt)),
        ].join(' \u00b7 '),
      );
    }
    final target =
        (fast is FastingSession ? fast.targetSeconds : null) ??
        overview.dashboard.targets?.fastingSeconds;
    return RunningClock(
      isRunning: true,
      builder: (context, now) {
        final seconds = fast.secondsAt(now);
        final hasTarget = target != null && target > 0;
        return _card(
          l10n,
          HealthMetric.fasting,
          value: values.elapsed(seconds),
          caption: hasTarget
              ? _share(
                  l10n,
                  values,
                  seconds.toDouble(),
                  target.toDouble(),
                  values.duration(target),
                )
              : l10n.healthFastInProgress,
          context: hasTarget
              ? HealthProgressBar(share: seconds / target)
              : null,
        );
      },
    );
  }

  Widget _bowelMovementsCard(
    AppLocalizations l10n,
    HealthValueFormatter values,
  ) {
    final count = overview.dashboard.bowelMovements ?? 0;
    final target = overview.dashboard.targets?.bowelMovements;
    final hasTarget = target != null && target > 0;
    return _card(
      l10n,
      HealthMetric.bowelMovements,
      value: l10n.healthCountToday(values.integer(count)),
      caption: hasTarget
          ? l10n.healthTarget(values.integer(target))
          : l10n.healthNoTarget,
      context: hasTarget ? HealthProgressBar(share: count / target) : null,
    );
  }

  static String _share(
    AppLocalizations l10n,
    HealthValueFormatter values,
    double value,
    double target,
    String targetLabel,
  ) => l10n.healthShareOfTarget(
    values.percent(value / target * 100),
    targetLabel,
  );
}

/// The heading of a group of cards or of a list.
class HealthGroupHeader extends StatelessWidget {
  const HealthGroupHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: UIConstants.paddingLarge,
        bottom: UIConstants.paddingMedium,
      ),
      child: Semantics(
        header: true,
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}
