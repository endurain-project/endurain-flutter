import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_sample.dart';

/// A stretch of one stage in a [HealthNight].
typedef HealthNightStage = ({
  HealthSleepPhase phase,
  DateTime start,
  DateTime end,
});

/// The heart rate between the start and the end of a night, in beats per
/// minute.
typedef HealthNightHeartRate = ({
  double average,
  double lowest,
  double highest,
});

/// One night's sleep as one app recorded it, from falling asleep to waking up
/// for good.
class HealthNight {
  const HealthNight({
    required this.originApp,
    required this.originName,
    required this.sourceId,
    required this.stages,
  });

  /// The bundle id or package name of the app that recorded it.
  final String originApp;

  /// The name people know [originApp] by, or null when it is not known.
  final String? originName;

  /// The platform's id of the app or device that recorded it, by which the
  /// heart rate it measured is found.
  final String sourceId;

  /// In order, without overlaps; the first and the last are asleep. Never
  /// empty, and never [HealthSleepPhase.inBed].
  final List<HealthNightStage> stages;

  DateTime get start => stages.first.start;
  DateTime get end => stages.last.end;

  /// The local day the night ended, which is the day it counts for.
  CalendarDay get day => CalendarDay.ofLocal(end);

  /// Whether the app told light, deep and REM sleep apart.
  bool get hasStages => stages.any(
    (stage) => switch (stage.phase) {
      HealthSleepPhase.light ||
      HealthSleepPhase.deep ||
      HealthSleepPhase.rem => true,
      _ => false,
    },
  );

  /// The time asleep, in whatever stage.
  int get asleepSeconds => stages
      .where((stage) => stage.phase != HealthSleepPhase.awake)
      .fold(0, (sum, stage) => sum + _seconds(stage));

  int secondsOf(HealthSleepPhase phase) => stages
      .where((stage) => stage.phase == phase)
      .fold(0, (sum, stage) => sum + _seconds(stage));

  /// How often the user woke up in between.
  int get awakeCount =>
      stages.where((stage) => stage.phase == HealthSleepPhase.awake).length;

  static int _seconds(HealthNightStage stage) =>
      stage.end.difference(stage.start).inSeconds;
}
