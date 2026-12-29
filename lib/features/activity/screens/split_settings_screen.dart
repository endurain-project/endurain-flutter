import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/core/utils/dialog_utils.dart';
import 'package:endurain/features/activity/controllers/split_settings_controller.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/split_interval.dart';
import 'package:endurain/features/activity/widgets/activity_stats_formatter_scope.dart';
import 'package:endurain/features/activity/widgets/activity_type_label.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Lets the user choose how long a split is for each activity type.
///
/// The split length is shared: the recording screen shows splits of this
/// length and the spoken announcements fire at the end of each one. The
/// app-lifetime [SplitSettingsController] is written to immediately, so a
/// change applies to the next recording even without reopening this screen.
class SplitSettingsScreen extends StatelessWidget {
  const SplitSettingsScreen({super.key, required this.controller});

  final SplitSettingsController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AdaptiveScaffold(
      title: l10n.splitSettingsTitle,
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          // Registers a dependency on the unit preference, so a units change
          // rebuilds the presets.
          final measurementSystem = context.measurementSystem;
          return ListView(
            padding: readableContentPadding(context),
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  bottom: UIConstants.paddingStandard,
                  left: UIConstants.paddingStandard,
                  right: UIConstants.paddingStandard,
                ),
                child: Text(
                  l10n.splitSettingsDescription,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              for (final type in ActivityType.values) ...[
                SplitIntervalCard(
                  activityType: type,
                  interval: controller.settings.intervalFor(
                    type,
                    measurementSystem: measurementSystem,
                  ),
                  measurementSystem: measurementSystem,
                  onChanged: (interval) => DialogUtils.showErrorOnFailure(
                    context,
                    controller.setInterval(type, interval),
                  ),
                ),
                const SizedBox(height: UIConstants.paddingMedium),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// One activity type's split length: distance or time, and the value, with
/// steppers to change it.
class SplitIntervalCard extends StatelessWidget {
  const SplitIntervalCard({
    super.key,
    required this.activityType,
    required this.interval,
    required this.measurementSystem,
    required this.onChanged,
  });

  final ActivityType activityType;
  final SplitInterval interval;
  final MeasurementSystem measurementSystem;
  final ValueChanged<SplitInterval> onChanged;

  double get _distanceUnitMeters =>
      measurementSystem == MeasurementSystem.imperial
      ? UnitConversions.metersPerMile
      : UnitConversions.metersPerKilometer;

  static const double _minDistanceUnits = 0.1;
  static const double _distanceStepUnits = 0.5;
  static const double _distanceStepEpsilon = 1e-9;
  static const int _timeStepSeconds = 60;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AdaptiveListSection(
      header: activityType.localizedLabel(l10n),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: UIConstants.paddingStandard,
            vertical: UIConstants.paddingCompact,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdaptiveSegmentedControl<SplitIntervalUnit>(
                labels: {
                  SplitIntervalUnit.distance: l10n.audioAnnouncementsByDistance,
                  SplitIntervalUnit.time: l10n.audioAnnouncementsByTime,
                },
                selected: interval.unit,
                onChanged: (unit) => onChanged(interval.copyWith(unit: unit)),
              ),
              const SizedBox(height: UIConstants.paddingMedium),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: l10n.audioAnnouncementsDecreaseInterval,
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () => _step(-1),
                  ),
                  Expanded(
                    child: Text(
                      _describe(context, l10n),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.audioAnnouncementsIncreaseInterval,
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () => _step(1),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _step(int direction) {
    if (interval.unit == SplitIntervalUnit.distance) {
      onChanged(
        interval.copyWith(distanceMeters: _steppedDistanceMeters(direction)),
      );
    } else {
      onChanged(
        interval.copyWith(
          timeSeconds: interval.timeSeconds + direction * _timeStepSeconds,
        ),
      );
    }
  }

  double _steppedDistanceMeters(int direction) {
    final currentUnits = interval.distanceMeters / _distanceUnitMeters;
    final maxUnits =
        (SplitInterval.maxDistanceMeters /
                _distanceUnitMeters /
                _distanceStepUnits)
            .floor() *
        _distanceStepUnits;

    if (direction > 0 && currentUnits > maxUnits) {
      return interval.distanceMeters;
    }

    final stepIndex = direction > 0
        ? ((currentUnits + _distanceStepEpsilon) / _distanceStepUnits).floor() +
              1
        : ((currentUnits - _distanceStepEpsilon) / _distanceStepUnits).ceil() -
              1;
    final nextUnits =
        (stepIndex < 1 ? _minDistanceUnits : stepIndex * _distanceStepUnits)
            .clamp(_minDistanceUnits, maxUnits);
    return nextUnits * _distanceUnitMeters;
  }

  String _describe(BuildContext context, AppLocalizations l10n) {
    if (interval.unit == SplitIntervalUnit.time) {
      final minutes = (interval.timeSeconds / 60).round();
      return l10n.audioAnnouncementsIntervalTime('$minutes');
    }
    final isImperial = measurementSystem == MeasurementSystem.imperial;
    final displayValue = isImperial
        ? UnitConversions.metersToMiles(interval.distanceMeters)
        : UnitConversions.metersToKilometers(interval.distanceMeters);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final formatted = NumberFormat('0.0', locale).format(displayValue);
    final unit = isImperial ? l10n.unitMile('') : l10n.unitKilometer('');
    return l10n.audioAnnouncementsIntervalDistance(formatted, unit.trim());
  }
}
