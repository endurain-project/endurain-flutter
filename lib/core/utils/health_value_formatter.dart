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
  String weight(double kilograms) => _mass(decimal(massNumber(kilograms)));

  /// The number of a mass in the user's unit.
  double massNumber(double kilograms) =>
      _isImperial ? UnitConversions.kilogramsToPounds(kilograms) : kilograms;

  /// The kilograms of a mass in the user's unit.
  double kilograms(double massNumber) =>
      _isImperial ? UnitConversions.poundsToKilograms(massNumber) : massNumber;

  /// The user's unit of mass, such as `kg`.
  String get massUnit => _mass('').trim();

  String _mass(String number) =>
      _isImperial ? _l10n.unitPound(number) : _l10n.unitKilogram(number);

  /// The difference between two masses, with its sign: `−1.7 kg`.
  String weightChange(double kilograms) =>
      _mass(_signed(massNumber(kilograms), decimal));

  /// A volume, such as `1,250 ml` or `42.3 fl oz`.
  String water(double milliliters) {
    final number = volumeNumber(milliliters);
    return _volume(_isImperial ? decimal(number) : integer(number.round()));
  }

  /// The number of a volume in the user's unit.
  double volumeNumber(double milliliters) => _isImperial
      ? UnitConversions.millilitersToFluidOunces(milliliters)
      : milliliters;

  /// The millilitres of a volume in the user's unit.
  double milliliters(double volumeNumber) => _isImperial
      ? UnitConversions.fluidOuncesToMilliliters(volumeNumber)
      : volumeNumber;

  /// The user's unit of volume, such as `ml`.
  String get volumeUnit => _volume('').trim();

  String _volume(String number) =>
      _isImperial ? _l10n.unitFluidOunce(number) : _l10n.unitMilliliter(number);

  /// A count of steps, such as `8,431`.
  String steps(int count) => integer(count);

  /// Heartbeats per minute, such as `52 bpm`.
  String heartRate(double bpm) => _l10n.unitBpm(integer(bpm.round()));

  /// The unit of a heart rate, such as `bpm`.
  String get heartRateUnit => _l10n.unitBpm('').trim();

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

  /// [value] as a text field takes it: with the language's decimal separator
  /// and up to two decimals, and nothing between the thousands.
  String editable(double value) =>
      (NumberFormat.decimalPattern(_l10n.localeName)
            ..turnOffGrouping()
            ..maximumFractionDigits = 2)
          .format(value);

  /// The number in [typed], or `null` when it is none or can be read in two
  /// ways. Both `.` and `,` work as the decimal separator, since the keyboard
  /// has the phone's, which may not be the app's. Between thousands they are
  /// read as the language does: `1,250` is a thousand and more in English.
  double? parse(String typed) {
    final text = typed.trim();
    final last = text.lastIndexOf(_separator);
    if (last < 0) return double.tryParse(text);
    final mark = text[last];
    final head = text.substring(0, last);
    final tail = text.substring(last + 1);
    if (!head.contains(_separator)) {
      final symbols = NumberFormat.decimalPattern(_l10n.localeName).symbols;
      if (mark == symbols.DECIMAL_SEP || !_thousands.hasMatch(text)) {
        return double.tryParse(tail.isEmpty ? head : '$head.$tail');
      }
      return mark == symbols.GROUP_SEP ? double.tryParse('$head$tail') : null;
    }
    // With more than one, those before the last can only be for thousands.
    if (_thousands.hasMatch(text)) {
      return double.tryParse(text.replaceAll(mark, ''));
    }
    if (head.contains(mark) || !_thousands.hasMatch(head)) return null;
    return double.tryParse('${head.replaceAll(_separator, '')}.$tail');
  }

  static final RegExp _separator = RegExp('[.,]');

  /// Digits in groups of three with the same mark between them.
  static final RegExp _thousands = RegExp(
    r'^[1-9]\d{0,2}([.,])\d{3}(\1\d{3})*$',
  );

  /// [format]s [value] with a plus or a minus, and with neither when it shows
  /// as zero.
  static String _signed(double value, String Function(double) format) {
    final size = format(value.abs());
    if (size == format(0)) return size;
    return value < 0 ? '\u2212$size' : '+$size';
  }
}
