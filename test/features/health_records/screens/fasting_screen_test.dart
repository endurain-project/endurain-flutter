import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/health_records/screens/fasting_screen.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fake_health_server.dart';
import '../health_records_json.dart';

void main() {
  final l10n = AppLocalizationsEn();
  late FakeHealthServer server;
  late DateTime now;

  setUp(() async {
    server = await FakeHealthServer.start();
    now = DateTime.utc(2026, 12, 29, 17, 20);
  });
  tearDown(PlatformUtils.debugResetOverrides);

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: FastingScreen(records: server.records, now: () => now),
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
}
