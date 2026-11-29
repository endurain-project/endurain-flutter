import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/shared/layout/pane_divider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(PlatformUtils.debugResetOverrides);

  Future<Size> dividerSize(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Row(
          children: [
            PaneDivider(),
            Expanded(child: SizedBox()),
          ],
        ),
      ),
    );
    return tester.getSize(find.byType(PaneDivider));
  }

  testWidgets('draws a Material vertical divider', (tester) async {
    PlatformUtils.debugIsApplePlatformOverride = false;

    expect((await dividerSize(tester)).width, 1);
    expect(find.byType(VerticalDivider), findsOneWidget);
  });

  testWidgets('draws a hairline separator on Apple platforms', (tester) async {
    PlatformUtils.debugIsApplePlatformOverride = true;

    expect((await dividerSize(tester)).width, 0.5);
    expect(find.byType(VerticalDivider), findsNothing);
  });
}
