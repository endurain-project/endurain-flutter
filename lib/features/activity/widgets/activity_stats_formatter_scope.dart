import 'package:endurain/features/activity/services/activity_stats_formatter.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/state/measurement_system_scope.dart';
import 'package:flutter/widgets.dart';

/// Resolves an [ActivityStatsFormatter] for the current locale and unit
/// preference.
///
/// Single place where the three inputs a formatter needs (localized unit
/// symbols, the resolved unit system, and the locale used for number
/// grouping/decimals) are combined, so screens do not each re-derive them.
///
/// Reading these during `build` subscribes the widget to [MeasurementSystemScope],
/// so it rebuilds when the unit preference changes.
extension ActivityStatsFormatterScope on BuildContext {
  /// A formatter bound to the active locale and unit preference.
  ActivityStatsFormatter get statsFormatter {
    return ActivityStatsFormatter.of(
      AppLocalizations.of(this)!,
      system: measurementSystem,
    );
  }

  /// The BCP 47 tag used for number formatting (grouping and decimals).
  String get numberFormatLocale => Localizations.localeOf(this).toLanguageTag();
}
