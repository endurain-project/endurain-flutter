import 'package:endurain/core/utils/date_time_formatting.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/services/activity_stats_formatter_scope.dart';
import 'package:endurain/features/activity/widgets/activity_average_pace_or_speed.dart';
import 'package:endurain/features/activity/widgets/activity_type_label.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Summary shown once a recording completes, before or after the activity is
/// uploaded. It shows the stored [record], as the history does.
class ActivityCompletionSummary extends StatelessWidget {
  const ActivityCompletionSummary({super.key, required this.record});

  final LocalActivityRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final formatter = context.statsFormatter;
    final theme = Theme.of(context);
    final average = averagePaceOrSpeed(
      record,
      l10n: l10n,
      formatter: formatter,
      locale: locale,
    );

    final tiles = <Widget>[
      _SummaryMetricTile(
        label: l10n.activityStatDuration,
        value: formatter.formatDuration(record.durationSeconds),
      ),
      if (record.elapsedDurationSeconds != record.durationSeconds)
        _SummaryMetricTile(
          label: l10n.activityStatElapsedTime,
          value: formatter.formatDuration(record.elapsedDurationSeconds),
        ),
      _SummaryMetricTile(
        label: l10n.activityStatDistance,
        value: formatter.formatDistance(record.distanceMeters, locale: locale),
      ),
      _SummaryMetricTile(label: average.label, value: average.value),
      _SummaryMetricTile(
        label: l10n.activityStatMaxSpeed,
        value: formatter.formatSpeed(
          record.maxSpeedMetersPerSecond,
          locale: locale,
        ),
      ),
      if (record.elevationGainMeters != null)
        _SummaryMetricTile(
          label: l10n.activityStatElevationGain,
          value: formatter.formatElevation(
            record.elevationGainMeters,
            locale: locale,
          ),
        ),
      if (record.averageHeartRateBpm != null)
        _SummaryMetricTile(
          label: l10n.activityStatAvgHeartRate,
          value: formatter.formatHeartRate(record.averageHeartRateBpm),
        ),
      if (record.averagePowerWatts != null)
        _SummaryMetricTile(
          label: l10n.activityStatAvgPower,
          value: formatter.formatPower(record.averagePowerWatts),
        ),
      if (record.averageCadenceRpm != null)
        _SummaryMetricTile(
          label: l10n.activityStatAvgCadence,
          value: formatter.formatCadence(record.averageCadenceRpm),
        ),
      _SummaryMetricTile(
        label: l10n.activityHistoryPointCount,
        value: record.pointCount.toString(),
      ),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.activityHistorySummary,
          style: theme.textTheme.labelSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        Text(
          record.activityType.localizedLabel(l10n),
          style: theme.textTheme.titleSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        Text(
          formatLocalDateTime(context, record.startedAt),
          style: theme.textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          runSpacing: 8,
          children: tiles,
        ),
      ],
    );
  }
}

class _SummaryMetricTile extends StatelessWidget {
  const _SummaryMetricTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 60),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.titleSmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
