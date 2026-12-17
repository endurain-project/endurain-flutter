import 'package:endurain/app/widgets/app_bottom_nav.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/widget_test_app.dart';

void main() {
  final l10n = AppLocalizationsEn();

  setUp(() => PlatformUtils.debugIsApplePlatformOverride = false);
  tearDown(PlatformUtils.debugResetOverrides);

  testWidgets('the first tab is Record, with the record icon', (tester) async {
    await tester.pumpWidget(
      TestMaterialApp(
        child: AppBottomNav(
          mapTab: (_) => const Text('recording screen'),
          settingsTab: (_) => const Text('settings screen'),
        ),
      ),
    );

    expect(find.text(l10n.recordTab), findsOneWidget);
    expect(find.text(l10n.settingsTab), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
    expect(find.text('recording screen'), findsOneWidget);
  });
}
