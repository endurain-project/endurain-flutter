import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/utils/health_value_formatter.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/widgets/health_card.dart';
import 'package:endurain/features/health_records/widgets/health_value_text.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/state/health_value_formatter_scope.dart';
import 'package:material_ui/material_ui.dart';

typedef _Measurement = ({String label, String value, String? caption});

/// What was measured during a night, and nothing for what was not.
class HealthNightMeasurements extends StatelessWidget {
  const HealthNightMeasurements({super.key, required this.night});

  final SleepRecord night;

  /// Whether [night] has any measurement.
  static bool hasAny(SleepRecord night) =>
      night.averageHeartRate != null ||
      night.restingHeartRate != null ||
      night.hrvMs != null ||
      night.hrvSdnnMs != null ||
      night.averageBloodOxygen != null ||
      night.averageRespiration != null ||
      night.skinTemperature != null ||
      night.skinTemperatureDeviation != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final measurements = _measurements(
      AppLocalizations.of(context)!,
      context.healthValues,
    );
    return HealthCardGrid(
      children: [
        for (final (:label, :value, :caption) in measurements)
          AdaptiveCard(
            child: Padding(
              padding: const EdgeInsets.all(UIConstants.paddingMedium),
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: theme.bodyMedium),
                    const SizedBox(height: UIConstants.paddingSmall),
                    HealthValueText(value),
                    if (caption != null) Text(caption, style: theme.bodySmall),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  List<_Measurement> _measurements(
    AppLocalizations l10n,
    HealthValueFormatter values,
  ) {
    final lowestHeartRate = night.lowestHeartRate;
    final highestHeartRate = night.highestHeartRate;
    final skinTemperature = night.skinTemperature;
    final skinTemperatureDeviation = night.skinTemperatureDeviation;
    return [
      if (night.averageHeartRate case final average?)
        (
          label: l10n.healthHeartRate,
          value: values.heartRate(average.toDouble()),
          caption: lowestHeartRate == null || highestHeartRate == null
              ? null
              : l10n.healthLowToHigh(
                  values.integer(lowestHeartRate),
                  values.integer(highestHeartRate),
                ),
        ),
      if (night.restingHeartRate case final resting?)
        (
          label: l10n.healthMetricRestingHeartRate,
          value: values.heartRate(resting.toDouble()),
          caption: null,
        ),
      if (night.hrvMs case final hrv?)
        (
          label: l10n.healthHrvRmssd,
          value: values.heartRateVariability(hrv),
          caption: switch (night.hrvStatus) {
            HrvStatus.balanced => l10n.healthHrvBalanced,
            HrvStatus.unbalanced => l10n.healthHrvUnbalanced,
            HrvStatus.low => l10n.healthHrvLow,
            HrvStatus.poor => l10n.healthHrvPoor,
            null => null,
          },
        ),
      if (night.hrvSdnnMs case final hrv?)
        (
          label: l10n.healthHrvSdnn,
          value: values.heartRateVariability(hrv),
          caption: null,
        ),
      if (night.averageBloodOxygen case final oxygen?)
        (
          label: l10n.healthBloodOxygen,
          value: values.percent(oxygen, decimals: 1),
          caption: switch (night.lowestBloodOxygen) {
            final lowest? => l10n.healthLowestValue(
              values.percent(lowest.toDouble()),
            ),
            null => null,
          },
        ),
      if (night.averageRespiration case final breaths?)
        (
          label: l10n.healthBreathing,
          value: values.breathing(breaths),
          caption: null,
        ),
      if (skinTemperature != null)
        (
          label: l10n.healthMetricSkinTemperature,
          value: values.temperature(skinTemperature),
          caption: null,
        ),
      if (skinTemperatureDeviation != null)
        (
          label: l10n.healthMetricSkinTemperature,
          value: values.temperatureDifference(skinTemperatureDeviation),
          caption: l10n.healthFromBaseline,
        ),
    ];
  }
}
