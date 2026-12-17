import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/audio_announcement_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AudioAnnouncementSettings', () {
    test('defaults are disabled globally, on for every type but other', () {
      final settings = AudioAnnouncementSettings.defaults();

      expect(settings.masterEnabled, isFalse);
      expect(settings.duckOtherAudio, isTrue);
      expect(settings.enabledFor(ActivityType.run), isTrue);
      expect(settings.enabledFor(ActivityType.ride), isTrue);
      expect(settings.enabledFor(ActivityType.other), isFalse);
    });

    test('withEnabled only changes the targeted activity type', () {
      final settings = AudioAnnouncementSettings.defaults()
          .withEnabled(ActivityType.run, false)
          .withEnabled(ActivityType.other, true);

      expect(settings.enabledFor(ActivityType.run), isFalse);
      expect(settings.enabledFor(ActivityType.other), isTrue);
      expect(settings.enabledFor(ActivityType.ride), isTrue);
    });

    test('copyWith only changes the requested fields', () {
      final settings = AudioAnnouncementSettings.defaults()
          .copyWith(masterEnabled: true)
          .withEnabled(ActivityType.ride, false);

      final updated = settings.copyWith(duckOtherAudio: false);

      expect(updated.masterEnabled, isTrue);
      expect(updated.duckOtherAudio, isFalse);
      expect(updated.enabledFor(ActivityType.ride), isFalse);
    });

    test('toJsonString/fromJsonString round-trips settings', () {
      final settings = AudioAnnouncementSettings.defaults()
          .copyWith(masterEnabled: true, duckOtherAudio: false)
          .withEnabled(ActivityType.hike, false);

      final decoded = AudioAnnouncementSettings.fromJsonString(
        settings.toJsonString(),
      );

      expect(decoded.masterEnabled, isTrue);
      expect(decoded.duckOtherAudio, isFalse);
      expect(decoded.enabledFor(ActivityType.hike), isFalse);
      expect(decoded.enabledFor(ActivityType.run), isTrue);
    });

    test('keeps the per-type on/off stored with the old intervals', () {
      final decoded = AudioAnnouncementSettings.fromJsonString(
        '{"masterEnabled":true,"duckOtherAudio":true,"intervals":{'
        '"run":{"enabled":false,"unit":"distance","distanceMeters":2000,'
        '"timeSeconds":300},'
        '"other":{"enabled":true,"unit":"time","distanceMeters":1000,'
        '"timeSeconds":600}}}',
      );

      expect(decoded.masterEnabled, isTrue);
      expect(decoded.enabledFor(ActivityType.run), isFalse);
      expect(decoded.enabledFor(ActivityType.other), isTrue);
      expect(decoded.enabledFor(ActivityType.ride), isTrue);
    });

    test('fromJsonString falls back to defaults for null/empty/malformed', () {
      for (final source in [null, '', '{not json', '"just a string"']) {
        expect(
          AudioAnnouncementSettings.fromJsonString(source).masterEnabled,
          isFalse,
          reason: '$source',
        );
      }
    });
  });
}
