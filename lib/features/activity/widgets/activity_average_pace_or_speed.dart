import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/services/activity_stats_formatter.dart';
import 'package:endurain/l10n/app_localizations.dart';

/// The label and value of the average pace (a run, walk or hike) or average
/// speed (any other activity) of [record].
///
/// A record without a moving time holds the mean of its point speeds, which is
/// no distance over time and so no pace: it shows the speed.
({String label, String value}) averagePaceOrSpeed(
  LocalActivityRecord record, {
  required AppLocalizations l10n,
  required ActivityStatsFormatter formatter,
  required String locale,
}) {
  final speed = record.averageSpeedMetersPerSecond;
  return record.movingDurationSeconds != null &&
          ActivityStatsFormatter.showsPace(record.activityType)
      ? (label: l10n.activityStatPace, value: formatter.formatPace(speed))
      : (
          label: l10n.activityHistoryAverageSpeed,
          value: formatter.formatSpeed(speed, locale: locale),
        );
}
