import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/features/activity/services/activity_stats_formatter.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/state/measurement_system_scope.dart';
import 'package:flutter/widgets.dart';

/// Resolves an [ActivityStatsFormatter] for the current locale and unit
/// preference.
///
/// Single place where the three inputs a formatter needs (localized unit
/// symbols, the resolved [MeasurementSystem], and the locale used for number
/// grouping/decimals) are combined, so screens do not each re-derive them.
///
/// Reading these during `build` subscribes the widget to [MeasurementSystemScope],
/// so it rebuilds when the unit preference changes.
extension ActivityStatsFormatterScope on BuildContext {
  /// The device's locale, including its region subtag.
  ///
  /// Deliberately NOT `Localizations.localeOf`: that returns the app's
  /// *resolved* locale, which is language-only (`en`, `pt`, ...) because the
  /// supported-locale list carries no regions. Resolving `en-US` against it
  /// yields plain `en`, so region-based defaults would never trigger. The
  /// platform locale keeps the region the OS reported.
  Locale get deviceLocale => View.of(this).platformDispatcher.locale;

  /// The unit system to display: the user's explicit choice when set,
  /// otherwise the operating-system setting with a device-region fallback.
  ///
  /// Falls back to the device-region default when there is no
  /// [MeasurementSystemScope] ancestor, so a widget rendered in isolation
  /// (previews, widget tests) still formats correctly instead of throwing.
  MeasurementSystem get measurementSystem =>
      MeasurementSystemScope.of(this, deviceLocale);

  /// [measurementSystem] without a rebuild dependency, for event handlers.
  MeasurementSystem get currentMeasurementSystem =>
      MeasurementSystemScope.of(this, deviceLocale, listen: false);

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
