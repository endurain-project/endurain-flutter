import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/core/utils/health_day_labels.dart';
import 'package:endurain/core/utils/health_value_formatter.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_record.dart';
import 'package:endurain/features/health/widgets/health_data_label.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:endurain/shared/state/health_value_formatter_scope.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// One of the values of a record. `range` tells between what it varied.
typedef _Detail = ({String label, String value, String? range});

/// Everything that would be sent for one day: each value, and the app it comes
/// from.
class HealthDataDayScreen extends StatelessWidget {
  const HealthDataDayScreen({super.key, required this.records})
    : assert(records.length > 0, 'A day without records is not listed.');

  /// The records of the day.
  final List<HealthMetricRecord> records;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final valueStyle = Theme.of(context).textTheme.bodyLarge;
    return AdaptiveScaffold(
      title: HealthDayLabels.of(
        context,
        CalendarDay.ofLocal(DateTime.now()),
      ).day(records.first.day),
      body: ListView(
        padding: readableContentPadding(context),
        children: [
          for (final kind in HealthMetricKind.values)
            for (final record in records)
              if (record.kind == kind)
                Padding(
                  padding: const EdgeInsets.only(
                    bottom: UIConstants.paddingStandard,
                  ),
                  child: AdaptiveListSection(
                    header: kind.localizedLabel(l10n),
                    children: [
                      AdaptiveListTile(
                        title: record.originName ?? record.originApp,
                        subtitle: _asleepTime(context, l10n, record),
                        leading: kind.icon,
                        trailing: Text(
                          kind.formatValue(context, record.value),
                          style: valueStyle,
                        ),
                      ),
                      for (final detail in _details(
                        l10n,
                        context.healthValues,
                        record.payload,
                      ))
                        AdaptiveListTile(
                          title: detail.label,
                          subtitle: detail.range,
                          trailing: Text(detail.value, style: valueStyle),
                        ),
                    ],
                  ),
                ),
        ],
      ),
    );
  }

  /// When the night began and ended by the clock on the wall.
  static String? _asleepTime(
    BuildContext context,
    AppLocalizations l10n,
    HealthMetricRecord record,
  ) {
    final start = record.payload['sleep_start_time_local'];
    final end = record.payload['sleep_end_time_local'];
    if (start is! String || end is! String) return null;
    final time = DateFormat.jm(Localizations.localeOf(context).toLanguageTag());
    return l10n.healthDataFromTo(
      time.format(DateTime.parse(start)),
      time.format(DateTime.parse(end)),
    );
  }

  /// What [payload] has besides the value itself, in the order people read a
  /// night: stages first, then what was measured. Only what is sent is shown,
  /// so this reads the fields of `POST /health/import`.
  static List<_Detail> _details(
    AppLocalizations l10n,
    HealthValueFormatter values,
    Map<String, Object?> payload,
  ) {
    _Detail? row(
      String label,
      String field,
      String Function(double value) format, {
      String? range,
    }) => switch (payload[field]) {
      final num value => (
        label: label,
        value: format(value.toDouble()),
        range: range,
      ),
      _ => null,
    };
    String duration(double seconds) => values.duration(seconds.round());
    String percent(double percent) => values.percent(percent, decimals: 1);

    return [
      ?row(l10n.healthStageDeep, 'deep_sleep_seconds', duration),
      ?row(l10n.healthStageLight, 'light_sleep_seconds', duration),
      ?row(l10n.healthStageRem, 'rem_sleep_seconds', duration),
      ?row(l10n.healthStageAwake, 'awake_sleep_seconds', duration),
      ?row(
        l10n.healthMetricRestingHeartRate,
        'resting_heart_rate',
        values.heartRate,
      ),
      ?row(
        l10n.healthHeartRate,
        'avg_heart_rate',
        values.heartRate,
        range: switch ((payload['min_heart_rate'], payload['max_heart_rate'])) {
          (final int lowest, final int highest) => l10n.healthDataFromTo(
            values.integer(lowest),
            values.integer(highest),
          ),
          _ => null,
        },
      ),
      ?row(
        l10n.healthHrvRmssd,
        'overnight_hrv_ms',
        values.heartRateVariability,
      ),
      ?row(
        l10n.healthHrvSdnn,
        'overnight_hrv_sdnn_ms',
        values.heartRateVariability,
      ),
      ?row(l10n.healthBloodOxygen, 'avg_spo2_percent', percent),
      ?row(l10n.healthBreathing, 'avg_respiration', values.breathing),
      ?row(
        l10n.healthMetricSkinTemperature,
        'avg_skin_temp_celsius',
        values.temperature,
      ),
      ?row(
        l10n.healthDataSkinTemperatureChange,
        'avg_skin_temp_deviation',
        values.temperatureDifference,
      ),
      ?row(l10n.healthBodyFat, 'body_fat_percent', percent),
      ?row(l10n.healthBodyWater, 'body_water_percent', percent),
    ];
  }
}
