import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/health_records/screens/fasting_screen.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/signed_in_api_client.dart';
import '../fake_health_server.dart';
import '../health_records_json.dart';

void main() {
  final l10n = AppLocalizationsEn();
  late FakeHealthServer server;
  late DateTime now;

  setUp(() async {
    server = await FakeHealthServer.start();
    now = DateTime.utc(2026, 12, 29, 17, 20);
    server.now = () => now;
  });
  tearDown(PlatformUtils.debugResetOverrides);

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: FastingScreen(controllers: server.controllers, now: () => now),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final isApple in [false, true]) {
    testWidgets('a running fast counts the minutes until its target, '
        '${isApple ? 'cupertino' : 'material'}', (tester) async {
      PlatformUtils.debugIsApplePlatformOverride = isApple;
      server.answers['GET /health/fasting/active'] = fastJson(
        start: '2026-12-29T04:00:00Z',
      );
      server.answers['GET /health/fasting'] = pageJson([
        fastJson(start: '2026-12-29T04:00:00Z'),
        fastJson(
          id: 'fast-0',
          start: '2026-12-27T20:00:00Z',
          status: 'broken',
          duration: 36000,
          values: {'fasting_type': 'OMAD', 'notes': 'felt dizzy'},
        ),
      ], total: 2);
      server.answers['GET /health/fasting/stats'] = {
        'total_fasts': 7,
        'current_streak': 1,
        'longest_streak': 3,
        'avg_duration_seconds': 63282,
        'total_fasting_seconds': 442980,
        'completion_rate': 70.0,
      };
      await open(tester);

      expect(find.text('13 h 20 min'), findsOne);
      expect(find.text('83% of 16 h'), findsOne);
      expect(find.text('Fast in progress · 16:8'), findsOne);
      expect(find.text('1 day'), findsOne);
      expect(find.text('3 days'), findsOne);
      expect(find.text('70%'), findsOne);
      expect(find.text('One meal a day · Broken · felt dizzy'), findsOne);
      expect(find.text('10 h'), findsOne);

      now = now.add(const Duration(minutes: 1));
      await tester.pump(const Duration(seconds: 10));
      expect(find.text('13 h 21 min'), findsOne);

      now = now.add(const Duration(hours: 3));
      await tester.pump(const Duration(seconds: 10));
      expect(find.text(l10n.healthFastTargetReached), findsOne);
    });
  }

  testWidgets('without fasts it says so', (tester) async {
    await open(tester);
    expect(find.text(l10n.healthFastsEmpty), findsOne);
    expect(find.text(l10n.healthFastTotal), findsNothing);
  });

  testWidgets('offline: says why, and tries again', (tester) async {
    server.isOffline = true;
    await open(tester);
    expect(find.text(l10n.healthLoadFailedTitle), findsOne);

    server.isOffline = false;
    await tester.tap(find.text(l10n.tryAgain));
    await tester.pumpAndSettle();
    expect(find.text(l10n.healthFastsEmpty), findsOne);
  });

  group('ending a fast', () {
    setUp(() {
      PlatformUtils.debugIsApplePlatformOverride = false;
      server.answers['GET /health/fasting/active'] = fastJson(
        start: '2026-12-29T04:00:00Z',
      );
      server.answers['POST /health/fasting/fast-1/complete'] = (_) {
        server.answers['GET /health/fasting/active'] = null;
        return <String, Object?>{};
      };
    });

    final l10n = AppLocalizationsEn();

    testWidgets('before its target asks first', (tester) async {
      await open(tester);
      expect(find.text(l10n.healthCompleteFast), findsNothing);
      await tester.tap(find.text(l10n.healthBreakFast));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.healthKeepFasting));
      await tester.pumpAndSettle();
      expect(server.writes, isEmpty);

      await tester.tap(find.text(l10n.healthBreakFast));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.healthBreakFast).last);
      await tester.pumpAndSettle();

      expect(server.writes, ['POST /health/fasting/fast-1/complete']);
      // The page reads again what it shows.
      expect(find.text(l10n.healthStartFast), findsOne);
    });

    testWidgets('that reached its target completes it at once', (tester) async {
      now = DateTime.utc(2026, 12, 29, 21);
      await open(tester);
      await tester.tap(find.text(l10n.healthCompleteFast));
      await tester.pumpAndSettle();

      final request = server.requests.lastWhere(
        (request) => request.method == 'POST',
      );
      expect(request.body, contains('"status":"completed"'));
    });

    testWidgets('that is not to count cancels it', (tester) async {
      await open(tester);
      await tester.tap(find.text(l10n.healthCancelFast));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.healthCancelFast).last);
      await tester.pumpAndSettle();

      final request = server.requests.lastWhere(
        (request) => request.method == 'POST',
      );
      expect(request.body, contains('"status":"cancelled"'));
    });

    testWidgets('ends the one that was asked about', (tester) async {
      await open(tester);
      await tester.tap(find.text(l10n.healthBreakFast));
      await tester.pumpAndSettle();
      // Meanwhile it ended elsewhere, and another one began.
      server.answers['GET /health/fasting/active'] = fastJson(
        id: 'fast-2',
        start: '2026-12-29T16:00:00Z',
      );
      server.answers['POST /health/fasting/fast-1/complete'] = jsonResponse(
        conflictJson(),
        status: 409,
      );
      server.changes.announce();
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.healthBreakFast).last);
      await tester.pumpAndSettle();

      expect(server.writes, ['POST /health/fasting/fast-1/complete']);
      expect(find.text(l10n.errorHealthEntryChanged), findsOne);
    });

    testWidgets('that ended elsewhere says so and reads it again', (
      tester,
    ) async {
      await open(tester);
      server.answers['POST /health/fasting/fast-1/complete'] = jsonResponse(
        conflictJson(),
        status: 409,
      );
      server.answers['GET /health/fasting/active'] = null;
      await tester.tap(find.text(l10n.healthCancelFast));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.healthCancelFast).last);
      await tester.pumpAndSettle();

      expect(find.text(l10n.errorHealthEntryChanged), findsOne);
      expect(find.text(l10n.healthStartFast), findsOne);
    });
  });

  testWidgets('a fast without a target of its own takes the usual one', (
    tester,
  ) async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    server.answers['GET /health/targets'] = targetsJson({
      'fasting_seconds': 36000,
    });
    server.answers['GET /health/fasting/active'] = fastJson(
      start: '2026-12-29T04:00:00Z',
      values: {'target_duration_seconds': null},
    );
    await open(tester);

    expect(find.text(AppLocalizationsEn().healthCompleteFast), findsOne);
  });
}
