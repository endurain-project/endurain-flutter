import 'dart:convert';
import 'dart:io';

import 'package:endurain/core/services/platform/location_platform_adapter.dart';
import 'package:endurain/features/activity/models/active_activity_session.dart';
import 'package:endurain/features/activity/models/audio_announcement_settings.dart';
import 'package:endurain/features/activity/repositories/auto_pause_settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// The Dart copies of test/fixtures/shared_constants.json, which the Kotlin
/// and Swift tests of the phone and watch apps also read.
void main() {
  final constants = jsonDecode(
    File('test/fixtures/shared_constants.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  test('the auto-pause default delay matches the native apps', () {
    expect(
      AutoPauseSettingsRepository.defaultDelaySeconds,
      constants['autoPauseDefaultDelaySeconds'],
    );
  });

  test('the active session schema version matches the native apps', () {
    expect(
      ActiveActivitySession.currentSchemaVersion,
      constants['sessionSchemaVersion'],
    );
  });

  test('the time announcement limits match the native recorders', () {
    expect(
      AudioAnnouncementInterval.minTimeSeconds,
      constants['announcementMinTimeIntervalSeconds'],
    );
    expect(
      AudioAnnouncementInterval.maxTimeSeconds,
      constants['announcementMaxTimeIntervalSeconds'],
    );
  });

  test('the precise location purpose key matches the iPhone recorder', () {
    expect(
      GeolocatorLocationPlatformAdapter.fullAccuracyPurposeKey,
      constants['phoneFullAccuracyPurposeKey'],
    );
  });
}
