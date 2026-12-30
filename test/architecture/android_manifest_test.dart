import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Android declares every Health Connect workout read permission', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    final permissions = RegExp(
      r'<uses-permission\s+android:name="([^"]+)"\s*/>',
    ).allMatches(manifest).map((match) => match.group(1)).toSet();

    expect(
      permissions,
      containsAll(<String>{
        'android.permission.health.READ_EXERCISE',
        'android.permission.health.READ_DISTANCE',
        'android.permission.health.READ_HEART_RATE',
        'android.permission.health.READ_EXERCISE_ROUTES',
        'android.permission.health.READ_HEALTH_DATA_HISTORY',
        'android.permission.health.READ_HEALTH_DATA_IN_BACKGROUND',
      }),
    );
    expect(
      permissions,
      isNot(contains('android.permission.health.READ_EXERCISE_ROUTE')),
    );
  });

  test('Android declares every Health Connect workout write permission', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    final permissions = RegExp(
      r'<uses-permission\s+android:name="([^"]+)"\s*/>',
    ).allMatches(manifest).map((match) => match.group(1)).toSet();

    // Saving a recording writes its session, route, distance and heart rate.
    expect(
      permissions,
      containsAll(<String>{
        'android.permission.health.WRITE_EXERCISE',
        'android.permission.health.WRITE_EXERCISE_ROUTE',
        'android.permission.health.WRITE_DISTANCE',
        'android.permission.health.WRITE_HEART_RATE',
      }),
    );
  });

  test('Android requests no Health Connect data the app does not use', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    final healthPermissions = RegExp(r'android\.permission\.health\.[A-Z_]+')
        .allMatches(manifest)
        .map((match) => match.group(0))
        .toSet();

    // Play rejects Health Connect permissions that no feature uses (minimum
    // scope), so a new one must be added here with the feature that needs it.
    expect(healthPermissions, <String>{
      'android.permission.health.READ_EXERCISE',
      'android.permission.health.READ_DISTANCE',
      'android.permission.health.READ_HEART_RATE',
      'android.permission.health.READ_EXERCISE_ROUTES',
      'android.permission.health.READ_STEPS',
      'android.permission.health.READ_SLEEP',
      'android.permission.health.READ_WEIGHT',
      'android.permission.health.READ_BODY_FAT',
      'android.permission.health.READ_BODY_WATER_MASS',
      'android.permission.health.READ_HYDRATION',
      'android.permission.health.READ_RESTING_HEART_RATE',
      'android.permission.health.READ_HEART_RATE_VARIABILITY',
      'android.permission.health.READ_OXYGEN_SATURATION',
      'android.permission.health.READ_RESPIRATORY_RATE',
      'android.permission.health.READ_SKIN_TEMPERATURE',
      'android.permission.health.READ_HEALTH_DATA_HISTORY',
      'android.permission.health.READ_HEALTH_DATA_IN_BACKGROUND',
      'android.permission.health.WRITE_EXERCISE',
      'android.permission.health.WRITE_EXERCISE_ROUTE',
      'android.permission.health.WRITE_DISTANCE',
      'android.permission.health.WRITE_HEART_RATE',
    });
  });

  test('Android can see the health apps whose names it reads', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    final queries = RegExp(
      '<queries>(.*?)</queries>',
      dotAll: true,
    ).firstMatch(manifest)!.group(1)!;
    final intents = RegExp(
      '<intent>(.*?)</intent>',
      dotAll: true,
    ).allMatches(queries).map((match) => match.group(1)!);

    // Health Connect asks its apps for the first up to Android 13 and for the
    // second since. An app that declares neither stays without a name.
    expect(
      intents,
      contains(contains('androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE')),
    );
    expect(
      intents,
      contains(
        allOf(
          contains('android.intent.action.VIEW_PERMISSION_USAGE'),
          contains('android.intent.category.HEALTH_PERMISSIONS'),
        ),
      ),
    );
  });

  test('Android leaves cleartext policy to the network security config', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();

    // The config's base-config (tested below) is the single source; the
    // manifest attribute would be ignored while a config is referenced.
    expect(manifest, isNot(contains('android:usesCleartextTraffic')));
  });

  test('Android opts in to predictive back', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();

    expect(manifest, contains('android:enableOnBackInvokedCallback="true"'));
  });

  test('iOS asks for location only while in use', () {
    // geolocator asks for Always whenever an Always usage string is declared.
    // The recorder's background activity session keeps a recording going
    // with the screen locked under When In Use, so Always is never needed.
    final plist = File('ios/Runner/Info.plist').readAsStringSync();

    expect(plist, contains('<key>NSLocationWhenInUseUsageDescription</key>'));
    expect(
      plist,
      isNot(contains('NSLocationAlwaysAndWhenInUseUsageDescription')),
    );
    expect(plist, isNot(contains('NSLocationAlwaysUsageDescription')));
  });

  test('Android references the network security config', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();

    expect(
      manifest,
      contains('android:networkSecurityConfig="@xml/network_security_config"'),
    );
  });

  test('Android network security config allows self-hosted cleartext', () {
    final config = File(
      'android/app/src/main/res/xml/network_security_config.xml',
    ).readAsStringSync();

    // Self-hosted instances are user-provided hosts that may use plain HTTP.
    expect(config, contains('<base-config cleartextTrafficPermitted="true"'));
  });

  test('OS-level managed-origin pinning matches the build configuration', () {
    // A build that targets the managed ("Endurain Cloud") service must pin that
    // origin to HTTPS at the OS layer on BOTH platforms, in addition to the
    // Dart transport check (AppConfig.cloudBaseUrl / ServerUrlResolver). With
    // no managed origin configured, neither platform may pin a host: a pinned
    // placeholder reads as enforcement while enforcing nothing.
    final managedOrigin = _configuredManagedOrigin();

    final androidConfig = File(
      'android/app/src/main/res/xml/network_security_config.xml',
    ).readAsStringSync();
    final iosPlist = File('ios/Runner/Info.plist').readAsStringSync();

    final androidHost = RegExp(
      r'<domain-config\s+cleartextTrafficPermitted="false">\s*'
      r'<domain[^>]*>([^<]+)</domain>',
    ).firstMatch(androidConfig)?.group(1)?.trim();

    final iosHost = RegExp(
      r'<key>NSExceptionDomains</key>\s*<dict>\s*<key>([^<]+)</key>',
    ).firstMatch(iosPlist)?.group(1)?.trim();

    if (managedOrigin == null) {
      expect(
        androidHost,
        isNull,
        reason:
            'No ENDURAIN_CLOUD_BASE_URL is configured for this build, so '
            'network_security_config.xml must not pin a managed host.',
      );
      expect(
        iosHost,
        isNull,
        reason:
            'No ENDURAIN_CLOUD_BASE_URL is configured for this build, so '
            'Info.plist must not declare an NSExceptionDomains entry.',
      );
      return;
    }

    final expectedHost = Uri.tryParse(managedOrigin)?.host ?? '';
    expect(
      expectedHost,
      isNotEmpty,
      reason:
          'ENDURAIN_CLOUD_BASE_URL must be an absolute origin URL, '
          'e.g. https://app.example.com.',
    );

    expect(
      androidHost,
      expectedHost,
      reason:
          'network_security_config.xml must pin the configured managed host '
          'to HTTPS via a cleartextTrafficPermitted="false" domain-config.',
    );
    expect(
      iosHost,
      expectedHost,
      reason:
          'Info.plist must pin the configured managed host to HTTPS via an '
          'NSExceptionDomains entry. Keep both OS transport configs in sync.',
    );

    // iOS must actually forbid insecure loads and require modern TLS for the
    // managed host — the presence of the key alone is not sufficient.
    expect(
      iosPlist,
      matches(
        RegExp(r'<key>NSExceptionAllowsInsecureHTTPLoads</key>\s*<false\s*/>'),
      ),
      reason:
          'The managed iOS exception domain must set '
          'NSExceptionAllowsInsecureHTTPLoads to <false/>.',
    );
    expect(
      iosPlist,
      matches(
        RegExp(
          r'<key>NSExceptionMinimumTLSVersion</key>\s*'
          r'<string>TLSv1\.2</string>',
        ),
      ),
      reason: 'The managed iOS exception domain must require TLS 1.2 or newer.',
    );
  });

  test('Android turns off backup', () {
    // Every file of the app's own is excluded below, so a backup would only
    // carry plugin files, such as WorkManager's database, whose restore
    // without the rest of the app's data helps nothing.
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:allowBackup="false"'));
  });

  test('Android excludes every private activity and health storage root', () {
    for (final path in const [
      'android/app/src/main/res/xml/backup_rules.xml',
      'android/app/src/main/res/xml/data_extraction_rules.xml',
    ]) {
      final rules = File(path).readAsStringSync();
      expect(rules, contains('path="activity_records"'));
      expect(rules, contains('path="endurain_private"'));
      expect(rules, contains('path="activity.db"'));
      expect(rules, contains('path="health_import.db"'));
      expect(rules, contains('path="health_save.db"'));
      expect(rules, contains('path="FlutterSecureStorage.xml"'));
      expect(rules, contains('path="FlutterSecureKeyStorage.xml"'));
      expect(rules, contains('path="FlutterSecureStorageConfiguration.xml"'));
      expect(
        rules,
        contains(
          'path="FlutterSecureStorageConfiguration:FlutterSecureStorage.xml"',
        ),
      );
      expect(rules, isNot(contains('path="app_support"')));
    }
  });

  test('Wear OS leaves everything out of backups and device transfer', () {
    // Turning backup off does not stop device-to-device transfer on Android
    // 12 and later. The watch keeps the last workout, the server address and
    // the account id in its preferences.
    final manifest = File('android/wear/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:allowBackup="false"'));
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );

    final rules = File(
      'android/wear/src/main/res/xml/data_extraction_rules.xml',
    ).readAsStringSync();
    for (final section in const ['cloud-backup', 'device-transfer']) {
      final content = RegExp(
        '<$section>(.*?)</$section>',
        dotAll: true,
      ).firstMatch(rules)!.group(1);
      for (final domain in const [
        'root',
        'file',
        'database',
        'sharedpref',
        'external',
      ]) {
        expect(
          content,
          contains('<exclude domain="$domain" path="." />'),
          reason: section,
        );
      }
    }
  });

  test('Android keeps the location service geolocator merges in', () {
    // geolocator_android delivers a position stream only once its
    // GeolocatorLocationService is bound, even in the foreground: without the
    // service the map's live position never updates. The app only binds it;
    // recording runs in ActivityRecorderService.
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();

    expect(
      manifest,
      isNot(contains('com.baseflow.geolocator.GeolocatorLocationService')),
    );
  });
}

/// The managed ("Endurain Cloud") origin this build targets, or `null` when it
/// targets self-hosted instances only.
String? _configuredManagedOrigin() {
  const origin = String.fromEnvironment('ENDURAIN_CLOUD_BASE_URL');
  return origin.isEmpty ? null : origin;
}
