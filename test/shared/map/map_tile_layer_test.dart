import 'package:endurain/core/constants/map_constants.dart';
import 'package:endurain/shared/map/map_tile_layer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_url_launcher_service.dart';

void main() {
  group('resolveTileAttribution', () {
    test('credits OpenStreetMap for the default source', () {
      expect(
        resolveTileAttribution(
          tileServerUrl: MapConstants.defaultTileServerUrl,
        ),
        MapAttributionConstants.openStreetMapText,
      );
    });

    test('prefers the configured attribution for a custom source', () {
      expect(
        resolveTileAttribution(
          tileServerUrl: 'https://tiles.example/{z}/{x}/{y}.png',
          attribution: ' Example Maps ',
        ),
        'Example Maps',
      );
    });

    test('falls back to the host for a custom source without attribution', () {
      expect(
        resolveTileAttribution(
          tileServerUrl: 'https://{s}.tiles.example/{z}/{x}/{y}.png',
        ),
        '© {s}.tiles.example'.replaceAll(RegExp(r'[{}]'), ''),
      );
    });
  });

  Future<void> pumpMap(
    WidgetTester tester, {
    required String url,
    String? attribution,
    required FakeUrlLauncherService launcher,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FlutterMap(
            options: const MapOptions(
              initialCenter: LatLng(0, 0),
              initialZoom: 3,
            ),
            children: buildMapTileLayers(
              tileServerUrl: url,
              attribution: attribution,
              urlLauncher: launcher,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('OSM source renders a tile layer and a tappable credit', (
    tester,
  ) async {
    final launcher = FakeUrlLauncherService(launched: true);
    await pumpMap(
      tester,
      url: MapConstants.defaultTileServerUrl,
      launcher: launcher,
    );

    expect(find.byType(TileLayer), findsOneWidget);
    expect(find.byKey(const ValueKey('mapTileCredit')), findsOneWidget);
    // The link keeps the 48 dp tap target, not the map's height.
    expect(
      tester.getSize(find.byType(TextButton)).height,
      kMinInteractiveDimension,
    );

    await tester.tap(find.text(MapAttributionConstants.openStreetMapText));
    await tester.pump();

    expect(launcher.launchedUris, [
      MapAttributionConstants.openStreetMapCopyright,
    ]);
  });

  testWidgets('credit is a compact chip flush in the bottom-left corner', (
    tester,
  ) async {
    for (final attribution in [null, 'Example Maps']) {
      await pumpMap(
        tester,
        url: attribution == null
            ? MapConstants.defaultTileServerUrl
            : 'https://tiles.example/{z}/{x}/{y}.png',
        attribution: attribution,
        launcher: FakeUrlLauncherService(launched: true),
      );

      final map = tester.getRect(find.byType(FlutterMap));
      final strip = find.byKey(const ValueKey('mapTileCredit'));
      expect(
        find.descendant(of: strip, matching: find.byType(ColoredBox)),
        findsNothing,
      );
      final chip = tester.getRect(
        find.byKey(const ValueKey('mapTileCreditChip')),
      );
      expect(chip.bottomLeft, map.bottomLeft);
      expect(chip.height, MapAttributionConstants.chipHeight);
    }
  });

  testWidgets('chip keeps its height with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpMap(
      tester,
      url: 'https://tiles.example/{z}/{x}/{y}.png',
      attribution: 'Example Maps',
      launcher: FakeUrlLauncherService(launched: true),
    );

    expect(
      tester.getSize(find.byKey(const ValueKey('mapTileCreditChip'))).height,
      MapAttributionConstants.chipHeight,
    );
  });

  testWidgets('OSM credit link opens from the keyboard', (tester) async {
    final launcher = FakeUrlLauncherService(launched: true);
    await pumpMap(
      tester,
      url: MapConstants.defaultTileServerUrl,
      launcher: launcher,
    );

    final link = find.text(MapAttributionConstants.openStreetMapText);
    for (var i = 0; i < 5 && !_hasFocus(tester, link); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(_hasFocus(tester, link), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(launcher.launchedUris, [
      MapAttributionConstants.openStreetMapCopyright,
    ]);
  });

  testWidgets('custom source shows its own attribution without a link', (
    tester,
  ) async {
    final launcher = FakeUrlLauncherService(launched: true);
    await pumpMap(
      tester,
      url: 'https://tiles.example/{z}/{x}/{y}.png',
      attribution: 'Example Maps',
      launcher: launcher,
    );

    expect(find.text('Example Maps'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.text('Example Maps'),
        matching: find.byType(InkWell),
      ),
      findsNothing,
    );
    await tester.tap(find.text('Example Maps'));
    await tester.pump();

    expect(launcher.launchedUris, isEmpty);
  });
}

bool _hasFocus(WidgetTester tester, Finder finder) =>
    Focus.of(tester.element(finder)).hasPrimaryFocus;
