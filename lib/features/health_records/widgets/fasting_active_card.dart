import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/utils/date_time_formatting.dart';
import 'package:endurain/features/health_records/models/fasting_session.dart';
import 'package:endurain/features/health_records/widgets/fasting_label.dart';
import 'package:endurain/features/health_records/widgets/health_progress_bar.dart';
import 'package:endurain/features/health_records/widgets/health_value_text.dart';
import 'package:endurain/features/health_records/widgets/running_clock.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/state/health_value_formatter_scope.dart';
import 'package:material_ui/material_ui.dart';

/// The fast in progress: how long it has lasted and how far its target is.
class FastingActiveCard extends StatelessWidget {
  const FastingActiveCard({
    super.key,
    required this.fast,
    this.now = DateTime.now,
  });

  final FastingSession fast;
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context).textTheme;
    final values = context.healthValues;
    final type = fast.type;
    final target = fast.targetSeconds;
    return AdaptiveCard(
      child: Padding(
        padding: const EdgeInsets.all(UIConstants.paddingStandard),
        child: RunningClock(
          isRunning: true,
          now: now,
          builder: (context, now) {
            final seconds = fast.secondsAt(now);
            final hasTarget = target != null && target > 0;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [
                    l10n.healthFastInProgress,
                    ?type?.localizedLabel(l10n, values),
                  ].join(' \u00b7 '),
                  style: theme.bodyMedium,
                ),
                HealthValueText(
                  values.elapsed(seconds),
                  style: theme.displaySmall,
                ),
                if (hasTarget) ...[
                  const SizedBox(height: UIConstants.paddingCompact),
                  HealthProgressBar(share: seconds / target),
                  const SizedBox(height: UIConstants.paddingSmall),
                  Text(
                    l10n.healthShareOfTarget(
                      values.percent(seconds / target * 100),
                      values.duration(target),
                    ),
                    style: theme.bodyMedium,
                  ),
                ],
                const SizedBox(height: UIConstants.paddingCompact),
                Text(
                  l10n.healthFastStarted(
                    formatLocalDateTime(context, fast.startedAt),
                  ),
                  style: theme.bodyMedium,
                ),
                if (hasTarget)
                  Text(
                    seconds >= target
                        ? l10n.healthFastTargetReached
                        : l10n.healthFastReachesTarget(
                            formatLocalDateTime(
                              context,
                              fast.startedAt.add(Duration(seconds: target)),
                            ),
                          ),
                    style: theme.bodyMedium,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
