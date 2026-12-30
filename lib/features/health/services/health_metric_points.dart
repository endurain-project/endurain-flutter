import 'package:endurain/features/health/models/health_metric_sample.dart';
import 'package:endurain/features/health/services/health_data_origin.dart';
import 'package:health/health.dart';

/// Turns the plugin's points into samples: one unit per type on both
/// platforms, and the app each came from. Points of Endurain's own apps, and of
/// apps the server would not accept, are left out.
///
/// `androidAppNames` holds the names of Android apps by package name.
class HealthMetricPoints {
  const HealthMetricPoints({this.androidAppNames = const {}});

  final Map<String, String?> androidAppNames;

  List<HealthMetricSample> measurements(Iterable<HealthDataPoint> points) => [
    for (final point in points)
      if (_origin(point) case final origin?)
        for (final (type, value) in _values(point))
          HealthMetricSample(
            type: type,
            start: point.dateFrom,
            end: point.dateTo,
            value: value,
            originApp: origin.app,
            originName: origin.name,
          ),
  ];

  /// The phases of sleep in [points].
  ///
  /// A Health Connect session whose stages tell nothing about sleep counts as
  /// asleep from start to end; the time awake in it is still taken off.
  List<HealthSleepSample> sleep(Iterable<HealthDataPoint> points) {
    // The stages of a session carry its id.
    final staged = {
      for (final point in points)
        if (_sleepPhases[point.type] case final phase?
            when phase != HealthSleepPhase.awake)
          point.uuid,
    };
    return [
      for (final point in points)
        if (point.type == HealthDataType.SLEEP_SESSION
                ? (staged.contains(point.uuid) ? null : HealthSleepPhase.asleep)
                : _sleepPhases[point.type]
            case final phase?)
          if (_origin(point) case final origin?)
            HealthSleepSample(
              phase: phase,
              start: point.dateFrom,
              end: point.dateTo,
              sourceId: healthWritingAppId(point),
              originApp: origin.app,
              originName: origin.name,
            ),
    ];
  }

  HealthDataOrigin? _origin(HealthDataPoint point) {
    final appId = healthWritingAppId(point);
    if (isEndurainApp(appId)) return null;
    return healthDataOrigin(point, androidAppName: androidAppNames[appId]);
  }

  static const _sleepPhases = {
    HealthDataType.SLEEP_AWAKE: HealthSleepPhase.awake,
    HealthDataType.SLEEP_AWAKE_IN_BED: HealthSleepPhase.awake,
    HealthDataType.SLEEP_OUT_OF_BED: HealthSleepPhase.awake,
    HealthDataType.SLEEP_ASLEEP: HealthSleepPhase.asleep,
    HealthDataType.SLEEP_LIGHT: HealthSleepPhase.light,
    HealthDataType.SLEEP_DEEP: HealthSleepPhase.deep,
    HealthDataType.SLEEP_REM: HealthSleepPhase.rem,
  };

  static Iterable<(HealthMetricSampleType, double)> _values(
    HealthDataPoint point,
  ) {
    final value = point.value;
    if (value is SkinTemperatureHealthValue) {
      final celsius = value.temperature;
      return [
        (
          HealthMetricSampleType.skinTemperatureDeviation,
          value.temperatureDelta,
        ),
        if (celsius != null) (HealthMetricSampleType.skinTemperature, celsius),
      ];
    }
    if (value is! NumericHealthValue) return const [];
    final number = value.numericValue.toDouble();
    // HealthKit has shares of one, Health Connect percentages.
    final percent = point.sourcePlatform == HealthPlatformType.appleHealth
        ? number * 100
        : number;
    return switch (point.type) {
      HealthDataType.WEIGHT => [(HealthMetricSampleType.weight, number)],
      HealthDataType.BODY_FAT_PERCENTAGE => [
        (HealthMetricSampleType.bodyFat, percent),
      ],
      HealthDataType.BODY_WATER_MASS => [
        (HealthMetricSampleType.bodyWaterMass, number),
      ],
      // The plugin reads litres.
      HealthDataType.WATER => [(HealthMetricSampleType.water, number * 1000)],
      HealthDataType.RESTING_HEART_RATE => [
        (HealthMetricSampleType.restingHeartRate, number),
      ],
      HealthDataType.HEART_RATE_VARIABILITY_SDNN => [
        (HealthMetricSampleType.hrvSdnn, number),
      ],
      HealthDataType.HEART_RATE_VARIABILITY_RMSSD => [
        (HealthMetricSampleType.hrvRmssd, number),
      ],
      HealthDataType.BLOOD_OXYGEN => [
        (HealthMetricSampleType.bloodOxygen, percent),
      ],
      HealthDataType.RESPIRATORY_RATE => [
        (HealthMetricSampleType.respiratoryRate, number),
      ],
      HealthDataType.SLEEP_WRIST_TEMPERATURE => [
        (HealthMetricSampleType.skinTemperature, number),
      ],
      _ => const [],
    };
  }
}
