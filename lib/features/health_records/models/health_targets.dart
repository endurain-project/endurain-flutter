import 'package:endurain/core/utils/json_parsing.dart';

/// What the user aims for. A target that is not set is `null`.
class HealthTargets {
  const HealthTargets({
    required this.version,
    this.weightKg,
    this.steps,
    this.sleepSeconds,
    this.fastingSeconds,
    this.waterMl,
    this.bowelMovements,
  });

  factory HealthTargets.fromJson(Map<String, dynamic> json) {
    return HealthTargets(
      version: jsonRequiredInt(json['version'], 'version'),
      weightKg: jsonDouble(json['weight_kg']),
      steps: jsonInt(json['steps']),
      sleepSeconds: jsonInt(json['sleep_seconds']),
      fastingSeconds: jsonInt(json['fasting_seconds']),
      waterMl: jsonDouble(json['water_ml']),
      bowelMovements: jsonInt(json['poop_count']),
    );
  }

  /// The version an edit is checked against.
  final int version;
  final double? weightKg;
  final int? steps;
  final int? sleepSeconds;
  final int? fastingSeconds;
  final double? waterMl;

  /// Per day.
  final int? bowelMovements;
}
