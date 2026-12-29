import 'dart:async';

import 'package:endurain/core/location/location_service.dart';
import 'package:endurain/features/activity/controllers/activity_recording_controller.dart';
import 'package:endurain/features/activity/controllers/recording_start_controller.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/audio_announcement_settings.dart';
import 'package:endurain/features/activity/models/favorite_activity_types.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/split_settings.dart';
import 'package:endurain/features/activity/repositories/start_countdown_settings_repository.dart';
import 'package:endurain/features/activity/services/activity_recording_service.dart';
import 'package:endurain/features/activity/widgets/activity_recording_overlay.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_location_platform_adapter.dart';
import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/fake_start_countdown_platform.dart';
import '../../../helpers/finished_recording_fakes.dart';
import '../../../helpers/geolocator_activity_location_recorder.dart';
import '../../../helpers/health_heart_rate_factory.dart';
import '../../../helpers/in_memory_active_activity_store.dart';
import '../../../helpers/recording_controller_factory.dart';
import '../../../helpers/widget_test_app.dart';

/// Reports a recording that has just been stopped.
class _FinishedRecordingService extends ActivityRecordingService {
  _FinishedRecordingService(FakeLocationPlatformAdapter location)
    : super(
        locationService: LocationService(platformAdapter: location),
        recorder: GeolocatorActivityLocationRecorder(
          store: InMemoryActiveActivityStore(),
          positions: location.positions,
        ),
      );

  @override
  String? get localSessionId => savedRecord.id;

  @override
  ActivityRecordingState get state => ActivityRecordingState(
    status: ActivityRecordingStatus.completed,
    activityType: ActivityType.run,
  );
}

void main() {
  testWidgets('the summary follows the upload of the finished recording', (
    tester,
  ) async {
    final location = FakeLocationPlatformAdapter();
    addTearDown(location.close);
    final uploads = GatedUploadService();
    final ActivityRecordingController controller =
        createTestRecordingController(
          recordingService: _FinishedRecordingService(location),
          localActivityRepository: SavedRecordRepository(),
          uploadService: uploads,
        );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      TestScaffoldApp(
        child: ActivityRecordingOverlay(
          controller: controller,
          createStartController: () => RecordingStartController(
            recording: controller,
            countdownSettings: StartCountdownSettingsRepository(
              preferences: FakePreferencesStore(),
            ),
            platform: FakeStartCountdownPlatform(),
            healthHeartRate: createTestHealthHeartRate(),
          ),
          readAudioAnnouncementSettings: AudioAnnouncementSettings.defaults,
          readSplitSettings: () => const SplitSettings(),
          readFavoriteActivityTypes: () => FavoriteActivityTypes.defaults.types,
          historyBuilder: (_) => const SizedBox(),
        ),
      ),
    );

    unawaited(controller.stop());
    await tester.pump();
    await tester.pump();
    expect(find.text('Uploading'), findsOneWidget);

    uploads.result.complete(
      savedRecord.copyWith(uploadStatus: LocalActivityUploadStatus.uploaded),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Uploading'), findsNothing);
    expect(find.text('Uploaded'), findsOneWidget);
  });

  for (final accepts in [true, false]) {
    testWidgets('the first start asks about heart rate from Apple Health, '
        'answered with $accepts', (tester) async {
      final l10n = AppLocalizationsEn();
      final location = FakeLocationPlatformAdapter();
      addTearDown(location.close);
      final countdownSettings = StartCountdownSettingsRepository(
        preferences: FakePreferencesStore(),
      );
      await countdownSettings.setSeconds(0);
      final heartRate = createTestHealthHeartRate(
        canReadLive: () async => true,
      );
      final controller = createTestRecordingController(
        recordingService: ActivityRecordingService(
          locationService: LocationService(platformAdapter: location),
          recorder: GeolocatorActivityLocationRecorder(
            store: InMemoryActiveActivityStore(),
            positions: location.positions,
          ),
        ),
        healthHeartRate: heartRate,
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        TestScaffoldApp(
          child: ActivityRecordingOverlay(
            controller: controller,
            createStartController: () => RecordingStartController(
              recording: controller,
              countdownSettings: countdownSettings,
              platform: FakeStartCountdownPlatform(),
              healthHeartRate: heartRate,
            ),
            readAudioAnnouncementSettings: AudioAnnouncementSettings.defaults,
            readSplitSettings: () => const SplitSettings(),
            readFavoriteActivityTypes: () =>
                FavoriteActivityTypes.defaults.types,
            historyBuilder: (_) => const SizedBox(),
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('activityStartButton')));
      await tester.pumpAndSettle();
      expect(
        find.text(l10n.activityHealthHeartRateQuestionMessage),
        findsOneWidget,
      );
      expect(controller.state.status, ActivityRecordingStatus.idle);

      await tester.tap(
        find.text(
          accepts
              ? l10n.activityHealthHeartRateQuestionAccept
              : l10n.activityHealthHeartRateQuestionDecline,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(await heartRate.needsChoice(), isFalse);
      expect(await heartRate.isEnabled(), accepts);
      expect(controller.state.status, ActivityRecordingStatus.recording);
    });
  }
}
