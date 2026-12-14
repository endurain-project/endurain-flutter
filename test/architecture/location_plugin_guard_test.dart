import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Architecture guard: `geolocator` stays behind its adapter.
///
/// The rest of the app uses the location types in
/// `lib/core/location/location_types.dart`, so a plugin update or a swap of
/// the plugin changes one file.
void main() {
  test('only the location adapter imports geolocator', () {
    const adapter = 'lib/core/services/platform/location_platform_adapter.dart';
    final importers = [
      for (final entity in Directory('lib').listSync(recursive: true))
        if (entity is File &&
            entity.path.endsWith('.dart') &&
            entity.readAsStringSync().contains("import 'package:geolocator"))
          entity.path.replaceAll(r'\', '/'),
    ];

    expect(importers, [adapter]);
  });
}
