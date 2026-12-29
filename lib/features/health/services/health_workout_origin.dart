import 'package:health/health.dart';

/// The bundle id or package name of the app that wrote [point].
///
/// HealthKit gives it as the source id. For Health Connect the plugin leaves
/// the source id empty and puts the package name in the source name.
String healthWritingAppId(HealthDataPoint point) =>
    switch (point.sourcePlatform) {
      HealthPlatformType.appleHealth => point.sourceId,
      HealthPlatformType.googleHealthConnect => point.sourceName,
    };
