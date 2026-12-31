import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_record.dart';
import 'package:endurain/features/health/models/health_metric_sample.dart';
import 'package:endurain/features/health/models/health_night.dart';

/// The most stages the server takes for one night.
const _maxStages = 1440;

/// The most steps the server takes for one day.
const _maxSteps = 2147483647;

/// The names of the stages the server knows. Sleep without a stage counts
/// towards the total only.
const _stageTypes = {
  HealthSleepPhase.light: 'light',
  HealthSleepPhase.deep: 'deep',
  HealthSleepPhase.rem: 'rem',
  HealthSleepPhase.awake: 'awake',
};

/// Turns daily health data into the records of `POST /health/import`.
///
/// A value outside the range the server accepts is left out, so one bad
/// measurement does not cost the rest of its record, and values are rounded to
/// what the server shows, so reading the same data twice gives the same
/// record. All days are those of the phone's time zone.
class HealthMetricMapper {
  const HealthMetricMapper({required this.stepsOrigin});

  /// The health store itself: its step total is made from all apps together.
  final ({String app, String name}) stepsOrigin;

  List<HealthMetricRecord> steps(Map<CalendarDay, int> totals) => [
    for (final MapEntry(key: day, value: steps) in totals.entries)
      if (steps > 0 && steps <= _maxSteps)
        HealthMetricRecord(
          kind: HealthMetricKind.steps,
          day: day,
          originApp: stepsOrigin.app,
          originName: stepsOrigin.name,
          value: steps.toDouble(),
          payload: {'date': '$day', 'steps': steps},
        ),
  ];

  /// The last weight of each day and app, with the last body fat and body
  /// water the same app measured that day.
  List<HealthMetricRecord> weights(List<HealthMetricSample> measurements) {
    final fat = _lastPerDay(measurements, HealthMetricSampleType.bodyFat);
    final water = _lastPerDay(
      measurements,
      HealthMetricSampleType.bodyWaterMass,
    );
    final weights = _lastPerDay(measurements, HealthMetricSampleType.weight);
    return [
      for (final MapEntry(:key, value: sample) in weights.entries)
        if (_inRange(sample.value, 0, 500, decimals: 2) case final weight?
            when weight > 0)
          _record(
            HealthMetricKind.weight,
            day: key.$2,
            sample: sample,
            value: weight,
            fields: {
              'weight_kg': weight,
              'body_fat_percent': _inRange(
                fat[key]?.value,
                0,
                100,
                decimals: 1,
              ),
              // Health Connect has kilograms of water, the server a share of
              // the weight.
              'body_water_percent': switch (water[key]) {
                final mass? => _inRange(
                  mass.value / sample.value * 100,
                  0,
                  100,
                  decimals: 1,
                ),
                null => null,
              },
            },
          ),
    ];
  }

  /// The water each app recorded in a day, added up.
  List<HealthMetricRecord> water(List<HealthMetricSample> measurements) {
    final drinks = <(String, CalendarDay), List<HealthMetricSample>>{};
    for (final sample in measurements) {
      if (sample.type != HealthMetricSampleType.water) continue;
      final day = CalendarDay.ofLocal(sample.start);
      drinks.putIfAbsent((sample.originApp, day), () => []).add(sample);
    }
    return [
      for (final MapEntry(:key, value: samples) in drinks.entries)
        if (_inRange(
              samples.fold(0, (sum, sample) => sum! + sample.value),
              0,
              20000,
            )
            case final millilitres? when millilitres > 0)
          _record(
            HealthMetricKind.water,
            day: key.$2,
            sample: samples.first,
            value: millilitres,
            fields: {'amount_ml': millilitres.round()},
          ),
    ];
  }

  /// [night] with what the same app measured during it, and the resting heart
  /// rate it has for the day.
  HealthMetricRecord sleep(
    HealthNight night, {
    HealthNightHeartRate? heartRate,
    List<HealthMetricSample> measurements = const [],
  }) {
    Iterable<double> during(HealthMetricSampleType type) => measurements
        .where(
          (sample) =>
              sample.type == type &&
              sample.originApp == night.originApp &&
              sample.start.isBefore(night.end) &&
              !sample.end.isBefore(night.start),
        )
        .map((sample) => sample.value);

    final resting = _lastPerDay(
      measurements,
      HealthMetricSampleType.restingHeartRate,
    )[(night.originApp, night.day)];
    final oxygen = during(HealthMetricSampleType.bloodOxygen).toList();
    double? average(
      HealthMetricSampleType type,
      double low,
      double high, {
      int decimals = 1,
    }) => _inRange(_average(during(type)), low, high, decimals: decimals);
    final hasStages = night.hasStages;

    return HealthMetricRecord(
      kind: HealthMetricKind.sleep,
      day: night.day,
      originApp: night.originApp,
      originName: night.originName,
      value: night.asleepSeconds.toDouble(),
      payload: _withoutNulls({
        'date': '${night.day}',
        'sleep_start_time_gmt': _utc(night.start),
        'sleep_end_time_gmt': _utc(night.end),
        'sleep_start_time_local': _localClock(night.start),
        'sleep_end_time_local': _localClock(night.end),
        'total_sleep_seconds': night.asleepSeconds,
        'awake_sleep_seconds': night.secondsOf(HealthSleepPhase.awake),
        'awake_count': night.awakeCount,
        if (hasStages) ...{
          'deep_sleep_seconds': night.secondsOf(HealthSleepPhase.deep),
          'light_sleep_seconds': night.secondsOf(HealthSleepPhase.light),
          'rem_sleep_seconds': night.secondsOf(HealthSleepPhase.rem),
          'sleep_stages': _stages(night),
        },
        'resting_heart_rate': _wholeInRange(resting?.value, 20, 220),
        'avg_heart_rate': _wholeInRange(heartRate?.average, 20, 220),
        'min_heart_rate': _wholeInRange(heartRate?.lowest, 20, 220),
        'max_heart_rate': _wholeInRange(heartRate?.highest, 20, 220),
        'overnight_hrv_ms': average(HealthMetricSampleType.hrvRmssd, 1, 300),
        'overnight_hrv_sdnn_ms': average(
          HealthMetricSampleType.hrvSdnn,
          1,
          500,
        ),
        'avg_spo2_percent': _inRange(_average(oxygen), 70, 100, decimals: 1),
        'lowest_spo2_percent': _wholeInRange(
          oxygen.isEmpty ? null : oxygen.reduce((a, b) => a < b ? a : b),
          70,
          100,
        ),
        'avg_respiration': average(
          HealthMetricSampleType.respiratoryRate,
          0,
          100,
        ),
        'avg_skin_temp_celsius': average(
          HealthMetricSampleType.skinTemperature,
          20,
          45,
          decimals: 2,
        ),
        'avg_skin_temp_deviation': average(
          HealthMetricSampleType.skinTemperatureDeviation,
          double.negativeInfinity,
          double.infinity,
          decimals: 2,
        ),
      }),
    );
  }

  /// The stages the server knows, or `null` when there are more than it takes:
  /// the totals still go.
  static List<Map<String, Object?>>? _stages(HealthNight night) {
    final stages = [
      for (final stage in night.stages)
        if (_stageTypes[stage.phase] case final type?)
          {
            'stage_type': type,
            'start_time_gmt': _utc(stage.start),
            'end_time_gmt': _utc(stage.end),
            'duration_seconds': stage.end.difference(stage.start).inSeconds,
          },
    ];
    return stages.length <= _maxStages ? stages : null;
  }

  static HealthMetricRecord _record(
    HealthMetricKind kind, {
    required CalendarDay day,
    required HealthMetricSample sample,
    required double value,
    required Map<String, Object?> fields,
  }) => HealthMetricRecord(
    kind: kind,
    day: day,
    originApp: sample.originApp,
    originName: sample.originName,
    value: value,
    payload: _withoutNulls({'date': '$day', ...fields}),
  );

  /// The last measurement of [type] of each app and day.
  static Map<(String, CalendarDay), HealthMetricSample> _lastPerDay(
    List<HealthMetricSample> measurements,
    HealthMetricSampleType type,
  ) {
    final last = <(String, CalendarDay), HealthMetricSample>{};
    for (final sample in measurements) {
      if (sample.type != type) continue;
      final key = (sample.originApp, CalendarDay.ofLocal(sample.end));
      final other = last[key];
      if (other == null || sample.end.isAfter(other.end)) last[key] = sample;
    }
    return last;
  }

  static double? _average(Iterable<double> values) =>
      values.isEmpty ? null : values.reduce((a, b) => a + b) / values.length;

  static double? _inRange(
    double? value,
    double low,
    double high, {
    int decimals = 0,
  }) {
    if (value == null || !value.isFinite) return null;
    final rounded = double.parse(value.toStringAsFixed(decimals));
    return rounded < low || rounded > high ? null : rounded;
  }

  static int? _wholeInRange(double? value, double low, double high) =>
      _inRange(value, low, high)?.round();

  static Map<String, Object?> _withoutNulls(Map<String, Object?> fields) => {
    for (final MapEntry(:key, :value) in fields.entries) key: ?value,
  };

  static String _utc(DateTime instant) => instant.toUtc().toIso8601String();

  /// The time a clock on the wall showed, without a time zone.
  static String _localClock(DateTime instant) {
    final local = instant.toLocal();
    return DateTime.utc(
      local.year,
      local.month,
      local.day,
      local.hour,
      local.minute,
      local.second,
    ).toIso8601String().replaceFirst('Z', '');
  }
}
