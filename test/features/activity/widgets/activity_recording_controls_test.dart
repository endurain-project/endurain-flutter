import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/map_constants.dart';
import 'package:endurain/core/localization/app_locales.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/activity_upload_state.dart';
import 'package:endurain/features/activity/models/favorite_activity_types.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/widgets/activity_recording_controls.dart';
import 'package:endurain/features/activity/widgets/activity_stats_display.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/finished_recording_fakes.dart';

void main() {
  group('ActivityRecordingControls', () {
    setUp(() {
      PlatformUtils.debugIsApplePlatformOverride = false;
    });

    tearDown(PlatformUtils.debugResetOverrides);

    testWidgets('offers recovery controls after an interrupted recording', (
      tester,
    ) async {
      var resumed = false;
      var stopped = false;
      final l10n = AppLocalizationsEn();
      await tester.pumpWidget(
        _TestApp(
          child: ActivityRecordingControls(
            state: ActivityRecordingState(
              status: ActivityRecordingStatus.failed,
              startedAt: DateTime.utc(2026, 9, 11),
              lastError: ActivityRecordingError.locationStreamFailed,
            ),
            selectedActivityType: ActivityType.run,
            readFavoriteActivityTypes: () =>
                FavoriteActivityTypes.defaults.types,
            onActivityTypeChanged: (_) {},
            onStart: (_) => fail('Must not start a replacement recording'),
            onPause: null,
            onResume: () => resumed = true,
            onStop: () => stopped = true,
          ),
        ),
      );

      expect(_startButton, findsNothing);
      await tester.tap(find.text(l10n.activityResume));
      await tester.tap(find.text(l10n.activityStop));
      expect(resumed, isTrue);
      expect(stopped, isTrue);
    });

    testWidgets('offers Lap while recording', (tester) async {
      var lapped = 0;
      final l10n = AppLocalizationsEn();
      await tester.pumpWidget(
        _TestApp(
          child: ActivityRecordingControls(
            state: ActivityRecordingState(
              status: ActivityRecordingStatus.recording,
              startedAt: DateTime.utc(2026, 9, 11),
            ),
            selectedActivityType: ActivityType.run,
            readFavoriteActivityTypes: () =>
                FavoriteActivityTypes.defaults.types,
            onActivityTypeChanged: null,
            onStart: null,
            onPause: () {},
            onResume: null,
            onStop: () {},
            onLap: () => lapped++,
          ),
        ),
      );

      await tester.tap(find.text(l10n.activityLap));
      expect(lapped, 1);
    });

    testWidgets('keeps Lap disabled while paused', (tester) async {
      final l10n = AppLocalizationsEn();
      await tester.pumpWidget(
        _TestApp(
          child: ActivityRecordingControls(
            state: ActivityRecordingState(
              status: ActivityRecordingStatus.paused,
              startedAt: DateTime.utc(2026, 9, 11),
            ),
            selectedActivityType: ActivityType.run,
            readFavoriteActivityTypes: () =>
                FavoriteActivityTypes.defaults.types,
            onActivityTypeChanged: null,
            onStart: null,
            onPause: null,
            onResume: () {},
            onStop: () {},
            onLap: () => fail('Lap must be disabled while paused'),
          ),
        ),
      );

      expect(find.text(l10n.activityLap), findsOneWidget);
      await tester.tap(find.text(l10n.activityLap), warnIfMissed: false);
    });

    testWidgets('shows start action when idle', (tester) async {
      ActivityType? startedType;

      await tester.pumpWidget(
        _TestApp(
          child: ActivityRecordingControls(
            state: ActivityRecordingState(),
            selectedActivityType: ActivityType.run,
            readFavoriteActivityTypes: () =>
                FavoriteActivityTypes.defaults.types,
            onActivityTypeChanged: (_) {},
            onStart: (type) => startedType = type,
            onPause: null,
            onResume: null,
            onStop: null,
          ),
        ),
      );

      expect(_startButton, findsOneWidget);

      await tester.tap(_startButton);

      expect(startedType, ActivityType.run);
    });

    testWidgets('places start action beside picker with matching height', (
      tester,
    ) async {
      await tester.pumpWidget(
        _TestApp(
          child: SizedBox(
            width: 390,
            height: 600,
            child: ActivityRecordingControls(
              state: ActivityRecordingState(),
              selectedActivityType: ActivityType.run,
              readFavoriteActivityTypes: () =>
                  FavoriteActivityTypes.defaults.types,
              onActivityTypeChanged: (_) {},
              onStart: (_) {},
              onPause: null,
              onResume: null,
              onStop: null,
            ),
          ),
        ),
      );

      final pickerRect = tester.getRect(
        find.byKey(const ValueKey('activityTypePickerMaterialField')),
      );
      final startRect = tester.getRect(
        find.byKey(const ValueKey('activityStartButton')),
      );

      expect(startRect.left, greaterThan(pickerRect.right));
      expect(startRect.width, startRect.height);
      expect(startRect.height, pickerRect.height);
    });

    testWidgets('shows activity type picker before start', (tester) async {
      ActivityType? selectedType;

      await tester.pumpWidget(
        _TestApp(
          child: ActivityRecordingControls(
            state: ActivityRecordingState(),
            selectedActivityType: ActivityType.run,
            readFavoriteActivityTypes: () =>
                FavoriteActivityTypes.defaults.types,
            onActivityTypeChanged: (type) => selectedType = type,
            onStart: (_) {},
            onPause: null,
            onResume: null,
            onStop: null,
          ),
        ),
      );

      expect(find.text(AppLocalizationsEn().activityTypeLabel), findsOneWidget);
      expect(find.text(AppLocalizationsEn().activityTypeRun), findsOneWidget);

      await tester.tap(find.text(AppLocalizationsEn().activityTypeRun));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppLocalizationsEn().activityTypeRide).last);
      await tester.pumpAndSettle();

      expect(selectedType, ActivityType.ride);
    });

    testWidgets('builds in a Cupertino app without a Material ancestor', (
      tester,
    ) async {
      PlatformUtils.debugIsApplePlatformOverride = true;

      await tester.pumpWidget(
        CupertinoApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SizedBox(
            width: 390,
            height: 600,
            child: ActivityRecordingControls(
              state: ActivityRecordingState(),
              selectedActivityType: ActivityType.run,
              readFavoriteActivityTypes: () =>
                  FavoriteActivityTypes.defaults.types,
              onActivityTypeChanged: (_) {},
              onStart: (_) {},
              onPause: null,
              onResume: null,
              onStop: null,
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(_startButton, findsOneWidget);
      expect(
        tester.widget<Icon>(find.byIcon(CupertinoIcons.play_arrow)).color,
        CupertinoColors.white,
      );
    });

    testWidgets('reserves trailing space for map floating controls', (
      tester,
    ) async {
      const floatingButtonKey = ValueKey('mapFloatingButton');
      const floatingButtonBottom = LocationMarkerConstants.buttonOuterPadding;

      await tester.pumpWidget(
        _TestApp(
          child: SizedBox(
            width: 390,
            height: 600,
            child: Stack(
              children: [
                ActivityRecordingControls(
                  state: ActivityRecordingState(),
                  selectedActivityType: ActivityType.run,
                  readFavoriteActivityTypes: () =>
                      FavoriteActivityTypes.defaults.types,
                  trailingReservedWidth: 88,
                  onActivityTypeChanged: (_) {},
                  onStart: (_) {},
                  onPause: null,
                  onResume: null,
                  onStop: null,
                ),
                const Positioned(
                  right: 0,
                  bottom: floatingButtonBottom,
                  child: SizedBox(
                    key: floatingButtonKey,
                    width: 56,
                    height: 56,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      final controlsRect = tester.getRect(
        find.byKey(const ValueKey('activityRecordingControlsSurface')),
      );
      final floatingButtonRect = tester.getRect(find.byKey(floatingButtonKey));

      expect(controlsRect.right, lessThanOrEqualTo(floatingButtonRect.left));
      expect(controlsRect.bottom, floatingButtonRect.bottom);
    });

    testWidgets('shows pause and stop while recording', (tester) async {
      await tester.pumpWidget(
        _TestApp(
          child: ActivityRecordingControls(
            state: ActivityRecordingState(
              status: ActivityRecordingStatus.recording,
            ),
            selectedActivityType: ActivityType.run,
            readFavoriteActivityTypes: () =>
                FavoriteActivityTypes.defaults.types,
            onActivityTypeChanged: null,
            onStart: null,
            onPause: () {},
            onResume: null,
            onStop: () {},
          ),
        ),
      );

      expect(find.text(AppLocalizationsEn().activityPause), findsOneWidget);
      expect(find.text(AppLocalizationsEn().activityStop), findsOneWidget);
    });

    testWidgets('shows resume and stop while paused', (tester) async {
      await tester.pumpWidget(
        _TestApp(
          child: ActivityRecordingControls(
            state: ActivityRecordingState(
              status: ActivityRecordingStatus.paused,
            ),
            selectedActivityType: ActivityType.run,
            readFavoriteActivityTypes: () =>
                FavoriteActivityTypes.defaults.types,
            onActivityTypeChanged: null,
            onStart: null,
            onPause: null,
            onResume: () {},
            onStop: () {},
          ),
        ),
      );

      expect(find.text(AppLocalizationsEn().activityResume), findsOneWidget);
      expect(find.text(AppLocalizationsEn().activityStop), findsOneWidget);
    });

    testWidgets('shows the auto-paused indicator while auto-paused', (
      tester,
    ) async {
      await tester.pumpWidget(
        _TestApp(
          child: ActivityRecordingControls(
            state: ActivityRecordingState(
              status: ActivityRecordingStatus.paused,
              isAutoPaused: true,
            ),
            selectedActivityType: ActivityType.run,
            readFavoriteActivityTypes: () =>
                FavoriteActivityTypes.defaults.types,
            onActivityTypeChanged: null,
            onStart: null,
            onPause: null,
            onResume: () {},
            onStop: () {},
          ),
        ),
      );

      expect(
        find.text(AppLocalizationsEn().activityAutoPausedIndicator),
        findsOneWidget,
      );
    });

    testWidgets('hides the auto-paused indicator for a manual pause', (
      tester,
    ) async {
      await tester.pumpWidget(
        _TestApp(
          child: ActivityRecordingControls(
            state: ActivityRecordingState(
              status: ActivityRecordingStatus.paused,
            ),
            selectedActivityType: ActivityType.run,
            readFavoriteActivityTypes: () =>
                FavoriteActivityTypes.defaults.types,
            onActivityTypeChanged: null,
            onStart: null,
            onPause: null,
            onResume: () {},
            onStop: () {},
          ),
        ),
      );

      expect(
        find.text(AppLocalizationsEn().activityAutoPausedIndicator),
        findsNothing,
      );
    });

    testWidgets('disables unsafe actions while stopping', (tester) async {
      var stopped = false;

      await tester.pumpWidget(
        _TestApp(
          child: ActivityRecordingControls(
            state: ActivityRecordingState(
              status: ActivityRecordingStatus.stopping,
            ),
            selectedActivityType: ActivityType.run,
            readFavoriteActivityTypes: () =>
                FavoriteActivityTypes.defaults.types,
            onActivityTypeChanged: null,
            onStart: null,
            onPause: null,
            onResume: null,
            onStop: () => stopped = true,
          ),
        ),
      );

      expect(find.text(AppLocalizationsEn().activityStopping), findsOneWidget);

      await tester.tap(find.text(AppLocalizationsEn().activityStopping));

      expect(stopped, isFalse);
    });

    testWidgets('shows localized empty recording errors', (tester) async {
      await tester.pumpWidget(
        _TestApp(
          child: ActivityRecordingControls(
            state: ActivityRecordingState(
              status: ActivityRecordingStatus.failed,
              lastError: ActivityRecordingError.emptyRecording,
            ),
            selectedActivityType: ActivityType.run,
            readFavoriteActivityTypes: () =>
                FavoriteActivityTypes.defaults.types,
            onActivityTypeChanged: null,
            onStart: (_) {},
            onPause: null,
            onResume: null,
            onStop: null,
          ),
        ),
      );

      expect(
        find.text(AppLocalizationsEn().activityRecordingEmpty),
        findsOneWidget,
      );
    });

    testWidgets('shows settings action for denied forever', (tester) async {
      var openedSettings = false;

      await tester.pumpWidget(
        _TestApp(
          child: ActivityRecordingControls(
            state: ActivityRecordingState(
              status: ActivityRecordingStatus.failed,
              lastError: ActivityRecordingError.locationPermissionDeniedForever,
            ),
            selectedActivityType: ActivityType.run,
            readFavoriteActivityTypes: () =>
                FavoriteActivityTypes.defaults.types,
            onActivityTypeChanged: null,
            onStart: (_) {},
            onPause: null,
            onResume: null,
            onStop: null,
            onOpenLocationSettings: () => openedSettings = true,
          ),
        ),
      );

      expect(
        find.text(AppLocalizationsEn().activityLocationPermissionDeniedForever),
        findsOneWidget,
      );

      await tester.tap(find.text(AppLocalizationsEn().activityOpenSettings));

      expect(openedSettings, isTrue);
    });

    testWidgets('shows settings action when precise location is needed', (
      tester,
    ) async {
      var openedSettings = false;

      await tester.pumpWidget(
        _TestApp(
          child: ActivityRecordingControls(
            state: ActivityRecordingState(
              status: ActivityRecordingStatus.failed,
              lastError: ActivityRecordingError.locationPrecisionRequired,
            ),
            selectedActivityType: ActivityType.run,
            readFavoriteActivityTypes: () =>
                FavoriteActivityTypes.defaults.types,
            onActivityTypeChanged: null,
            onStart: (_) {},
            onPause: null,
            onResume: null,
            onStop: null,
            onOpenLocationSettings: () => openedSettings = true,
          ),
        ),
      );

      expect(
        find.text(AppLocalizationsEn().activityLocationPrecisionRequired),
        findsOneWidget,
      );

      await tester.tap(find.text(AppLocalizationsEn().activityOpenSettings));

      expect(openedSettings, isTrue);
    });

    testWidgets('shows upload actions for completed recordings', (
      tester,
    ) async {
      var retried = false;
      var deleted = false;

      await tester.pumpWidget(
        _TestApp(
          child: ActivityRecordingControls(
            state: ActivityRecordingState(
              status: ActivityRecordingStatus.completed,
            ),
            completedRecord: savedRecord,
            selectedActivityType: ActivityType.run,
            readFavoriteActivityTypes: () =>
                FavoriteActivityTypes.defaults.types,
            onActivityTypeChanged: null,
            onStart: null,
            onPause: null,
            onResume: null,
            onStop: null,
            uploadStatus: ActivityUploadStatus.failed,
            onRetryUpload: () => retried = true,
            onDelete: () => deleted = true,
          ),
        ),
      );

      expect(
        find.text(AppLocalizationsEn().activityUploadFailed),
        findsOneWidget,
      );

      await tester.tap(find.text(AppLocalizationsEn().activityRetryUpload));
      // Below the record's summary, so the panel scrolls to it.
      final delete = find.text(AppLocalizationsEn().activityDeleteLocal);
      await tester.ensureVisible(delete);
      await tester.tap(delete);

      expect(retried, isTrue);
      expect(deleted, isTrue);
    });

    testWidgets('shows the summary of the saved record once it is stored', (
      tester,
    ) async {
      final l10n = AppLocalizationsEn();
      var taps = 0;
      Future<void> pumpControls(LocalActivityRecord? completedRecord) =>
          tester.pumpWidget(
            _TestApp(
              child: ActivityRecordingControls(
                state: ActivityRecordingState(
                  status: ActivityRecordingStatus.completed,
                  activityType: ActivityType.ride,
                ),
                completedRecord: completedRecord,
                selectedActivityType: ActivityType.ride,
                readFavoriteActivityTypes: () =>
                    FavoriteActivityTypes.defaults.types,
                onActivityTypeChanged: null,
                onStart: null,
                onPause: null,
                onResume: null,
                onStop: null,
                uploadStatus: ActivityUploadStatus.uploaded,
                onDone: () => taps++,
                onDelete: () => taps++,
              ),
            ),
          );

      await pumpControls(null);
      expect(find.byType(ActivityStatsDisplay), findsOneWidget);
      expect(find.text(l10n.activityHistorySummary), findsNothing);
      // Neither dismisses nor deletes a recording that is still being saved.
      await tester.tap(find.text(l10n.activityDone));
      await tester.tap(find.text(l10n.activityDeleteLocal));
      expect(taps, 0);

      await pumpControls(
        LocalActivityRecord(
          id: 'activity_1',
          activityType: ActivityType.ride,
          startedAt: DateTime.utc(2026, 6, 2, 10),
          endedAt: DateTime.utc(2026, 6, 2, 10, 20),
          elapsedDurationSeconds: 1200,
          movingDurationSeconds: 1200,
          distanceMeters: 8000,
          pointCount: 1200,
          activityFileName: 'activity_1.gpx',
          uploadStatus: LocalActivityUploadStatus.uploaded,
          createdAt: DateTime.utc(2026, 6, 2, 10, 20),
          updatedAt: DateTime.utc(2026, 6, 2, 10, 20),
        ),
      );
      expect(find.byType(ActivityStatsDisplay), findsNothing);
      expect(find.text(l10n.activityHistorySummary), findsOneWidget);
      expect(find.text('20:00'), findsOneWidget);
      await tester.tap(find.text(l10n.activityDone));
      expect(taps, 1);
    });
  });
}

class _TestApp extends StatelessWidget {
  const _TestApp({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );
  }
}

/// The start button, found by key: its tooltip stays out of the semantics
/// tree so a screen reader does not repeat the label.
final _startButton = find.byKey(const ValueKey('activityStartButton'));
