import 'package:endurain/core/localization/app_locales.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';
import 'package:endurain/features/activity/widgets/activity_completion_summary.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/device_locale.dart';

void main() {
  // Unit rendering follows the device region, and the test harness
  // reports en-US (imperial) by default. Pin a metric region so these
  // metric assertions are explicit rather than harness-dependent.
  setUp(() => useDeviceLocale(metricDeviceLocale));

  group('ActivityCompletionSummary', () {
    final l10n = AppLocalizationsEn();

    Future<void> pumpSummary(WidgetTester tester, LocalActivityRecord record) =>
        tester.pumpWidget(
          _TestApp(child: ActivityCompletionSummary(record: record)),
        );

    testWidgets('lists the laps of a recording with laps', (tester) async {
      final record = _record(
        activityType: ActivityType.ride,
        elapsedDurationSeconds: 600,
        movingDurationSeconds: 600,
        distanceMeters: 6000,
        averageSpeedMetersPerSecond: 10,
        maxSpeedMetersPerSecond: 12,
      );
      await pumpSummary(tester, record);
      expect(find.text(l10n.activityLapsHeading), findsNothing);

      await tester.pumpWidget(
        _TestApp(
          child: ActivityCompletionSummary(
            record: record,
            laps: [
              RecordingLap(
                number: 1,
                startedAt: record.startedAt,
                durationSeconds: 400,
                distanceMeters: 4000,
              ),
              RecordingLap(
                number: 2,
                startedAt: record.startedAt.add(const Duration(seconds: 400)),
                durationSeconds: 200,
                distanceMeters: 2000,
              ),
            ],
          ),
        ),
      );

      // A ride's laps show speed: 10 m/s is 36.0 km/h.
      expect(find.text(l10n.activityLapsHeading), findsOneWidget);
      expect(find.text(l10n.activityLapNumber(1)), findsOneWidget);
      expect(
        find.text(l10n.activityLapSummary('6:40', '4.00 km', '36.0 km/h')),
        findsOneWidget,
      );
      expect(
        find.text(l10n.activityLapSummary('3:20', '2.00 km', '36.0 km/h')),
        findsOneWidget,
      );
    });

    testWidgets('shows the stored metrics of a ride', (tester) async {
      await pumpSummary(
        tester,
        _record(
          activityType: ActivityType.ride,
          elapsedDurationSeconds: 1300,
          movingDurationSeconds: 1200.9,
          distanceMeters: 8420,
          averageSpeedMetersPerSecond: 7.01,
          maxSpeedMetersPerSecond: 12.5,
          elevationGainMeters: 104,
          averageHeartRateBpm: 140,
          averagePowerWatts: 250,
          averageCadenceRpm: 85,
        ),
      );

      expect(find.text(l10n.activityHistorySummary), findsOneWidget);
      expect(find.text(l10n.activityTypeRide), findsOneWidget);
      // The moving time in whole seconds, as the server shows it.
      expect(find.text(l10n.activityStatDuration), findsOneWidget);
      expect(find.text('20:00'), findsOneWidget);
      expect(find.text(l10n.activityStatElapsedTime), findsOneWidget);
      expect(find.text('21:40'), findsOneWidget);
      expect(find.text('8.42 km'), findsOneWidget);
      expect(find.text(l10n.activityHistoryAverageSpeed), findsOneWidget);
      expect(find.text('25.2 km/h'), findsOneWidget);
      expect(find.text(l10n.activityStatPace), findsNothing);
      expect(find.text(l10n.activityStatMaxSpeed), findsOneWidget);
      expect(find.text('45.0 km/h'), findsOneWidget);
      expect(find.text(l10n.activityStatElevationGain), findsOneWidget);
      expect(find.text('104 m'), findsOneWidget);
      expect(find.text(l10n.activityStatAvgHeartRate), findsOneWidget);
      expect(find.text('140 bpm'), findsOneWidget);
      expect(find.text(l10n.activityStatAvgPower), findsOneWidget);
      expect(find.text('250 W'), findsOneWidget);
      expect(find.text(l10n.activityStatAvgCadence), findsOneWidget);
      expect(find.text('85 rpm'), findsOneWidget);
      expect(find.text(l10n.activityHistoryPointCount), findsOneWidget);
      expect(find.text('70'), findsOneWidget);
    });

    for (final activityType in [
      ActivityType.run,
      ActivityType.walk,
      ActivityType.hike,
    ]) {
      testWidgets('shows the pace of a ${activityType.name}', (tester) async {
        await pumpSummary(
          tester,
          _record(
            activityType: activityType,
            movingDurationSeconds: 1500,
            distanceMeters: 5000,
            averageSpeedMetersPerSecond: 5000 / 1500,
          ),
        );

        expect(find.text(l10n.activityStatPace), findsOneWidget);
        expect(find.text('5:00 min/km'), findsOneWidget);
        expect(find.text(l10n.activityHistoryAverageSpeed), findsNothing);
      });
    }

    testWidgets('hides the elapsed time when it equals the duration', (
      tester,
    ) async {
      await pumpSummary(
        tester,
        _record(elapsedDurationSeconds: 1200, movingDurationSeconds: 1200.4),
      );

      expect(find.text('20:00'), findsOneWidget);
      expect(find.text(l10n.activityStatElapsedTime), findsNothing);
    });

    testWidgets('omits the metrics the track has no data for', (tester) async {
      await pumpSummary(tester, _record());

      expect(find.text(l10n.activityStatElevationGain), findsNothing);
      expect(find.text(l10n.activityStatAvgHeartRate), findsNothing);
      expect(find.text(l10n.activityStatAvgPower), findsNothing);
      expect(find.text(l10n.activityStatAvgCadence), findsNothing);
      expect(find.text(l10n.activityStatMaxSpeed), findsOneWidget);
    });

    testWidgets('renders a recording without any distance', (tester) async {
      await pumpSummary(
        tester,
        _record(
          elapsedDurationSeconds: 0,
          movingDurationSeconds: 0,
          distanceMeters: 0,
          averageSpeedMetersPerSecond: null,
          maxSpeedMetersPerSecond: null,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text(l10n.activityTypeOther), findsOneWidget);
      expect(find.text('0:00'), findsOneWidget);
      expect(find.text('0 m'), findsOneWidget);
      expect(find.text('-'), findsNWidgets(2));
    });
  });
}

LocalActivityRecord _record({
  ActivityType activityType = ActivityType.other,
  int elapsedDurationSeconds = 1200,
  double? movingDurationSeconds = 1200,
  double distanceMeters = 5000,
  double? averageSpeedMetersPerSecond = 4,
  double? maxSpeedMetersPerSecond = 6,
  double? elevationGainMeters,
  int? averageHeartRateBpm,
  int? averagePowerWatts,
  int? averageCadenceRpm,
}) {
  final startedAt = DateTime.utc(2026, 6, 2, 14, 30);
  return LocalActivityRecord(
    id: 'activity_1',
    activityType: activityType,
    startedAt: startedAt,
    endedAt: startedAt.add(Duration(seconds: elapsedDurationSeconds)),
    elapsedDurationSeconds: elapsedDurationSeconds,
    movingDurationSeconds: movingDurationSeconds,
    distanceMeters: distanceMeters,
    averageSpeedMetersPerSecond: averageSpeedMetersPerSecond,
    maxSpeedMetersPerSecond: maxSpeedMetersPerSecond,
    elevationGainMeters: elevationGainMeters,
    averageHeartRateBpm: averageHeartRateBpm,
    averagePowerWatts: averagePowerWatts,
    averageCadenceRpm: averageCadenceRpm,
    pointCount: 70,
    activityFileName: 'activity_1.gpx',
    uploadStatus: LocalActivityUploadStatus.pending,
    createdAt: startedAt,
    updatedAt: startedAt,
  );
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
