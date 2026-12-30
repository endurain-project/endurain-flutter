import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_range.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/state/health_value_formatter_scope.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// How [HealthMetricKind]s are named and drawn.
extension HealthMetricKindLabel on HealthMetricKind {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    HealthMetricKind.steps => l10n.healthMetricSteps,
    HealthMetricKind.sleep => l10n.healthMetricSleep,
    HealthMetricKind.weight => l10n.healthMetricWeight,
    HealthMetricKind.water => l10n.healthMetricWater,
  };

  AdaptiveIcon get icon => switch (this) {
    HealthMetricKind.steps => const AdaptiveIcon(
      materialIcon: Icons.directions_walk,
      cupertinoIcon: Icons.directions_walk,
    ),
    HealthMetricKind.sleep => const AdaptiveIcon(
      materialIcon: Icons.bedtime_outlined,
      cupertinoIcon: CupertinoIcons.moon,
    ),
    HealthMetricKind.weight => const AdaptiveIcon(
      materialIcon: Icons.monitor_weight_outlined,
      cupertinoIcon: Icons.monitor_weight_outlined,
    ),
    HealthMetricKind.water => const AdaptiveIcon(
      materialIcon: Icons.water_drop_outlined,
      cupertinoIcon: CupertinoIcons.drop,
    ),
  };

  /// A record's [value] (see `HealthMetricRecord.value`) on its own, such as
  /// `6,238` or `7 h 28 min`.
  String formatValue(BuildContext context, double value) {
    final values = context.healthValues;
    return switch (this) {
      HealthMetricKind.steps => values.steps(value.round()),
      HealthMetricKind.sleep => values.duration(value.round()),
      HealthMetricKind.weight => values.weight(value),
      HealthMetricKind.water => values.water(value),
    };
  }
}

extension HealthMetricRangeLabel on HealthMetricRange {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    HealthMetricRange.last30Days => l10n.healthSyncRange30Days,
    HealthMetricRange.last90Days => l10n.healthDataRange90Days,
    HealthMetricRange.lastYear => l10n.healthSyncRangeYear,
    HealthMetricRange.all => l10n.healthSyncRangeAll,
  };
}

/// The time of [instant], with its day unless that is today.
String formatHealthTime(BuildContext context, DateTime instant) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final local = instant.toLocal();
  final isToday =
      CalendarDay.ofLocal(local) == CalendarDay.ofLocal(DateTime.now());
  final format = isToday
      ? DateFormat.jm(locale)
      : DateFormat.MMMd(locale).add_jm();
  return format.format(local);
}
