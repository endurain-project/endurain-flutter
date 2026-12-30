import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/core/utils/json_parsing.dart';

/// What one data source says of one day: its weight, steps, water or night.
sealed class HealthRecord {
  const HealthRecord({
    required this.id,
    required this.version,
    required this.day,
    required this.sourceId,
    required this.isOwnEntry,
  });

  /// Reads the members every record has.
  HealthRecord.fromJson(Map<String, dynamic> json)
    : id = jsonRequiredString(json['id'], 'id'),
      version = jsonRequiredInt(json['version'], 'version'),
      day = jsonRequiredDay(json['date'], 'date'),
      sourceId = jsonRequiredString(json['data_source_id'], 'data_source_id'),
      isOwnEntry = json['source'] == _manualSource;

  static const String _manualSource = 'manual';

  final String id;

  /// The version an edit is checked against.
  final int version;
  final CalendarDay day;

  /// The data source the record belongs to.
  final String sourceId;

  /// Whether the user entered it themselves. Only those can be edited.
  final bool isOwnEntry;
}

/// The step count of a day.
class StepsRecord extends HealthRecord {
  StepsRecord.fromJson(super.json)
    : steps = jsonInt(json['steps']),
      super.fromJson();

  final int? steps;
}

/// The water drunk on a day, in total.
class WaterRecord extends HealthRecord {
  WaterRecord.fromJson(super.json)
    : milliliters = jsonDouble(json['amount_ml']),
      super.fromJson();

  final double? milliliters;
}

/// The weight measured on a day, with the body composition when known.
class WeightRecord extends HealthRecord {
  WeightRecord.fromJson(super.json)
    : kilograms = jsonDouble(json['weight_kg']),
      bmi = jsonDouble(json['bmi']),
      bodyFatPercent = jsonDouble(json['body_fat_percent']),
      bodyWaterPercent = jsonDouble(json['body_water_percent']),
      boneMassKg = jsonDouble(json['bone_mass_kg']),
      muscleMassKg = jsonDouble(json['muscle_mass_kg']),
      super.fromJson();

  final double? kilograms;
  final double? bmi;
  final double? bodyFatPercent;
  final double? bodyWaterPercent;
  final double? boneMassKg;
  final double? muscleMassKg;
}

/// Every record of a day, the one Endurain uses first.
class HealthDay<T extends HealthRecord> {
  const HealthDay({required this.day, required this.records});

  factory HealthDay.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> record) parse,
  ) {
    final records = [
      for (final record in jsonObjects(json['records'], 'records'))
        parse(record),
    ];
    if (records.isEmpty) throw const FormatException('A day without records');
    return HealthDay(
      day: jsonRequiredDay(json['date'], 'date'),
      records: records,
    );
  }

  final CalendarDay day;
  final List<T> records;

  /// The record that gives the day its value.
  T get used => records.first;

  /// The one the user entered, or `null`.
  T? get ownEntry => records.where((record) => record.isOwnEntry).firstOrNull;
}

/// How a night's heart rate variability compares with the usual, as its
/// source judges it.
enum HrvStatus {
  balanced,
  unbalanced,
  low,
  poor;

  static HrvStatus? fromJson(Object? value) => value is String
      ? values.where((status) => status.name == value.toLowerCase()).firstOrNull
      : null;
}

/// A stage of sleep, from the lightest to the deepest as a night's chart
/// stacks them.
enum SleepStageType {
  awake,
  rem,
  light,
  deep;

  static SleepStageType? fromJson(Object? value) =>
      values.where((type) => type.name == value).firstOrNull;
}

/// A stretch of a night spent in one stage.
class SleepStage {
  const SleepStage({
    required this.type,
    required this.start,
    required this.end,
  });

  /// The stage in [json], or `null` when it has no place on a timeline: no
  /// known type, or no start and end.
  static SleepStage? tryParse(Map<String, dynamic> json) {
    final type = SleepStageType.fromJson(json['stage_type']);
    final start = jsonDateTime(json['start_time_gmt']);
    final end = jsonDateTime(json['end_time_gmt']);
    if (type == null || start == null || end == null || !end.isAfter(start)) {
      return null;
    }
    return SleepStage(type: type, start: start, end: end);
  }

  final SleepStageType type;
  final DateTime start;
  final DateTime end;
}

/// One night, dated by the day it ended.
///
/// The lists leave [stages] out and only say in [hasStages] whether there are
/// any; reading the night by its id brings them.
class SleepRecord extends HealthRecord {
  SleepRecord.fromJson(super.json)
    : startedAt = jsonDateTime(json['sleep_start_time_gmt']),
      endedAt = jsonDateTime(json['sleep_end_time_gmt']),
      localStart = _wallClock(json['sleep_start_time_local']),
      localEnd = _wallClock(json['sleep_end_time_local']),
      totalSeconds = jsonInt(json['total_sleep_seconds']),
      stageSeconds = {
        SleepStageType.deep: ?jsonInt(json['deep_sleep_seconds']),
        SleepStageType.light: ?jsonInt(json['light_sleep_seconds']),
        SleepStageType.rem: ?jsonInt(json['rem_sleep_seconds']),
        SleepStageType.awake: ?jsonInt(json['awake_sleep_seconds']),
      },
      awakeCount = jsonInt(json['awake_count']),
      score = jsonInt(json['sleep_score_overall']),
      isScoredByEndurain = json['sleep_score_origin'] == 'endurain',
      restingHeartRate = jsonInt(json['resting_heart_rate']),
      averageHeartRate = jsonInt(json['avg_heart_rate']),
      lowestHeartRate = jsonInt(json['min_heart_rate']),
      highestHeartRate = jsonInt(json['max_heart_rate']),
      hrvMs = jsonDouble(json['overnight_hrv_ms']),
      hrvSdnnMs = jsonDouble(json['overnight_hrv_sdnn_ms']),
      hrvStatus = HrvStatus.fromJson(json['hrv_status']),
      averageBloodOxygen = jsonDouble(json['avg_spo2_percent']),
      lowestBloodOxygen = jsonInt(json['lowest_spo2_percent']),
      averageRespiration = jsonDouble(json['avg_respiration']),
      skinTemperature = jsonDouble(json['avg_skin_temp_celsius']),
      skinTemperatureDeviation = jsonDouble(json['avg_skin_temp_deviation']),
      stages = [
        for (final stage in jsonObjects(
          json['sleep_stages'] ?? const <Object>[],
          'sleep_stages',
        ))
          ?SleepStage.tryParse(stage),
      ]..sort((a, b) => a.start.compareTo(b.start)),
      hasStages =
          jsonBool(json['has_sleep_stages']) ?? json['sleep_stages'] != null,
      super.fromJson();

  /// Reads a clock time without an offset as if it were UTC, so that showing
  /// it never shifts it into another time zone.
  static DateTime? _wallClock(Object? value) =>
      value is String ? DateTime.tryParse('${value}Z') : null;

  final DateTime? startedAt;
  final DateTime? endedAt;

  /// The clock where the person slept, carried in a UTC [DateTime].
  final DateTime? localStart;
  final DateTime? localEnd;

  /// Time asleep, without the time awake.
  final int? totalSeconds;

  /// How long each stage lasted, for those the source measured.
  final Map<SleepStageType, int> stageSeconds;
  final int? awakeCount;

  /// 0 to 100.
  final int? score;

  /// Whether Endurain worked the score out, rather than the source.
  final bool isScoredByEndurain;
  final int? restingHeartRate;
  final int? averageHeartRate;
  final int? lowestHeartRate;
  final int? highestHeartRate;

  /// Heart rate variability as rMSSD.
  final double? hrvMs;

  /// Heart rate variability as SDNN, which Apple Health has. The two are not
  /// comparable.
  final double? hrvSdnnMs;
  final HrvStatus? hrvStatus;
  final double? averageBloodOxygen;
  final int? lowestBloodOxygen;

  /// Breaths per minute.
  final double? averageRespiration;

  /// In degrees Celsius.
  final double? skinTemperature;

  /// In degrees Celsius, from the source's own baseline.
  final double? skinTemperatureDeviation;

  /// Oldest first; empty in the lists.
  final List<SleepStage> stages;
  final bool hasStages;

  /// Every zone's offset is a multiple of this.
  static const int _offsetStepMinutes = 15;

  /// What to add to an instant to get the clock where the person slept, which
  /// may be another time zone than the phone's; `null` when the night does not
  /// say.
  Duration? get clockOffset {
    final localStart = this.localStart;
    // The first stage may start a little after the sleep does.
    final start = startedAt ?? stages.firstOrNull?.start;
    if (localStart == null || start == null) return null;
    final minutes = localStart.difference(start).inMinutes;
    return Duration(
      minutes: (minutes / _offsetStepMinutes).round() * _offsetStepMinutes,
    );
  }
}
