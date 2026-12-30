import 'package:endurain/core/models/calendar_day.dart';

/// A single measurement read from Apple Health or Health Connect.
enum HealthMetricSampleType {
  /// Kilograms.
  weight,

  /// Percent, 0 to 100.
  bodyFat,

  /// Kilograms.
  bodyWaterMass,

  /// Millilitres.
  water,

  /// Beats per minute.
  restingHeartRate,

  /// Heart rate variability as SDNN, in milliseconds.
  hrvSdnn,

  /// Heart rate variability as RMSSD, in milliseconds.
  hrvRmssd,

  /// Percent, 0 to 100.
  bloodOxygen,

  /// Breaths per minute.
  respiratoryRate,

  /// Degrees Celsius.
  skinTemperature,

  /// Difference from the user's usual skin temperature, in degrees Celsius.
  skinTemperatureDeviation,
}

/// One measurement, with the app that made it.
class HealthMetricSample {
  const HealthMetricSample({
    required this.type,
    required this.start,
    required this.end,
    required this.value,
    required this.originApp,
    this.originName,
  });

  final HealthMetricSampleType type;
  final DateTime start;
  final DateTime end;

  /// In the unit [type] names.
  final double value;

  /// The bundle id or package name of the app that made it.
  final String originApp;

  /// The name people know [originApp] by, or null when it is not known.
  final String? originName;
}

/// What the user did during a [HealthSleepSample].
enum HealthSleepPhase {
  awake,
  rem,
  light,
  deep,

  /// Asleep, without the stage.
  asleep,

  /// In bed, asleep or not.
  inBed,
}

/// A stretch of one [phase], as one app or device recorded it.
///
/// Apple Health stores a night as separate samples; Health Connect as a
/// session with stages, which arrive here as samples too.
class HealthSleepSample {
  const HealthSleepSample({
    required this.phase,
    required this.start,
    required this.end,
    required this.sourceId,
    required this.originApp,
    this.originName,
  });

  final HealthSleepPhase phase;
  final DateTime start;
  final DateTime end;

  /// The platform's id of the app or device, which [originApp] can stand for
  /// several of.
  final String sourceId;

  /// The bundle id or package name of the app that recorded it.
  final String originApp;

  /// The name people know [originApp] by, or null when it is not known.
  final String? originName;
}

/// The daily health data of some days, as the platform holds it.
class HealthMetricSamples {
  const HealthMetricSamples({
    this.steps = const {},
    this.sleep = const [],
    this.measurements = const [],
  });

  /// The platform's step total of each day that has one.
  final Map<CalendarDay, int> steps;
  final List<HealthSleepSample> sleep;
  final List<HealthMetricSample> measurements;
}
