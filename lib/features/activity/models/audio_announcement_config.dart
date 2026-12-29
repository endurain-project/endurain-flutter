import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/audio_announcement_settings.dart';
import 'package:endurain/features/activity/models/split_interval.dart';
import 'package:endurain/features/activity/services/activity_track_outlier_filter.dart';
import 'package:endurain/l10n/app_localizations.dart';

enum AudioAnnouncementMetric {
  pace('pace'),
  speed('speed');

  const AudioAnnouncementMetric(this.apiValue);

  final String apiValue;
}

/// Immutable, fully localized configuration for the spoken progress
/// announcements a recording emits, handed to the native recorder at `start`.
///
/// Mirrors `BackgroundLocationConfig`: the UI layer resolves every localized
/// string once (from [AppLocalizations] and the active [MeasurementSystem])
/// and the native side never reaches back into Flutter for translations, so
/// announcements keep working while the app is backgrounded or the Flutter
/// engine is detached.
///
/// Unit messages are rendered with [valuePlaceholder] in place of the real
/// value. The native side only performs literal replacement, so it never has
/// to duplicate number-to-unit formatting rules for every supported locale.
class AudioAnnouncementConfig {
  const AudioAnnouncementConfig({
    required this.enabled,
    required this.duckOtherAudio,
    required this.intervalUnit,
    required this.distanceIntervalMeters,
    required this.timeIntervalSeconds,
    required this.useImperialUnits,
    required this.metric,
    required this.languageTag,
    required this.distanceUnitTemplate,
    required this.metricUnitTemplate,
    required this.metricLabel,
    required this.messageTemplate,
    this.lapMessageTemplate = '',
    this.autoPausedMessage = '',
    this.autoResumedMessage = '',
    this.noPaceMessage = '',
    required this.maxSpeedMetersPerSecond,
  });

  /// Sentinel substituted into the unit templates in place of a real value.
  static const String valuePlaceholder = '{value}';

  /// Sentinels substituted into [messageTemplate] in place of the rendered
  /// distance/duration/lap/overall fragments.
  static const String distancePlaceholder = '{distance}';
  static const String durationPlaceholder = '{duration}';
  static const String lapMetricPlaceholder = '{lapMetric}';
  static const String overallMetricPlaceholder = '{overallMetric}';

  /// Sentinel substituted into [lapMessageTemplate] in place of the number of
  /// the lap a Lap press closed.
  static const String lapPlaceholder = '{lap}';

  final bool enabled;
  final bool duckOtherAudio;
  final SplitIntervalUnit intervalUnit;
  final double distanceIntervalMeters;
  final int timeIntervalSeconds;
  final bool useImperialUnits;
  final AudioAnnouncementMetric metric;
  final String languageTag;
  final String distanceUnitTemplate;

  /// The unit of a pace, whose value the native side writes out as a duration
  /// ("5 minutes, 30 seconds"), or of a speed.
  final String metricUnitTemplate;
  final String metricLabel;
  final String messageTemplate;

  /// Spoken when a Lap press closes a lap, with [lapPlaceholder] and the
  /// lap's [durationPlaceholder], [distancePlaceholder] and
  /// [lapMetricPlaceholder] fragments.
  final String lapMessageTemplate;
  final String autoPausedMessage;
  final String autoResumedMessage;

  /// Spoken in place of a lap or overall pace slower than the slowest pace
  /// the app shows (`ActivityStatsFormatter.minPaceMetersPerSecond`); the
  /// native speech builders apply the same cutoff.
  final String noPaceMessage;

  /// The fastest step the native announcer counts as distance
  /// ([ActivityTrackOutlierFilter.maxSpeedMetersPerSecond]), so a spoken split
  /// covers the same distance as the one on screen.
  final double maxSpeedMetersPerSecond;

  /// Builds the config for [activityType] from the current [settings], the
  /// type's split [interval], [measurementSystem], and localized strings in
  /// [l10n].
  factory AudioAnnouncementConfig.build({
    required AppLocalizations l10n,
    required AudioAnnouncementSettings settings,
    required SplitInterval interval,
    required ActivityType activityType,
    required MeasurementSystem measurementSystem,
    required String languageTag,
  }) {
    final isImperial = measurementSystem == MeasurementSystem.imperial;
    final metric = activityType.isOnFoot
        ? AudioAnnouncementMetric.pace
        : AudioAnnouncementMetric.speed;
    return AudioAnnouncementConfig(
      enabled: settings.masterEnabled && settings.enabledFor(activityType),
      duckOtherAudio: settings.duckOtherAudio,
      intervalUnit: interval.unit,
      distanceIntervalMeters: interval.distanceMeters,
      timeIntervalSeconds: interval.timeSeconds,
      useImperialUnits: isImperial,
      metric: metric,
      languageTag: languageTag,
      distanceUnitTemplate: isImperial
          ? l10n.unitMile(valuePlaceholder)
          : l10n.unitKilometer(valuePlaceholder),
      metricUnitTemplate: switch ((metric, isImperial)) {
        (AudioAnnouncementMetric.pace, true) =>
          l10n.audioAnnouncementsPacePerMile(valuePlaceholder),
        (AudioAnnouncementMetric.pace, false) =>
          l10n.audioAnnouncementsPacePerKilometer(valuePlaceholder),
        (AudioAnnouncementMetric.speed, true) => l10n.unitMilesPerHour(
          valuePlaceholder,
        ),
        (AudioAnnouncementMetric.speed, false) => l10n.unitKilometersPerHour(
          valuePlaceholder,
        ),
      },
      metricLabel: metric == AudioAnnouncementMetric.pace
          ? l10n.activityStatPace
          : l10n.activityStatSpeed,
      messageTemplate: l10n.audioAnnouncementsSpokenMessage(
        distancePlaceholder,
        durationPlaceholder,
        lapMetricPlaceholder,
        overallMetricPlaceholder,
      ),
      lapMessageTemplate: l10n.audioAnnouncementsSpokenLap(
        lapPlaceholder,
        durationPlaceholder,
        distancePlaceholder,
        lapMetricPlaceholder,
      ),
      autoPausedMessage: l10n.audioAnnouncementsAutoPaused,
      autoResumedMessage: l10n.audioAnnouncementsAutoResumed,
      noPaceMessage: l10n.audioAnnouncementsNoPace,
      maxSpeedMetersPerSecond:
          ActivityTrackOutlierFilter.maxSpeedMetersPerSecond(activityType),
    );
  }

  /// Serializes this config for the native `start` method-channel call.
  Map<String, Object?> toChannelMap() {
    return {
      'enabled': enabled,
      'duckOtherAudio': duckOtherAudio,
      'intervalUnit': intervalUnit.toJson(),
      'distanceIntervalMeters': distanceIntervalMeters,
      'timeIntervalSeconds': timeIntervalSeconds,
      'useImperialUnits': useImperialUnits,
      'metric': metric.apiValue,
      'languageTag': languageTag,
      'distanceUnitTemplate': distanceUnitTemplate,
      'metricUnitTemplate': metricUnitTemplate,
      'metricLabel': metricLabel,
      'messageTemplate': messageTemplate,
      'lapMessageTemplate': lapMessageTemplate,
      'autoPausedMessage': autoPausedMessage,
      'autoResumedMessage': autoResumedMessage,
      'noPaceMessage': noPaceMessage,
      'maxSpeedMetersPerSecond': maxSpeedMetersPerSecond,
    };
  }
}
