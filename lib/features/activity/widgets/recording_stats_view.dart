import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';
import 'package:endurain/features/activity/models/split_interval.dart';
import 'package:endurain/features/activity/services/activity_stats_formatter.dart';
import 'package:endurain/features/activity/services/split_tracker.dart';
import 'package:endurain/features/activity/widgets/activity_stats_formatter_scope.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The live stats of a recording in large type: distance largest, then time
/// and pace or speed, then the sensor readings, the splits when [splits] is
/// given, and the running and last laps once a lap is marked.
///
/// Fills the width it is given and sizes to its content, scaling a value down
/// rather than wrapping it when text is large.
class RecordingStatsView extends StatelessWidget {
  const RecordingStatsView({
    super.key,
    required this.state,
    this.splits,
    this.formatter,
  });

  final ActivityRecordingState state;

  /// The splits of the recording, or `null` to leave them out.
  final SplitProgress? splits;

  /// Optional override (tests). When null the formatter is resolved from the
  /// active locale and unit preference.
  final ActivityStatsFormatter? formatter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context).textTheme;
    final locale = context.numberFormatLocale;
    final formatter = this.formatter ?? context.statsFormatter;
    final stats = state.track.stats;
    // Prefer the live sensor reading so a current bpm shows immediately, even
    // before the next GPS point lands; fall back to the per-point value.
    final heartRateBpm = state.currentHeartRateBpm ?? stats.currentHeartRateBpm;
    final powerWatts = state.currentPowerWatts ?? stats.currentPowerWatts;
    final cadenceRpm = state.currentCadenceRpm ?? stats.currentCadenceRpm;
    final laps = state.recordingLaps;
    String lapValue(RecordingLap lap) => l10n.activityLapProgress(
      formatter.formatDuration(lap.durationSeconds),
      formatter.formatDistance(lap.distanceMeters, locale: locale),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _BigStat(
          label: l10n.activityStatDistance,
          value: formatter.formatDistance(stats.distanceMeters, locale: locale),
          style: theme.displayLarge,
        ),
        const SizedBox(height: UIConstants.paddingLarge),
        _StatRow(
          style: theme.displaySmall,
          stats: [
            (
              l10n.activityStatDuration,
              formatter.formatDuration(state.displayDurationSeconds),
            ),
            (
              ActivityStatsFormatter.showsPace(state.activityType)
                  ? l10n.activityStatPace
                  : l10n.activityStatSpeed,
              formatter.formatLivePaceOrSpeed(
                stats,
                activityType: state.activityType,
                locale: locale,
              ),
            ),
          ],
        ),
        const SizedBox(height: UIConstants.paddingLarge),
        _StatRow(
          style: theme.headlineMedium,
          stats: [
            // Always shown, "-" until a reading arrives.
            (
              l10n.activityStatHeartRate,
              formatter.formatHeartRate(heartRateBpm),
            ),
            // Power and cadence only once a reading arrives, so users without
            // those sensors are not shown perpetually empty values.
            if (powerWatts != null)
              (l10n.activityStatPower, formatter.formatPower(powerWatts)),
            if (cadenceRpm != null)
              (l10n.activityStatCadence, formatter.formatCadence(cadenceRpm)),
          ],
        ),
        if (splits case final splits?) ...[
          const SizedBox(height: UIConstants.paddingLarge),
          _StatRow(
            style: theme.titleLarge,
            stats: [
              (
                l10n.activitySplitCurrent,
                _splitValue(splits.current, splits.unit, formatter, locale),
              ),
              (
                l10n.activitySplitLast,
                _splitValue(splits.last, splits.unit, formatter, locale),
              ),
            ],
          ),
        ],
        if (laps.length >= 2) ...[
          const SizedBox(height: UIConstants.paddingLarge),
          _StatRow(
            style: theme.titleLarge,
            stats: [
              (l10n.activityLapNumber(laps.last.number), lapValue(laps.last)),
              (l10n.activityLapLast, lapValue(laps[laps.length - 2])),
            ],
          ),
        ],
      ],
    );
  }

  /// A split holds time for a distance split and distance for a time split.
  static String _splitValue(
    double? value,
    SplitIntervalUnit unit,
    ActivityStatsFormatter formatter,
    String locale,
  ) {
    if (value == null) {
      return '-';
    }
    return unit == SplitIntervalUnit.distance
        ? formatter.formatDuration(value.round())
        : formatter.formatDistance(value, locale: locale);
  }
}

/// Stats side by side, sharing the width.
class _StatRow extends StatelessWidget {
  const _StatRow({required this.stats, required this.style});

  /// Each stat's label and value.
  final List<(String, String)> stats;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (label, value) in stats)
          Expanded(
            child: _BigStat(label: label, value: value, style: style),
          ),
      ],
    );
  }
}

class _BigStat extends StatelessWidget {
  const _BigStat({
    required this.label,
    required this.value,
    required this.style,
  });

  final String label;
  final String value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // One node per stat, so a screen reader reads "Distance, 5.2 km" instead
    // of the label and the value as two unrelated texts.
    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: theme.textTheme.labelLarge,
            textAlign: TextAlign.center,
          ),
          // Scaled down rather than wrapped when the text size is large.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              // Equal-width digits, so the value does not jitter as it ticks.
              style: style?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}
