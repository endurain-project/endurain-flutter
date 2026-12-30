import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(PlatformUtils.debugResetOverrides);

  Widget control(List<String> labels, {ValueChanged<int>? onChanged}) =>
      AdaptiveApp(
        title: 'Test',
        home: Scaffold(
          body: AdaptiveSegmentedControl<int>(
            labels: labels.asMap(),
            selected: 0,
            onChanged: onChanged ?? (_) {},
          ),
        ),
      );

  for (final isApple in [false, true]) {
    testWidgets('five labels stay on one line on a small phone, '
        '${isApple ? 'cupertino' : 'material'}', (tester) async {
      PlatformUtils.debugIsApplePlatformOverride = isApple;
      tester.view.physicalSize = const Size(320, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      int? chosen;
      await tester.pumpWidget(
        control(const [
          '7 Tage',
          '30 dienų',
          '90 päivää',
          'Shekulli',
          'Visi laikai',
        ], onChanged: (value) => chosen = value),
      );

      final heights = {
        for (final label in ['7 Tage', '30 dienų', '90 päivää'])
          tester.getSize(find.text(label)).height,
      };
      expect(heights, hasLength(1));
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('90 päivää'));
      expect(chosen, 2);
    });
  }

  for (final isApple in [false, true]) {
    testWidgets('labels that do not fit get smaller together, '
        '${isApple ? 'cupertino' : 'material'}', (tester) async {
      PlatformUtils.debugIsApplePlatformOverride = isApple;
      tester.view.physicalSize = const Size(400, 600);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      const labels = ['7 days', '30 days', '90 days', 'Year', 'All'];
      await tester.pumpWidget(control(labels));

      final heights = [
        for (final label in labels) tester.getRect(find.text(label)).height,
      ]..sort();
      // The selected one may be bold, so a little wider.
      expect(heights.last, lessThan(heights.first * 1.15));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('material marks the selected one of two with a check', (
    tester,
  ) async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    await tester.pumpWidget(control(const ['Distance', 'Time']));
    expect(find.byIcon(Icons.check), findsOne);
  });
}
