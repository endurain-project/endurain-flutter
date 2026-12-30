import 'package:endurain/core/models/server_version.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/health_records/controllers/health_overview_controller.dart';
import 'package:endurain/features/health_records/screens/fasting_screen.dart';
import 'package:endurain/features/health_records/screens/health_metric_screen.dart';
import 'package:endurain/features/health_records/screens/health_night_screen.dart';
import 'package:endurain/features/health_records/screens/health_records_screen.dart';
import 'package:endurain/features/health_records/screens/health_sources_screen.dart';
import 'package:endurain/features/health_records/services/health_overview_service.dart';
import 'package:endurain/features/health_records/widgets/health_card.dart';
import 'package:endurain/features/health_records/widgets/health_progress_bar.dart';
import 'package:endurain/features/health_records/widgets/health_sparkline.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/device_locale.dart';
import '../fake_health_server.dart';
import '../health_records_json.dart';

void main() {
  final l10n = AppLocalizationsEn();
  late FakeHealthServer server;
  late ValueNotifier<int> connection;

  setUp(() async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    useDeviceLocale(metricDeviceLocale);
    server = await FakeHealthServer.start();
    connection = ValueNotifier(0);
  });
  tearDown(PlatformUtils.debugResetOverrides);

  Widget screen({
    bool isGuest = false,
    ServerVersion? unsupported,
    VoidCallback? onSignIn,
    Widget? importTile,
    AdaptiveButton? importButton,
  }) => AdaptiveApp(
    title: 'Test',
    home: HealthRecordsScreen(
      createController: () => HealthOverviewController(
        loadOverview: HealthOverviewService(
          repository: server.records,
          now: () => DateTime(2026, 12, 29, 9, 41),
        ).load,
        connectionChanges: connection,
      ),
      repositories: server.repositories,
      isGuest: isGuest,
      onSignIn: onSignIn,
      unsupportedServerVersion: unsupported,
      importTile: importTile,
      importButton: importButton,
    ),
  );

  /// Today as in the plan's mockup.
  void serveADay() {
    server.answers['GET /health/stats/daily'] = dashboardJson({
      'sleep': {
        'total_sleep_seconds': 26880,
        'resting_heart_rate': 52,
        'hrv_status': null,
        'overnight_hrv_ms': null,
        'avg_skin_temp_deviation': 0.2,
      },
      'weight': {'date': '2026-12-28', 'weight_kg': 70.4, 'bmi': 22.47},
      'steps': {'steps': 6238},
      'poop': {'count': 1},
      'targets': targetsJson({'steps': 8000, 'sleep_seconds': 28800}),
    });
    server.answers['GET /health/sleep/chart'] = chartJson({
      '2026-12-26': 25000,
      '2026-12-28': 28000,
      '2026-12-29': 26880,
    });
  }

  Finder card(String title) =>
      find.ancestor(of: find.text(title), matching: find.byType(HealthCard));

  Finder inCard(String title, Finder finder) =>
      find.descendant(of: card(title), matching: finder);

  /// Tall enough for every card.
  void useTallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  for (final isApple in [false, true]) {
    testWidgets('shows today with units, targets and trends, '
        '${isApple ? 'cupertino' : 'material'}', (tester) async {
      PlatformUtils.debugIsApplePlatformOverride = isApple;
      useTallPhone(tester);
      serveADay();
      await tester.pumpWidget(screen());
      await tester.pumpAndSettle();

      expect(inCard(l10n.healthMetricSleep, find.text('7 h 28 min')), findsOne);
      expect(inCard(l10n.healthMetricSleep, find.text('Target 8 h')), findsOne);
      expect(
        inCard(l10n.healthMetricSleep, find.byType(HealthSparkline)),
        findsOne,
      );
      expect(
        inCard(l10n.healthMetricRestingHeartRate, find.text('52 bpm')),
        findsOne,
      );
      expect(
        inCard(l10n.healthMetricSkinTemperature, find.text('+0.2 °C')),
        findsOne,
      );
      expect(inCard(l10n.healthMetricWeight, find.text('70.4 kg')), findsOne);
      expect(
        inCard(l10n.healthMetricWeight, find.text('Yesterday · BMI 22.5')),
        findsOne,
      );
      expect(
        inCard(l10n.healthMetricSteps, find.text('78% of 8,000')),
        findsOne,
      );
      expect(
        tester
            .widget<HealthProgressBar>(
              inCard(l10n.healthMetricSteps, find.byType(HealthProgressBar)),
            )
            .share,
        closeTo(0.78, 0.001),
      );
      expect(
        inCard(l10n.healthMetricWater, find.text(l10n.healthNoDataToday)),
        findsOne,
      );
      expect(
        inCard(l10n.healthMetricFasting, find.text(l10n.healthNotFasting)),
        findsOne,
      );
      expect(
        inCard(l10n.healthMetricBowelMovements, find.text('1 today')),
        findsOne,
      );
      // Never had an HRV value.
      expect(find.text(l10n.healthMetricOvernightHrv), findsNothing);
    });
  }

  testWidgets('follows the imperial system', (tester) async {
    useDeviceLocale(imperialDeviceLocale);
    useTallPhone(tester);
    serveADay();
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();

    expect(find.text('155.2 lb'), findsOne);
    expect(find.text('+0.4 °F'), findsOne);
  });

  testWidgets('a card is one button that reads all it shows', (tester) async {
    final semantics = tester.ensureSemantics();
    useTallPhone(tester);
    serveADay();
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();

    final node = tester.getSemantics(
      find.bySemanticsLabel(RegExp(r'Steps\n6,238\n78% of 8,000')),
    );
    expect(node.flagsCollection.isButton, isTrue);
    semantics.dispose();
  });

  testWidgets('large text puts one card in a row and never overflows', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    serveADay();
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(card(l10n.healthMetricSteps)).dx,
      tester.getTopLeft(card(l10n.healthMetricWater)).dx,
    );
  });

  testWidgets('a card opens its metric, and coming back reloads', (
    tester,
  ) async {
    useTallPhone(tester);
    serveADay();
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    await tester.tap(card(l10n.healthMetricSteps));
    await tester.pumpAndSettle();
    expect(find.byType(HealthMetricScreen), findsOne);

    server.requests.clear();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(server.log, contains('GET /health/stats/daily'));
  });

  testWidgets('a running fast shows its share of its own target', (
    tester,
  ) async {
    useTallPhone(tester);
    final start = DateTime.now().toUtc().subtract(
      const Duration(hours: 10, seconds: 5),
    );
    server.answers['GET /health/stats/daily'] = dashboardJson({
      'fasting': fastJson(start: start.toIso8601String()),
      'targets': targetsJson({'fasting_seconds': 57600}),
    });
    server.answers['GET /health/fasting'] = pageJson([
      fastJson(
        start: start.toIso8601String(),
        values: {'target_duration_seconds': 72000},
      ),
    ]);
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();

    expect(inCard(l10n.healthMetricFasting, find.text('10 h')), findsOne);
    expect(
      inCard(l10n.healthMetricFasting, find.text('50% of 20 h')),
      findsOne,
    );
    await tester.tap(card(l10n.healthMetricFasting));
    await tester.pumpAndSettle();
    expect(find.byType(FastingScreen), findsOne);
  });

  testWidgets('the last fast is told, and leads to the fasts, for someone who '
      'only fasts', (tester) async {
    server.answers['GET /health/fasting'] = pageJson([
      fastJson(
        start: '2026-12-29T10:00:00Z',
        status: 'completed',
        duration: 57600,
      ),
    ]);
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();

    expect(find.text(l10n.healthEmptyTitle), findsNothing);
    expect(inCard(l10n.healthMetricFasting, find.text('16 h')), findsOne);
    expect(
      inCard(
        l10n.healthMetricFasting,
        find.text('${l10n.healthLastFast} \u00b7 ${l10n.healthToday}'),
      ),
      findsOne,
    );
  });

  testWidgets('the pages of an account close when it signs out', (
    tester,
  ) async {
    useTallPhone(tester);
    serveADay();
    server.answers['GET /health/sleep/days'] = pageJson([
      dayJson('2026-12-29', [nightJson()]),
    ]);
    server.answers['GET /health/sleep/night-1'] = nightJson();
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    await tester.tap(card(l10n.healthMetricSleep));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Endurain Mobile'));
    await tester.pumpAndSettle();
    expect(find.byType(HealthNightScreen), findsOne);

    server.accountChanges.notifyListeners();
    await tester.pumpAndSettle();

    expect(find.byType(HealthNightScreen, skipOffstage: false), findsNothing);
    expect(find.byType(HealthMetricScreen, skipOffstage: false), findsNothing);
    expect(card(l10n.healthMetricSleep), findsOne);
  });

  testWidgets('two panes show a metric beside the cards', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    serveADay();
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<HealthMetricScreen>(find.byType(HealthMetricScreen))
          .metric
          .name,
      'sleep',
    );

    await tester.tap(card(l10n.healthMetricSteps));
    await tester.pumpAndSettle();

    final pane = tester.widget<HealthMetricScreen>(
      find.byType(HealthMetricScreen),
    );
    expect(pane.metric.name, 'steps');
    expect(pane.embedded, isTrue);
    expect(
      tester.widget<HealthCard>(card(l10n.healthMetricSteps)).selected,
      isTrue,
    );
  });

  testWidgets('a guest is asked to sign in, and nothing is requested', (
    tester,
  ) async {
    var signIns = 0;
    await tester.pumpWidget(screen(isGuest: true, onSignIn: () => signIns++));
    await tester.pumpAndSettle();

    expect(find.text(l10n.healthGuestTitle), findsOne);
    await tester.tap(find.text(l10n.signInConnectServer));
    expect(signIns, 1);
    expect(server.requests, isEmpty);

    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    expect(server.log, contains('GET /health/stats/daily'));
  });

  testWidgets('an older server is asked to be updated, and shows the data '
      'once it is', (tester) async {
    await tester.pumpWidget(screen(unsupported: const ServerVersion(0, 22, 3)));
    await tester.pumpAndSettle();
    expect(find.text(l10n.healthServerTooOldTitle), findsOne);
    expect(find.text(l10n.healthServerTooOldMessage('0.22.3')), findsOne);
    expect(server.requests, isEmpty);

    serveADay();
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    expect(find.text('6,238'), findsOne);
  });

  testWidgets('without any data it says so', (tester) async {
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();

    expect(find.text(l10n.healthEmptyTitle), findsOne);
  });

  testWidgets('without any data it offers the import first', (tester) async {
    await tester.pumpWidget(
      screen(
        importTile: const Text('import tile'),
        importButton: AdaptiveButton(label: 'import button', onPressed: () {}),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('import button')).dy,
      lessThan(tester.getTopLeft(find.text(l10n.healthLogEntry)).dy),
    );
    expect(find.text('import tile'), findsNothing);
  });

  testWidgets('the import comes before the values', (tester) async {
    serveADay();
    await tester.pumpWidget(screen(importTile: const Text('import tile')));
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('import tile')).dy,
      lessThan(tester.getTopLeft(find.text(l10n.healthMetricSleep)).dy),
    );
  });

  testWidgets('offline: says why, and tries again', (tester) async {
    serveADay();
    server.isOffline = true;
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    expect(find.text(l10n.healthLoadFailedTitle), findsOne);
    expect(find.text(l10n.errorNetworkUnavailable), findsOne);

    server.isOffline = false;
    await tester.tap(find.text(l10n.tryAgain));
    await tester.pumpAndSettle();
    expect(find.text('6,238'), findsOne);
  });

  testWidgets('offline later: keeps the values and says they are old', (
    tester,
  ) async {
    useTallPhone(tester);
    serveADay();
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    expect(find.text(l10n.healthRefreshFailed), findsNothing);

    server.isOffline = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('6,238'), findsOne);
    expect(find.text(l10n.healthRefreshFailed), findsOne);
  });

  testWidgets('another account replaces the values', (tester) async {
    useTallPhone(tester);
    serveADay();
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    server.answers['GET /health/stats/daily'] = dashboardJson({
      'steps': {'steps': 12},
    });

    connection.value++;
    await tester.pumpAndSettle();

    expect(find.text('6,238'), findsNothing);
    expect(find.text('12'), findsOne);
  });

  testWidgets('without any data the first entry can be logged', (tester) async {
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.healthLogEntry));
    await tester.pumpAndSettle();

    expect(find.text(l10n.healthLogTitle), findsOne);
  });

  testWidgets('a card logs its metric with a button of its own', (
    tester,
  ) async {
    serveADay();
    server.answers['POST /health/water'] = (_) {
      server.answers['GET /health/stats/daily'] = dashboardJson({
        'water': {'amount_ml': 250.0},
      });
      return <String, Object?>{};
    };
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    final add = find.byTooltip(l10n.healthLogMetric(l10n.healthMetricWater));
    await tester.ensureVisible(add);
    await tester.pumpAndSettle();
    await tester.tap(add);
    await tester.pumpAndSettle();
    await tester.tap(find.text('+250'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.healthSaveValue('250 ml')));
    await tester.pumpAndSettle();

    expect(find.byType(HealthMetricScreen), findsNothing);
    expect(find.text('250 ml'), findsOne);
  });

  testWidgets('the sources open from below the cards', (tester) async {
    serveADay();
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();
    final sources = find.text(l10n.healthSources);
    await tester.ensureVisible(sources);
    await tester.pumpAndSettle();
    await tester.tap(sources);
    await tester.pumpAndSettle();

    expect(find.byType(HealthSourcesScreen), findsOne);
  });

  testWidgets('heart rate variability says how it compares', (tester) async {
    server.answers['GET /health/stats/daily'] = dashboardJson({
      'sleep': {
        'total_sleep_seconds': 26880,
        'resting_heart_rate': null,
        'hrv_status': 'UNBALANCED',
        'overnight_hrv_ms': 48.8,
        'avg_skin_temp_deviation': null,
      },
    });
    await tester.pumpWidget(screen());
    await tester.pumpAndSettle();

    expect(find.text(l10n.healthHrvUnbalanced), findsOne);
  });
}
