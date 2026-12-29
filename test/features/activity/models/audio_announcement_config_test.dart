import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/audio_announcement_config.dart';
import 'package:endurain/features/activity/models/audio_announcement_settings.dart';
import 'package:endurain/features/activity/models/split_interval.dart';
import 'package:endurain/features/activity/services/activity_track_outlier_filter.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = AppLocalizationsEn();

  group('AudioAnnouncementConfig.build', () {
    test('resolves metric unit templates and the master/duck flags', () {
      final settings = AudioAnnouncementSettings.defaults().copyWith(
        masterEnabled: true,
        duckOtherAudio: false,
      );

      final config = AudioAnnouncementConfig.build(
        l10n: l10n,
        settings: settings,
        interval: const SplitInterval(),
        activityType: ActivityType.run,
        measurementSystem: MeasurementSystem.metric,
        languageTag: 'en-US',
      );

      expect(config.enabled, isTrue);
      expect(config.duckOtherAudio, isFalse);
      expect(config.useImperialUnits, isFalse);
      expect(config.languageTag, 'en-US');
      expect(config.intervalUnit, SplitIntervalUnit.distance);
      expect(config.distanceIntervalMeters, 1000);
      expect(config.metric, AudioAnnouncementMetric.pace);
      expect(config.distanceUnitTemplate, contains('km'));
      expect(
        config.distanceUnitTemplate,
        contains(AudioAnnouncementConfig.valuePlaceholder),
      );
      // The value is a duration in words, not a clock time.
      expect(config.metricUnitTemplate, '{value} per kilometer');
      expect(config.metricLabel, l10n.activityStatPace);
    });

    test('enabled rides use imperial speed and a five-mile default', () {
      final config = AudioAnnouncementConfig.build(
        l10n: l10n,
        settings: AudioAnnouncementSettings.defaults().copyWith(
          masterEnabled: true,
        ),
        interval: SplitInterval.defaultsFor(
          ActivityType.ride,
          measurementSystem: MeasurementSystem.imperial,
        ),
        activityType: ActivityType.ride,
        measurementSystem: MeasurementSystem.imperial,
        languageTag: 'en-US',
      );

      expect(config.useImperialUnits, isTrue);
      expect(config.enabled, isTrue);
      expect(config.metric, AudioAnnouncementMetric.speed);
      expect(config.distanceIntervalMeters, 5 * UnitConversions.metersPerMile);
      expect(config.distanceUnitTemplate, contains('mi'));
      expect(config.metricUnitTemplate, contains('mph'));
      expect(config.metricLabel, l10n.activityStatSpeed);
    });

    test('other activities are disabled until explicitly enabled', () {
      AudioAnnouncementConfig build(AudioAnnouncementSettings settings) {
        return AudioAnnouncementConfig.build(
          l10n: l10n,
          settings: settings,
          interval: const SplitInterval(),
          activityType: ActivityType.other,
          measurementSystem: MeasurementSystem.metric,
          languageTag: 'en-US',
        );
      }

      final base = AudioAnnouncementSettings.defaults().copyWith(
        masterEnabled: true,
      );

      expect(build(base).enabled, isFalse);
      expect(build(base.withEnabled(ActivityType.other, true)).enabled, isTrue);
    });

    test('a type switched off announces nothing', () {
      final config = AudioAnnouncementConfig.build(
        l10n: l10n,
        settings: AudioAnnouncementSettings.defaults()
            .copyWith(masterEnabled: true)
            .withEnabled(ActivityType.run, false),
        interval: const SplitInterval(),
        activityType: ActivityType.run,
        measurementSystem: MeasurementSystem.metric,
        languageTag: 'en-US',
      );

      expect(config.enabled, isFalse);
    });

    test('uses the split interval it is given', () {
      final config = AudioAnnouncementConfig.build(
        l10n: l10n,
        settings: AudioAnnouncementSettings.defaults(),
        interval: const SplitInterval(
          unit: SplitIntervalUnit.time,
          timeSeconds: 600,
        ),
        activityType: ActivityType.hike,
        measurementSystem: MeasurementSystem.metric,
        languageTag: 'en-US',
      );

      expect(config.intervalUnit, SplitIntervalUnit.time);
      expect(config.timeIntervalSeconds, 600);
    });

    test('message template preserves lap and overall metric tokens', () {
      final config = AudioAnnouncementConfig.build(
        l10n: l10n,
        settings: AudioAnnouncementSettings.defaults(),
        interval: const SplitInterval(),
        activityType: ActivityType.run,
        measurementSystem: MeasurementSystem.metric,
        languageTag: 'en-US',
      );

      expect(
        config.messageTemplate,
        contains(AudioAnnouncementConfig.distancePlaceholder),
      );
      expect(
        config.messageTemplate,
        contains(AudioAnnouncementConfig.durationPlaceholder),
      );
      expect(
        config.messageTemplate,
        contains(AudioAnnouncementConfig.lapMetricPlaceholder),
      );
      expect(
        config.messageTemplate,
        contains(AudioAnnouncementConfig.overallMetricPlaceholder),
      );
    });

    test('lap template preserves the lap number and lap tokens', () {
      final config = AudioAnnouncementConfig.build(
        l10n: l10n,
        settings: AudioAnnouncementSettings.defaults(),
        interval: const SplitInterval(),
        activityType: ActivityType.run,
        measurementSystem: MeasurementSystem.metric,
        languageTag: 'en-US',
      );

      expect(
        config.lapMessageTemplate,
        l10n.audioAnnouncementsSpokenLap(
          AudioAnnouncementConfig.lapPlaceholder,
          AudioAnnouncementConfig.durationPlaceholder,
          AudioAnnouncementConfig.distancePlaceholder,
          AudioAnnouncementConfig.lapMetricPlaceholder,
        ),
      );
      for (final placeholder in [
        AudioAnnouncementConfig.lapPlaceholder,
        AudioAnnouncementConfig.durationPlaceholder,
        AudioAnnouncementConfig.distancePlaceholder,
        AudioAnnouncementConfig.lapMetricPlaceholder,
      ]) {
        expect(config.lapMessageTemplate, contains(placeholder));
      }
    });

    test('master opt-out keeps transition cues disabled', () {
      final config = AudioAnnouncementConfig.build(
        l10n: l10n,
        settings: AudioAnnouncementSettings.defaults(),
        interval: const SplitInterval(),
        activityType: ActivityType.run,
        measurementSystem: MeasurementSystem.metric,
        languageTag: 'en-US',
      );

      expect(config.enabled, isFalse);
      expect(config.autoPausedMessage, 'Recording paused');
      expect(config.autoResumedMessage, 'Recording resumed');
    });

    test('toChannelMap serializes every field', () {
      final config = AudioAnnouncementConfig.build(
        l10n: l10n,
        settings: AudioAnnouncementSettings.defaults().copyWith(
          masterEnabled: true,
        ),
        interval: const SplitInterval(),
        activityType: ActivityType.run,
        measurementSystem: MeasurementSystem.metric,
        languageTag: 'en-US',
      );

      final map = config.toChannelMap();

      expect(map['enabled'], isTrue);
      expect(map['duckOtherAudio'], isTrue);
      expect(map['intervalUnit'], 'distance');
      expect(map['distanceIntervalMeters'], 1000);
      expect(map['timeIntervalSeconds'], 300);
      expect(map['useImperialUnits'], isFalse);
      expect(map['metric'], 'pace');
      expect(map['languageTag'], 'en-US');
      expect(map['distanceUnitTemplate'], isA<String>());
      expect(map['metricUnitTemplate'], isA<String>());
      expect(map['metricLabel'], l10n.activityStatPace);
      expect(map['messageTemplate'], isA<String>());
      expect(map['lapMessageTemplate'], config.lapMessageTemplate);
      expect(map['autoPausedMessage'], 'Recording paused');
      expect(map['autoResumedMessage'], 'Recording resumed');
      expect(map['noPaceMessage'], l10n.audioAnnouncementsNoPace);
      expect(
        map['maxSpeedMetersPerSecond'],
        ActivityTrackOutlierFilter.maxSpeedMetersPerSecond(ActivityType.run),
      );
    });
  });
}
