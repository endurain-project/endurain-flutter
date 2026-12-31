import 'package:endurain/core/utils/health_value_formatter.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/state/measurement_system_scope.dart';
import 'package:flutter/widgets.dart';

/// Resolves a [HealthValueFormatter] for the current locale and unit
/// preference.
extension HealthValueFormatterScope on BuildContext {
  /// A formatter bound to the active locale and unit preference. Reading it
  /// during `build` rebuilds the widget when the preference changes.
  HealthValueFormatter get healthValues =>
      HealthValueFormatter(AppLocalizations.of(this)!, measurementSystem);
}
