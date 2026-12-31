import 'dart:ui';

/// The unit system used to present distances, speeds, paces, and elevations.
///
/// Stored as a user preference and resolved once per screen, then handed to
/// `ActivityStatsFormatter`. Recorded data itself is always persisted in SI
/// base units (metres, metres per second), and health data travels in metric
/// units; this only affects presentation, so switching systems never rewrites
/// stored activities, activity files or health records.
enum MeasurementSystem {
  /// Metres, kilometres, km/h, min/km, kilograms, millilitres, °C.
  metric,

  /// Feet, miles, mph, min/mi, pounds, US fluid ounces, °F.
  imperial;

  static MeasurementSystem? fromJson(Object? value) {
    return switch (value) {
      'metric' => MeasurementSystem.metric,
      'imperial' => MeasurementSystem.imperial,
      _ => null,
    };
  }

  String toJson() => name;

  /// The system conventionally used in [locale]'s region.
  ///
  /// Used when the user has expressed no preference and the platform reports
  /// no measurement system, so a first launch in the US shows miles rather
  /// than kilometres. The regions are those the platform's own data (CLDR)
  /// does not put on the metric system, so this agrees with the device
  /// default on iOS and Android:
  /// - `US`, `LR`, `MM` use imperial broadly. The US territories are metric
  ///   in that data.
  /// - `GB` is officially metric but road and running/cycling distances are
  ///   universally quoted in miles, which is what this app displays.
  ///
  /// A locale with no region subtag falls back to [MeasurementSystem.metric],
  /// the international default.
  static MeasurementSystem forLocale(Locale? locale) {
    final region = locale?.countryCode?.toUpperCase();
    if (region == null) {
      return MeasurementSystem.metric;
    }
    return _imperialRegions.contains(region)
        ? MeasurementSystem.imperial
        : MeasurementSystem.metric;
  }

  static const Set<String> _imperialRegions = {
    'US', // United States
    'LR', // Liberia
    'MM', // Myanmar
    'GB', // United Kingdom (miles for road/running distances)
  };
}

/// Unit conversion factors between metric units and imperial units.
///
/// Kept as exact international definitions so a round-trip through the
/// formatter never drifts.
class UnitConversions {
  const UnitConversions._();

  /// 1 international foot is exactly 0.3048 m.
  static const double metersPerFoot = 0.3048;

  /// 1 international mile is exactly 1609.344 m.
  static const double metersPerMile = 1609.344;

  /// 1 kilometre is exactly 1000 m.
  static const double metersPerKilometer = 1000;

  static double metersToFeet(double meters) => meters / metersPerFoot;

  static double metersToMiles(double meters) => meters / metersPerMile;

  static double metersToKilometers(double meters) =>
      meters / metersPerKilometer;

  /// 1 international avoirdupois pound is exactly 0.45359237 kg.
  static const double kilogramsPerPound = 0.45359237;

  /// 1 US fluid ounce is exactly 29.5735295625 ml.
  static const double millilitersPerFluidOunce = 29.5735295625;

  static double kilogramsToPounds(double kilograms) =>
      kilograms / kilogramsPerPound;

  static double poundsToKilograms(double pounds) => pounds * kilogramsPerPound;

  static double millilitersToFluidOunces(double milliliters) =>
      milliliters / millilitersPerFluidOunce;

  static double fluidOuncesToMilliliters(double fluidOunces) =>
      fluidOunces * millilitersPerFluidOunce;

  static double celsiusToFahrenheit(double celsius) => celsius * 9 / 5 + 32;

  /// A difference of temperatures, which has no offset.
  static double celsiusDifferenceToFahrenheit(double celsius) =>
      celsius * 9 / 5;
}
