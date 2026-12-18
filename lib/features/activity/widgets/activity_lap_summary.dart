import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';
import 'package:endurain/features/activity/services/activity_stats_formatter.dart';
import 'package:endurain/l10n/app_localizations.dart';

/// The label ("Lap 3") and summary (time, distance and pace, or speed for an
/// [activityType] measured by speed) of [lap], as the lists of laps show it.
({String label, String value}) lapSummary(
  RecordingLap lap, {
  required ActivityType activityType,
  required AppLocalizations l10n,
  required ActivityStatsFormatter formatter,
  required String locale,
}) {
  final speed = lap.averageSpeedMetersPerSecond;
  return (
    label: l10n.activityLapNumber(lap.number),
    value: l10n.activityLapSummary(
      formatter.formatDuration(lap.durationSeconds),
      formatter.formatDistance(lap.distanceMeters, locale: locale),
      ActivityStatsFormatter.showsPace(activityType)
          ? formatter.formatPace(speed)
          : formatter.formatSpeed(speed, locale: locale),
    ),
  );
}
