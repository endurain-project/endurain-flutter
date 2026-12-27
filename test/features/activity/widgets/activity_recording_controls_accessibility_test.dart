import 'package:endurain/core/localization/app_locales.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/activity/models/activity_recording_error.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/favorite_activity_types.dart';
import 'package:endurain/features/activity/widgets/activity_recording_controls.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The controls are used one-handed, mid-workout, so every state must keep
/// large tap targets and readable labels.
void main() {
  setUp(() {
    PlatformUtils.debugIsApplePlatformOverride = false;
  });

  tearDown(PlatformUtils.debugResetOverrides);

  final l10n = lookupAppLocalizations(const Locale('en'));

  Widget app(
    ActivityRecordingState state, {
    double width = 400,
    bool docked = false,
    bool showsStats = false,
  }) => MaterialApp(
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: width,
          child: ActivityRecordingControls(
            state: state,
            selectedActivityType: ActivityType.run,
            readFavoriteActivityTypes: () =>
                FavoriteActivityTypes.defaults.types,
            onActivityTypeChanged: (_) {},
            onStart: (_) {},
            onPause: () {},
            onResume: () {},
            onStop: () {},
            docked: docked,
            showsStats: showsStats,
          ),
        ),
      ),
    ),
  );

  final states = <String, ActivityRecordingState>{
    'idle': ActivityRecordingState(),
    'recording': ActivityRecordingState(
      status: ActivityRecordingStatus.recording,
      startedAt: DateTime.utc(2026, 9, 11),
    ),
    'paused': ActivityRecordingState(
      status: ActivityRecordingStatus.paused,
      startedAt: DateTime.utc(2026, 9, 11),
    ),
    'auto-paused': ActivityRecordingState(
      status: ActivityRecordingStatus.paused,
      startedAt: DateTime.utc(2026, 9, 11),
      isAutoPaused: true,
    ),
  };

  for (final entry in states.entries) {
    testWidgets('${entry.key} state meets tap target and label guidelines', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ActivityRecordingControls(
              state: entry.value,
              selectedActivityType: ActivityType.run,
              readFavoriteActivityTypes: () =>
                  FavoriteActivityTypes.defaults.types,
              onActivityTypeChanged: (_) {},
              onStart: (_) {},
              onPause: () {},
              onResume: () {},
              onStop: () {},
            ),
          ),
        ),
      );

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  }

  for (final entry in states.entries) {
    for (final docked in [false, true]) {
      testWidgets('${entry.key} state lays out at twice the text size '
          '${docked ? 'docked' : 'floating'} on a narrow screen', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await tester.pumpWidget(app(entry.value, width: 300, docked: docked));

        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('reads each control button once, without repeating the '
      'tooltip', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(states['recording']!));

    expect(
      tester.getSemantics(find.text(l10n.activityPause)),
      matchesSemantics(
        label: l10n.activityPause,
        tooltip: '',
        isButton: true,
        hasTapAction: true,
        hasFocusAction: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
      ),
    );
    // Nor does a node around the button repeat the label as a tooltip.
    final tooltips = <String>[];
    for (
      SemanticsNode? node = tester.getSemantics(find.text(l10n.activityPause));
      node != null;
      node = node.parent
    ) {
      tooltips.add(node.getSemanticsData().tooltip);
    }
    expect(tooltips, everyElement(isEmpty));
    handle.dispose();
  });

  testWidgets('announces an automatic pause', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(states['auto-paused']!));

    expect(
      tester.getSemantics(find.text(l10n.activityAutoPausedIndicator)),
      matchesSemantics(
        label: l10n.activityAutoPausedIndicator,
        isLiveRegion: true,
      ),
    );
    handle.dispose();
  });

  const resumeError = ActivityRecordingError.locationServiceDisabled;
  final resumeRefused = states['paused']!.copyWith(lastError: resumeError);
  final errorStates = {
    'floating': ActivityRecordingState(
      status: ActivityRecordingStatus.failed,
      startedAt: DateTime.utc(2026, 9, 11),
      lastError: ActivityRecordingError.locationStreamFailed,
    ),
    'docked': resumeRefused,
    'stats': resumeRefused,
  };
  for (final MapEntry(key: layout, value: state) in errorStates.entries) {
    testWidgets('announces a recording error in the $layout layout', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final message = state.lastError!.localizedMessage(l10n);
      await tester.pumpWidget(
        app(state, docked: layout == 'docked', showsStats: layout == 'stats'),
      );

      expect(
        tester.getSemantics(find.text(message)),
        matchesSemantics(label: message, isLiveRegion: true),
      );
      handle.dispose();
    });
  }

  testWidgets('announces the same error again when it comes back', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final message = find.text(resumeError.localizedMessage(l10n));
    await tester.pumpWidget(app(resumeRefused));
    final announced = tester.getSemantics(message).id;

    // Redrawn for another reason: nothing new to say.
    await tester.pumpWidget(
      app(resumeRefused.copyWith(elapsedDurationSeconds: 5)),
    );
    expect(tester.getSemantics(message).id, announced);

    // Both platforms announce a live region that is new or whose text changed.
    await tester.pumpWidget(
      app(resumeRefused.copyWith(lastError: resumeError)),
    );
    expect(tester.getSemantics(message).id, isNot(announced));
    handle.dispose();
  });

  testWidgets('reads each live stat as its label and value together', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(states['recording']!));

    expect(
      find.bySemanticsLabel(RegExp('^${l10n.activityStatDuration}\n')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp('^${l10n.activityStatDistance}\n')),
      findsOneWidget,
    );
    handle.dispose();
  });
}
