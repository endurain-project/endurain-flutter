import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Formats health values for display, in the app's language and unit system.
///
/// Values are always supplied in the units the server and the health stores
/// use (kilograms, millilitres, seconds, degrees Celsius) and converted here,
/// so changing the unit preference never rewrites a record.
class HealthValueFormatter {
  const HealthValueFormatter(this._l10n, this.system);

  final AppLocalizations _l10n;
  final MeasurementSystem system;

  bool get _isImperial => system == MeasurementSystem.imperial;

  /// A mass, such as `70.4 kg` or `155.2 lb`.
  String weight(double kilograms) => _isImperial
      ? _l10n.unitPound(decimal(UnitConversions.kilogramsToPounds(kilograms)))
      : _l10n.unitKilogram(decimal(kilograms));

  /// A volume, such as `1,250 ml` or `42.3 fl oz`.
  String water(double milliliters) => _isImperial
      ? _l10n.unitFluidOunce(
          decimal(UnitConversions.millilitersToFluidOunces(milliliters)),
        )
      : _l10n.unitMilliliter(integer(milliliters.round()));

  /// A count of steps, such as `8,431`.
  String steps(int count) => integer(count);

  /// A duration to the minute, such as `7 h 28 min`, `45 min` or `16 h`.
  String duration(int seconds) {
    final minutes = (seconds < 0 ? 0 : seconds / Duration.secondsPerMinute)
        .round();
    final hours = minutes ~/ Duration.minutesPerHour;
    final rest = minutes % Duration.minutesPerHour;
    if (hours == 0) return _l10n.durationMinutes(integer(rest));
    if (rest == 0) return _l10n.durationHours(integer(hours));
    return _l10n.durationHoursMinutes(integer(hours), integer(rest));
  }

  /// [value] with the language's separators, without decimals.
  String integer(int value) =>
      NumberFormat.decimalPattern(_l10n.localeName).format(value);

  /// [value] with one decimal, as body values are measured.
  String decimal(double value) => NumberFormat.decimalPatternDigits(
    locale: _l10n.localeName,
    decimalDigits: 1,
  ).format(value);
}
