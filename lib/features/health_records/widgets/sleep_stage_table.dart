import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/widgets/health_day_tile.dart';
import 'package:endurain/features/health_records/widgets/sleep_stage_label.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/state/health_value_formatter_scope.dart';
import 'package:material_ui/material_ui.dart';

/// How long each stage of a night lasted, the deepest first.
class SleepStageTable extends StatelessWidget {
  const SleepStageTable({super.key, required this.night});

  static const double _swatchSize = 12;

  final SleepRecord night;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final values = context.healthValues;
    final asleep = [
      for (final MapEntry(key: type, value: seconds)
          in night.stageSeconds.entries)
        if (type != SleepStageType.awake) seconds,
    ].fold(0, (sum, seconds) => sum + seconds);
    final awakeCount = night.awakeCount;
    return AdaptiveListSection(
      children: [
        for (final type in SleepStageType.values.reversed)
          if (night.stageSeconds[type] case final seconds?)
            HealthValueTile(
              leading: ExcludeSemantics(
                child: Container(
                  width: _swatchSize,
                  height: _swatchSize,
                  decoration: BoxDecoration(
                    color: type.color(context),
                    borderRadius: BorderRadius.circular(
                      UIConstants.paddingSmall,
                    ),
                  ),
                ),
              ),
              title: type.localizedLabel(l10n),
              subtitle: type == SleepStageType.awake
                  ? (awakeCount == null
                        ? null
                        : l10n.healthAwakeTimes(awakeCount))
                  : asleep == 0
                  ? null
                  : values.percent(seconds / asleep * 100),
              value: values.duration(seconds),
            ),
      ],
    );
  }
}
