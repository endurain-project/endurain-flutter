import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/services/activity_stats_formatter.dart';
import 'package:endurain/features/activity/widgets/activity_stats_formatter_scope.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class ActivityStatsDisplay extends StatelessWidget {
  const ActivityStatsDisplay({super.key, required this.state, this.formatter});

  final ActivityRecordingState state;

  /// Optional override (tests). When null the formatter is resolved from the
  /// active locale and unit preference.
  final ActivityStatsFormatter? formatter;

  @override
  Widget build(BuildContext context) {
    if (!_shouldShowStats) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final formatter = this.formatter ?? context.statsFormatter;
    final stats = state.track.stats;
    final durationSeconds = stats.durationSeconds > state.elapsedDurationSeconds
        ? stats.durationSeconds
        : state.elapsedDurationSeconds;
    // Prefer the live sensor reading so a current bpm shows immediately, even
    // before the next distance-filtered GPS point lands. Fall back to the
    // per-point value (e.g. Android, where the native recorder stamps points).
    final heartRateBpm = state.currentHeartRateBpm ?? stats.currentHeartRateBpm;
    final powerWatts = state.currentPowerWatts ?? stats.currentPowerWatts;
    final cadenceRpm = state.currentCadenceRpm ?? stats.currentCadenceRpm;
    final laps = state.recordingLaps;

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 8,
      children: [
        _StatItem(
          label: l10n.activityStatDuration,
          value: formatter.formatDuration(durationSeconds),
        ),
        _StatItem(
          label: l10n.activityStatDistance,
          value: formatter.formatDistance(stats.distanceMeters, locale: locale),
        ),
        _StatItem(
          label: ActivityStatsFormatter.showsPace(state.activityType)
              ? l10n.activityStatPace
              : l10n.activityStatSpeed,
          value: formatter.formatLivePaceOrSpeed(
            stats,
            activityType: state.activityType,
            locale: locale,
          ),
        ),
        // Always shown (like pace/speed): displays "-" until a reading arrives.
        _StatItem(
          label: l10n.activityStatHeartRate,
          value: formatter.formatHeartRate(heartRateBpm),
        ),
        // Power and cadence are shown only once a reading arrives, so users
        // without those sensors are not shown perpetually empty tiles.
        if (powerWatts != null)
          _StatItem(
            label: l10n.activityStatPower,
            value: formatter.formatPower(powerWatts),
          ),
        if (cadenceRpm != null)
          _StatItem(
            label: l10n.activityStatCadence,
            value: formatter.formatCadence(cadenceRpm),
          ),
        // The running lap's time, once a lap is marked.
        if (laps.isNotEmpty)
          _StatItem(
            label: l10n.activityLapNumber(laps.last.number),
            value: formatter.formatDuration(laps.last.durationSeconds),
          ),
      ],
    );
  }

  bool get _shouldShowStats {
    return state.status == ActivityRecordingStatus.recording ||
        state.status == ActivityRecordingStatus.paused ||
        state.status == ActivityRecordingStatus.stopping ||
        state.status == ActivityRecordingStatus.completed;
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // One node per stat, so a screen reader reads "Distance, 5.2 km" instead
    // of the label and the value as two unrelated texts.
    return MergeSemantics(
      child: ConstrainedBox(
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
      ),
    );
  }
}
