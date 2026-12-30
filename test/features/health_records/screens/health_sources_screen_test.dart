import 'dart:async';

import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/screens/health_sources_screen.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/device_locale.dart';
import '../fake_health_server.dart';
import '../health_records_json.dart';

void main() {
  final l10n = AppLocalizationsEn();
  late FakeHealthServer server;

  setUp(() async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    useDeviceLocale(metricDeviceLocale);
    server = await FakeHealthServer.start();
    server.answers['GET /health/data-sources'] = pageJson([
      sourceJson(
        id: 'oura',
        values: {'origin_app': 'com.ouraring.oura', 'origin_name': 'Oura'},
      ),
      sourceJson(id: 'manual', kind: 'manual'),
      sourceJson(
        id: 'garmin',
        kind: 'provider',
        values: {'provider': 'garmin'},
      ),
    ]);
  });
  tearDown(PlatformUtils.debugResetOverrides);

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: Builder(
          builder: (context) => Center(
            child: AdaptiveButton(
              label: 'open',
              onPressed: () => HealthSourcesScreen.open(
                context,
                server.repositories,
                metric: HealthMetric.water,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  /// Drags the last source to the top.
  Future<void> drag(WidgetTester tester) async {
    final gesture = await tester.startGesture(
      tester.getCenter(find.byIcon(Icons.drag_handle).last),
    );
    await tester.pump(const Duration(milliseconds: 200));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(0, -20));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();
  }

  for (final isApple in [false, true]) {
    testWidgets('the order is dragged and saved, '
        '${isApple ? 'cupertino' : 'material'}', (tester) async {
      PlatformUtils.debugIsApplePlatformOverride = isApple;
      server.answers['PUT /health/data-sources/priorities/water'] =
          <String, Object?>{};
      await open(tester);
      expect(find.text('1. ${l10n.healthSourceManual}'), findsOne);
      expect(find.text('2. Garmin Connect'), findsOne);
      expect(find.text('3. Oura'), findsOne);

      await drag(tester);
      expect(find.text('1. Oura'), findsOne);
      expect(find.text('3. Garmin Connect'), findsOne);
      server.answers['GET /health/data-sources/priorities/water'] = orderJson([
        'oura',
        'manual',
        'garmin',
      ], version: 2);
      await tester.tap(find.text(l10n.healthSaveOrder));
      await tester.pumpAndSettle();

      expect(server.writes, ['PUT /health/data-sources/priorities/water']);
      expect(find.text(l10n.healthOrderSaved), findsOne);
      expect(find.text('1. Oura'), findsOne);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('screen readers can move a source', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);

    final row = tester.getSemantics(find.text('3. Oura'));
    final actions = [
      for (final id in row.getSemanticsData().customSemanticsActionIds ?? [])
        CustomSemanticsAction.getAction(id as int)!.label,
    ];

    expect(actions, contains('Move up'));
    semantics.dispose();
  });

  testWidgets('an order that is not saved is not lost by accident', (
    tester,
  ) async {
    await open(tester);
    await drag(tester);

    await tester.tap(find.text(l10n.healthMetricSleep));
    await tester.pumpAndSettle();
    expect(find.text(l10n.healthOrderUnsavedTitle), findsOne);
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(find.text('1. Oura'), findsOne);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.activityDiscard));
    await tester.pumpAndSettle();
    expect(find.byType(HealthSourcesScreen), findsNothing);
  });

  testWidgets('an app gets a name of the user', (tester) async {
    server.answers['PATCH /health/data-sources/oura'] = <String, Object?>{};
    await open(tester);
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(AdaptiveTextFormField), 'My ring');
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();

    expect(server.writes, ['PATCH /health/data-sources/oura']);
    expect(find.text(l10n.healthRenameSource), findsNothing);
  });

  testWidgets('says when there are no sources', (tester) async {
    server.answers['GET /health/data-sources'] = pageJson([]);
    await open(tester);

    expect(find.text(l10n.healthNoRecords), findsOne);
  });

  testWidgets('an order that cannot be read can be tried again', (
    tester,
  ) async {
    await open(tester);
    server.isOffline = true;
    await tester.tap(find.text(l10n.healthMetricSleep));
    await tester.pumpAndSettle();
    expect(find.text(l10n.healthLoadFailedTitle), findsOne);

    server.isOffline = false;
    await tester.tap(find.text(l10n.tryAgain));
    await tester.pumpAndSettle();
    expect(find.text('3. Oura'), findsOne);
  });

  testWidgets('the order stays put while it is saved', (tester) async {
    server.answers['PUT /health/data-sources/priorities/water'] =
        <String, Object?>{};
    await open(tester);
    await drag(tester);
    final gate = server.gate = Completer<void>();
    await tester.tap(find.text(l10n.healthSaveOrder));
    await tester.pump();

    await drag(tester);
    expect(find.text('1. Oura'), findsOne);

    gate.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('reads again after a failure', (tester) async {
    server.failingWith = 500;
    await open(tester);
    expect(find.text(l10n.healthLoadFailedTitle), findsOne);

    server.failingWith = null;
    await tester.tap(find.text(l10n.tryAgain));
    await tester.pumpAndSettle();
    expect(find.text('3. Oura'), findsOne);
  });
}
