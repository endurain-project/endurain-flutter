import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/favorite_activity_types.dart';
import 'package:endurain/features/activity/models/split_interval.dart';
import 'package:endurain/features/activity/services/split_tracker.dart';
import 'package:endurain/features/activity/widgets/activity_idle_start_controls.dart';
import 'package:endurain/features/activity/widgets/activity_recording_controls.dart';
import 'package:endurain/features/activity/widgets/recording_stats_view.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/widget_test_app.dart';

void main() {
  final l10n = AppLocalizationsEn();

  setUp(() => PlatformUtils.debugIsApplePlatformOverride = false);
  tearDown(PlatformUtils.debugResetOverrides);

  ActivityRecordingState state(ActivityRecordingStatus status) =>
      ActivityRecordingState(
        status: status,
        activityType: ActivityType.run,
        isAutoPaused: status == ActivityRecordingStatus.paused,
      );

  Future<void> pump(
    WidgetTester tester, {
    ActivityRecordingStatus status = ActivityRecordingStatus.recording,
    bool showsStats = true,
    bool docked = false,
    VoidCallback? onToggleView,
    SplitProgress? splits,
    VoidCallback? onPause,
  }) {
    return tester.pumpWidget(
      TestScaffoldApp(
        child: SizedBox(
          width: docked ? 360 : 400,
          height: 700,
          child: ActivityRecordingControls(
            state: state(status),
            selectedActivityType: ActivityType.run,
            readFavoriteActivityTypes: () =>
                FavoriteActivityTypes.defaults.types,
            onActivityTypeChanged: (_) {},
            onStart: (_) {},
            onPause: onPause,
            onResume: () {},
            onStop: () {},
            docked: docked,
            showsStats: showsStats,
            onToggleView: onToggleView,
            splits: splits,
          ),
        ),
      ),
    );
  }

  testWidgets('the stats view fills the area with the controls at the bottom', (
    tester,
  ) async {
    var paused = false;
    await pump(tester, onToggleView: () {}, onPause: () => paused = true);

    expect(find.byKey(const ValueKey('activityRecordingStatsView')), findsOne);
    expect(find.byType(RecordingStatsView), findsOneWidget);
    expect(
      find.byKey(const ValueKey('activityRecordingControlsSurface')),
      findsNothing,
    );
    final pause = find.text(l10n.activityPause);
    expect(tester.getBottomLeft(pause).dy, greaterThan(450));
    await tester.tap(pause);
    expect(paused, isTrue);
  });

  testWidgets('the map button on the stats view toggles the view', (
    tester,
  ) async {
    var toggled = 0;
    await pump(tester, onToggleView: () => toggled++);

    await tester.tap(find.byTooltip(l10n.recordingViewMap));

    expect(toggled, 1);
  });

  testWidgets('the map view offers a stats button beside the controls', (
    tester,
  ) async {
    var toggled = 0;
    await pump(tester, showsStats: false, onToggleView: () => toggled++);

    expect(
      find.byKey(const ValueKey('activityRecordingControlsSurface')),
      findsOneWidget,
    );
    expect(find.byType(RecordingStatsView), findsNothing);
    await tester.tap(find.byTooltip(l10n.recordingViewStats));
    expect(toggled, 1);
  });

  testWidgets('a docked panel always shows the stats, without a toggle', (
    tester,
  ) async {
    await pump(
      tester,
      docked: true,
      showsStats: false,
      onToggleView: () {},
      splits: const SplitProgress(
        unit: SplitIntervalUnit.distance,
        current: 30,
      ),
    );

    expect(
      find.byKey(const ValueKey('activityRecordingControlsPanel')),
      findsOneWidget,
    );
    expect(find.byType(RecordingStatsView), findsOneWidget);
    expect(find.text(l10n.activitySplitCurrent), findsOneWidget);
    expect(find.byTooltip(l10n.recordingViewMap), findsNothing);
    expect(find.byTooltip(l10n.recordingViewStats), findsNothing);
  });

  testWidgets('the toggle sits in the top corner of the stats and map view', (
    tester,
  ) async {
    Future<void> expectTopTrailing(String label) async {
      final box = tester.getRect(find.byTooltip(label));
      expect(box.top, lessThan(100));
      expect(box.right, greaterThan(300));
    }

    await pump(tester, onToggleView: () {});
    await expectTopTrailing(l10n.recordingViewMap);

    await pump(tester, showsStats: false, onToggleView: () {});
    await expectTopTrailing(l10n.recordingViewStats);
  });

  testWidgets('an idle recording can show the stats and switch back', (
    tester,
  ) async {
    var toggled = 0;
    await pump(
      tester,
      status: ActivityRecordingStatus.idle,
      onToggleView: () => toggled++,
    );

    expect(find.byType(RecordingStatsView), findsOneWidget);
    expect(find.byType(ActivityIdleStartControls), findsOneWidget);
    await tester.tap(find.byTooltip(l10n.recordingViewMap));
    expect(toggled, 1);

    await pump(
      tester,
      status: ActivityRecordingStatus.idle,
      showsStats: false,
      onToggleView: () => toggled++,
    );

    expect(find.byType(RecordingStatsView), findsNothing);
    await tester.tap(find.byTooltip(l10n.recordingViewStats));
    expect(toggled, 2);
  });

  testWidgets('a stopping recording has no toggle and shows no stats view', (
    tester,
  ) async {
    await pump(
      tester,
      status: ActivityRecordingStatus.stopping,
      onToggleView: () {},
    );

    expect(find.byType(RecordingStatsView), findsNothing);
    expect(find.byTooltip(l10n.recordingViewMap), findsNothing);
    expect(find.byTooltip(l10n.recordingViewStats), findsNothing);
  });

  testWidgets('a paused recording keeps its message', (tester) async {
    await pump(tester, status: ActivityRecordingStatus.paused);

    expect(find.text(l10n.activityAutoPausedIndicator), findsOneWidget);
    expect(find.text(l10n.activityResume), findsOneWidget);
  });
}
