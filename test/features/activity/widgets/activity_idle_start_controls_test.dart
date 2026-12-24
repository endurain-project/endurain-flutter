import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/favorite_activity_types.dart';
import 'package:endurain/features/activity/widgets/activity_idle_start_controls.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/contrast.dart';

void main() {
  tearDown(PlatformUtils.debugResetOverrides);

  for (final brightness in Brightness.values) {
    testWidgets('the start icon stands out on Apple platforms in $brightness', (
      tester,
    ) async {
      PlatformUtils.debugIsApplePlatformOverride = true;
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      await tester.pumpWidget(
        AdaptiveApp(
          title: 'Test',
          home: Center(
            child: ActivityIdleStartControls(
              selectedActivityType: ActivityType.run,
              readFavoriteActivityTypes: () =>
                  FavoriteActivityTypes.defaults.types,
              onActivityTypeChanged: (_) {},
              onStart: () {},
            ),
          ),
        ),
      );

      expect(
        iconContrastOnPrimary(tester, CupertinoIcons.play_arrow),
        greaterThanOrEqualTo(minIconContrast),
      );
    });
  }
}
