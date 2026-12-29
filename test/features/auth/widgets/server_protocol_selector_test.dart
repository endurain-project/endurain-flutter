import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/auth/widgets/server_protocol_selector.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(PlatformUtils.debugResetOverrides);

  testWidgets('shows both protocols in full on iPhone with large text', (
    tester,
  ) async {
    PlatformUtils.debugIsApplePlatformOverride = true;
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: AdaptiveScaffold(
          body: ServerProtocolSelector(
            label: 'Protocol',
            value: 'https',
            onChanged: (_) {},
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    for (final protocol in ['HTTPS', 'HTTP']) {
      final text = tester.renderObject<RenderParagraph>(find.text(protocol));
      expect(
        text.size.width,
        greaterThanOrEqualTo(text.getMaxIntrinsicWidth(double.infinity)),
        reason: protocol,
      );
    }
  });
}
