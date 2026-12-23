import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/recorded_sensor_sample.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';
import 'package:endurain/features/activity/models/split_interval.dart';
import 'package:endurain/features/activity/services/activity_stats_formatter.dart';
import 'package:endurain/features/activity/services/split_tracker.dart';
import 'package:endurain/features/activity/widgets/recording_stats_view.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/widget_test_app.dart';

void main() {
  final l10n = AppLocalizationsEn();
  final formatter = ActivityStatsFormatter.of(l10n);

  ActivityRecordingState state({
    ActivityType type = ActivityType.run,
    int? power,
    int? cadence,
    int? heartRate,
  }) => ActivityRecordingState(
    status: ActivityRecordingStatus.recording,
    activityType: type,
    elapsedDurationSeconds: 754,
    sensorReadings: {
      for (final (kind, value) in [
        (RecordedSensorKind.heartRate, heartRate),
        (RecordedSensorKind.power, power),
        (RecordedSensorKind.cadence, cadence),
      ])
        if (value != null) kind: (value: value, elapsedSeconds: 754),
    },
  );

  Future<void> pump(
    WidgetTester tester,
    ActivityRecordingState state, {
    SplitProgress? splits,
  }) => tester.pumpWidget(
    TestScaffoldApp(
      child: SingleChildScrollView(
        child: RecordingStatsView(
          state: state,
          splits: splits,
          formatter: formatter,
        ),
      ),
    ),
  );

  testWidgets('shows distance, time, pace and heart rate', (tester) async {
    await pump(tester, state(heartRate: 150));

    expect(find.text(l10n.activityStatDistance), findsOneWidget);
    expect(find.text(formatter.formatDistance(0)), findsOneWidget);
    expect(find.text(l10n.activityStatDuration), findsOneWidget);
    expect(find.text('12:34'), findsOneWidget);
    expect(find.text(l10n.activityStatPace), findsOneWidget);
    expect(find.text(l10n.activityStatHeartRate), findsOneWidget);
    expect(find.textContaining('150'), findsOneWidget);
  });

  testWidgets('shows speed for a ride', (tester) async {
    await pump(tester, state(type: ActivityType.ride));

    expect(find.text(l10n.activityStatSpeed), findsOneWidget);
    expect(find.text(l10n.activityStatPace), findsNothing);
  });

  testWidgets('shows power and cadence only once a reading arrives', (
    tester,
  ) async {
    await pump(tester, state());
    expect(find.text(l10n.activityStatPower), findsNothing);
    expect(find.text(l10n.activityStatCadence), findsNothing);

    await pump(tester, state(power: 210, cadence: 88));
    expect(find.text(l10n.activityStatPower), findsOneWidget);
    expect(find.text(l10n.activityStatCadence), findsOneWidget);
  });

  testWidgets('leaves splits out without progress', (tester) async {
    await pump(tester, state());

    expect(find.text(l10n.activitySplitCurrent), findsNothing);
  });

  testWidgets('shows the time of a distance split', (tester) async {
    await pump(
      tester,
      state(),
      splits: const SplitProgress(
        unit: SplitIntervalUnit.distance,
        current: 95,
        last: 305,
      ),
    );

    expect(find.text(l10n.activitySplitCurrent), findsOneWidget);
    expect(find.text('1:35'), findsOneWidget);
    expect(find.text('5:05'), findsOneWidget);
  });

  testWidgets('shows the distance of a time split, "-" when unknown', (
    tester,
  ) async {
    await pump(
      tester,
      state(),
      splits: const SplitProgress(unit: SplitIntervalUnit.time, current: 420),
    );

    expect(find.text(formatter.formatDistance(420)), findsOneWidget);
    expect(find.text('-'), findsWidgets);
  });

  testWidgets('leaves the lap row out until a lap is marked', (tester) async {
    await pump(tester, state());

    expect(find.text(l10n.activityLapLast), findsNothing);
  });

  testWidgets('shows the running lap beside the last lap', (tester) async {
    final startedAt = DateTime.utc(2026, 3);
    await pump(
      tester,
      state()
          .copyWith(startedAt: startedAt)
          .withLap(
            RecordingLapMark(
              at: startedAt.add(const Duration(seconds: 300)),
              elapsedSeconds: 300,
            ),
          )
          .withLap(
            RecordingLapMark(
              at: startedAt.add(const Duration(seconds: 700)),
              elapsedSeconds: 700,
            ),
          ),
    );

    // 754 s recorded: lap 3 has run 54 s since the mark at 700 s, and lap 2
    // closed after 400 s.
    final noDistance = formatter.formatDistance(0);
    expect(find.text(l10n.activityLapNumber(3)), findsOneWidget);
    expect(
      find.text(l10n.activityLapProgress('0:54', noDistance)),
      findsOneWidget,
    );
    expect(find.text(l10n.activityLapLast), findsOneWidget);
    expect(
      find.text(l10n.activityLapProgress('6:40', noDistance)),
      findsOneWidget,
    );
  });
}
