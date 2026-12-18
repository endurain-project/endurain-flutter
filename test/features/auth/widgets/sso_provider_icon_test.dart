import 'package:endurain/core/models/identity_provider.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/auth/widgets/sso_provider_icon.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/widget_test_app.dart';

void main() {
  Future<void> pump(WidgetTester tester, {String? icon, Uri? uploaded}) {
    return tester.pumpWidget(
      TestMaterialApp(
        child: SsoProviderIcon(
          provider: IdentityProvider(
            id: '1',
            slug: 'provider',
            name: 'Provider',
            icon: icon,
          ),
          uploadedIconUrl: uploaded,
        ),
      ),
    );
  }

  setUp(() => PlatformUtils.debugIsApplePlatformOverride = false);
  tearDown(PlatformUtils.debugResetOverrides);

  group('SsoProviderIcon', () {
    testWidgets('shows the bundled logo its key names', (tester) async {
      await pump(tester, icon: 'Keycloak');

      expect(find.byType(SvgPicture), findsOneWidget);
    });

    testWidgets('shows a person without a logo or upload', (tester) async {
      await pump(tester, icon: 'unknown');

      expect(find.byIcon(Icons.person_outline), findsOneWidget);
    });

    testWidgets('falls back to a person when the upload cannot load', (
      tester,
    ) async {
      // Test HTTP requests are all refused.
      await pump(tester, uploaded: Uri.parse('https://example.test/icon'));
      await tester.pumpAndSettle();

      expect(find.byType(Image), findsOneWidget);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
    });
  });
}
