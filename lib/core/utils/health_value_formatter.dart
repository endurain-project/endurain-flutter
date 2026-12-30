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

  /// The difference between two masses, with its sign: `−1.7 kg`.
  String weightChange(double kilograms) => _isImperial
      ? _l10n.unitPound(
          _signed(UnitConversions.kilogramsToPounds(kilograms), decimal),
        )
      : _l10n.unitKilogram(_signed(kilograms, decimal));

  /// A volume, such as `1,250 ml` or `42.3 fl oz`.
  String water(double milliliters) => _isImperial
      ? _l10n.unitFluidOunce(
          decimal(UnitConversions.millilitersToFluidOunces(milliliters)),
        )
      : _l10n.unitMilliliter(integer(milliliters.round()));

  /// A count of steps, such as `8,431`.
  String steps(int count) => integer(count);

  /// Heartbeats per minute, such as `52 bpm`.
  String heartRate(double bpm) => _l10n.unitBpm(integer(bpm.round()));

  /// Heart rate variability, such as `64 ms`.
  String heartRateVariability(double milliseconds) =>
      _l10n.unitMilliseconds(integer(milliseconds.round()));

  /// Breaths per minute, such as `14.1/min`.
  String breathing(double perMinute) => _l10n.unitPerMinute(decimal(perMinute));

  /// A temperature, such as `36.4 °C` or `97.5 °F`.
  String temperature(double celsius) => _isImperial
      ? _l10n.unitDegreeFahrenheit(
          decimal(UnitConversions.celsiusToFahrenheit(celsius)),
        )
      : _l10n.unitDegreeCelsius(decimal(celsius));

  /// The difference between two temperatures, with its sign: `+0.2 °C`.
  String temperatureDifference(double celsius) => _isImperial
      ? _l10n.unitDegreeFahrenheit(
          _signed(
            UnitConversions.celsiusDifferenceToFahrenheit(celsius),
            decimal,
          ),
        )
      : _l10n.unitDegreeCelsius(_signed(celsius, decimal));

  /// A share given in percent, such as `96%` for 96, with up to [decimals]
  /// decimals.
  String percent(double percent, {int decimals = 0}) =>
      (NumberFormat.percentPattern(
        _l10n.localeName,
      )..maximumFractionDigits = decimals).format(percent / 100);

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

  /// The time that has passed on a running clock. Unlike [duration], a minute
  /// counts once it is over.
  String elapsed(int seconds) =>
      duration(seconds - seconds % Duration.secondsPerMinute);

  /// [value] with the language's separators, without decimals.
  String integer(int value) =>
      NumberFormat.decimalPattern(_l10n.localeName).format(value);

  /// [value] with one decimal, as body values are measured.
  String decimal(double value) => NumberFormat.decimalPatternDigits(
    locale: _l10n.localeName,
    decimalDigits: 1,
  ).format(value);

  /// [format]s [value] with a plus or a minus, and with neither when it shows
  /// as zero.
  static String _signed(double value, String Function(double) format) {
    final size = format(value.abs());
    if (size == format(0)) return size;
    return value < 0 ? '\u2212$size' : '+$size';
  }
}
