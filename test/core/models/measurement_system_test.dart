import 'dart:ui';

import 'package:endurain/core/models/measurement_system.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MeasurementSystem.fromJson', () {
    test('parses known values', () {
      expect(MeasurementSystem.fromJson('metric'), MeasurementSystem.metric);
      expect(
        MeasurementSystem.fromJson('imperial'),
        MeasurementSystem.imperial,
      );
    });

    test('returns null for absent or unknown values', () {
      // Null means "follow the device region", so an unrecognised stored value
      // must not silently pin the user to one system.
      expect(MeasurementSystem.fromJson(null), isNull);
      expect(MeasurementSystem.fromJson(''), isNull);
      expect(MeasurementSystem.fromJson('METRIC'), isNull);
      expect(MeasurementSystem.fromJson('us_customary'), isNull);
      expect(MeasurementSystem.fromJson(42), isNull);
    });

    test('round-trips through toJson', () {
      for (final system in MeasurementSystem.values) {
        expect(MeasurementSystem.fromJson(system.toJson()), system);
      }
    });
  });

  group('MeasurementSystem.forLocale', () {
    test('defaults to metric without a locale or region', () {
      expect(MeasurementSystem.forLocale(null), MeasurementSystem.metric);
      expect(
        MeasurementSystem.forLocale(const Locale('en')),
        MeasurementSystem.metric,
      );
    });

    test('uses imperial for imperial regions', () {
      for (final region in ['US', 'GB', 'LR', 'MM']) {
        expect(
          MeasurementSystem.forLocale(Locale('en', region)),
          MeasurementSystem.imperial,
          reason: '$region should be imperial',
        );
      }
    });

    test('uses metric elsewhere, including other English regions', () {
      for (final locale in [
        const Locale('en', 'AU'),
        const Locale('en', 'IE'),
        const Locale('pt', 'PT'),
        const Locale('de', 'DE'),
        const Locale('fr', 'CA'),
        // Metric in the platform's data, which the device default follows.
        const Locale('en', 'PR'),
        const Locale('en', 'GU'),
        const Locale('en', 'VI'),
        const Locale('en', 'AS'),
        const Locale('en', 'MP'),
      ]) {
        expect(
          MeasurementSystem.forLocale(locale),
          MeasurementSystem.metric,
          reason: '$locale should be metric',
        );
      }
    });

    test('is case-insensitive on the region subtag', () {
      expect(
        MeasurementSystem.forLocale(const Locale('en', 'us')),
        MeasurementSystem.imperial,
      );
    });
  });

  group('UnitConversions of health units', () {
    test('masses convert both ways', () {
      expect(UnitConversions.kilogramsToPounds(0.45359237), closeTo(1, 1e-12));
      expect(UnitConversions.poundsToKilograms(155.2), closeTo(70.3975, 1e-4));
    });

    test('volumes convert both ways', () {
      expect(
        UnitConversions.millilitersToFluidOunces(29.5735295625),
        closeTo(1, 1e-12),
      );
      expect(
        UnitConversions.fluidOuncesToMilliliters(8),
        closeTo(236.588, 1e-3),
      );
    });

    test('a temperature has an offset and a difference has none', () {
      expect(UnitConversions.celsiusToFahrenheit(35), closeTo(95, 1e-9));
      expect(
        UnitConversions.celsiusDifferenceToFahrenheit(0.5),
        closeTo(0.9, 1e-9),
      );
    });
  });
}
