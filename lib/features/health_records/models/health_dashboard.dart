import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/core/utils/json_parsing.dart';
import 'package:endurain/features/health_records/models/fasting_session.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/models/health_targets.dart';

/// The user's health today, as the server puts it together from the sources
/// they put first. A metric without data is `null`.
class HealthDashboard {
  const HealthDashboard({
    this.day,
    this.sleepSeconds,
    this.restingHeartRate,
    this.overnightHrvMs,
    this.hrvStatus,
    this.skinTemperatureDeviation,
    this.weightKg,
    this.weightDay,
    this.bmi,
    this.steps,
    this.waterMl,
    this.bowelMovements,
    this.fasting,
    this.targets,
  });

  factory HealthDashboard.fromJson(Map<String, dynamic> json) {
    final sleep = jsonObject(json['sleep']);
    final weight = jsonObject(json['weight']);
    final fasting = jsonObject(json['fasting']);
    final targets = jsonObject(json['targets']);
    return HealthDashboard(
      day: CalendarDay.tryParse(json['date']),
      sleepSeconds: jsonInt(sleep?['total_sleep_seconds']),
      restingHeartRate: jsonInt(sleep?['resting_heart_rate']),
      overnightHrvMs: jsonDouble(sleep?['overnight_hrv_ms']),
      hrvStatus: HrvStatus.fromJson(sleep?['hrv_status']),
      skinTemperatureDeviation: jsonDouble(sleep?['avg_skin_temp_deviation']),
      weightKg: jsonDouble(weight?['weight_kg']),
      weightDay: CalendarDay.tryParse(weight?['date']),
      bmi: jsonDouble(weight?['bmi']),
      steps: jsonInt(jsonObject(json['steps'])?['steps']),
      waterMl: jsonDouble(jsonObject(json['water'])?['amount_ml']),
      bowelMovements: jsonInt(jsonObject(json['poop'])?['count']),
      fasting: fasting == null ? null : FastingSummary.fromJson(fasting),
      targets: targets == null ? null : HealthTargets.fromJson(targets),
    );
  }

  /// The day the values belong to, in the time zone of the user's profile;
  /// `null` from a server that does not say.
  final CalendarDay? day;

  final int? sleepSeconds;
  final int? restingHeartRate;

  /// The rMSSD of the night.
  final double? overnightHrvMs;
  final HrvStatus? hrvStatus;

  /// In degrees Celsius, from the source's own baseline.
  final double? skinTemperatureDeviation;

  /// The latest weight, measured on [weightDay].
  final double? weightKg;
  final CalendarDay? weightDay;
  final double? bmi;

  final int? steps;
  final double? waterMl;
  final int? bowelMovements;

  /// The fast in progress, or else the latest one.
  final FastingSummary? fasting;
  final HealthTargets? targets;

  /// Whether no metric has a value.
  bool get isEmpty =>
      sleepSeconds == null &&
      restingHeartRate == null &&
      overnightHrvMs == null &&
      skinTemperatureDeviation == null &&
      weightKg == null &&
      steps == null &&
      waterMl == null &&
      (bowelMovements ?? 0) == 0 &&
      fasting == null;
}
