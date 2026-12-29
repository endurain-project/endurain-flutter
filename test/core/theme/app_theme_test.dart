import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/theme/app_theme.dart';
import 'package:endurain/core/theme/app_theme_tokens.dart';
import 'package:endurain/core/theme/brand_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/contrast.dart';

void main() {
  group('AppTheme Material', () {
    test('light theme uses accessible dark teal as primary', () {
      final theme = AppTheme.lightTheme;

      expect(theme.colorScheme.primary, AppThemeTokens.brandMid);
      expect(theme.colorScheme.onPrimary, Colors.white);
      expect(theme.colorScheme.surface, AppThemeTokens.lightBackground);
      expect(theme.colorScheme.error, AppThemeTokens.activityRunningText);
    });

    test('dark theme uses the readable teal foreground as primary', () {
      final theme = AppTheme.darkTheme;

      expect(theme.colorScheme.primary, AppThemeTokens.brandDarkForeground);
      expect(theme.colorScheme.surface, AppThemeTokens.darkBackground);
    });

    test('attaches the matching BrandColors extension per brightness', () {
      expect(AppTheme.lightTheme.extension<BrandColors>(), BrandColors.light);
      expect(AppTheme.darkTheme.extension<BrandColors>(), BrandColors.dark);
    });

    test('cards are flat with a hairline border (no elevation/shadow)', () {
      final card = AppTheme.lightTheme.cardTheme;

      expect(card.elevation, 0);
      expect(card.surfaceTintColor, Colors.transparent);
      final shape = card.shape! as RoundedRectangleBorder;
      expect(shape.side.color, AppThemeTokens.hairlineLight);
    });

    test('transient surfaces use the card color, not seed-derived tones', () {
      expect(
        AppTheme.lightTheme.colorScheme.surfaceContainerHigh,
        AppThemeTokens.lightCard,
      );
      expect(
        AppTheme.darkTheme.colorScheme.surfaceContainerHigh,
        AppThemeTokens.darkCard,
      );
    });

    test('cards stay flat but dialogs keep subtle elevation', () {
      expect(AppTheme.lightTheme.cardTheme.elevation, 0);
      expect(
        AppTheme.lightTheme.dialogTheme.elevation,
        UIConstants.elevationTransient,
      );
    });

    test('app bar is flat with no surface tint', () {
      final appBar = AppTheme.lightTheme.appBarTheme;

      expect(appBar.elevation, 0);
      expect(appBar.scrolledUnderElevation, 0);
      expect(appBar.surfaceTintColor, Colors.transparent);
    });

    test('typography uses only regular and medium weights', () {
      final text = AppTheme.lightTheme.textTheme;

      expect(text.headlineSmall?.fontWeight, FontWeight.w500);
      expect(text.titleSmall?.fontWeight, FontWeight.w500);
      expect(text.bodyMedium?.fontWeight, FontWeight.w400);
      expect(text.labelSmall?.fontWeight, FontWeight.w500);
    });
  });

  group('AppTheme Cupertino', () {
    test('light theme uses accessible dark teal as primary', () {
      expect(
        AppTheme.cupertinoLightTheme.primaryColor,
        AppThemeTokens.brandMid,
      );
    });

    test('dark theme uses the readable teal foreground as primary', () {
      expect(
        AppTheme.cupertinoDarkTheme.primaryColor,
        AppThemeTokens.brandDarkForeground,
      );
    });

    test('content on a primary button is readable in both themes', () {
      for (final theme in [
        AppTheme.cupertinoLightTheme,
        AppTheme.cupertinoDarkTheme,
      ]) {
        expect(
          contrastRatio(theme.primaryContrastingColor, theme.primaryColor),
          greaterThanOrEqualTo(minTextContrast),
          reason: '${theme.brightness}',
        );
      }
    });

    testWidgets('animate a title into the back button of the next screen', (
      tester,
    ) async {
      await tester.pumpWidget(
        CupertinoApp(
          theme: AppTheme.cupertinoLightTheme,
          home: const CupertinoPageScaffold(
            navigationBar: CupertinoNavigationBar(middle: Text('Settings')),
            child: SizedBox.shrink(),
          ),
        ),
      );
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));

      unawaited(
        navigator.push(
          CupertinoPageRoute<void>(
            title: 'Server',
            builder: (_) => const CupertinoPageScaffold(
              navigationBar: CupertinoNavigationBar(
                previousPageTitle: 'Settings',
              ),
              child: SizedBox.shrink(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Server'), findsOneWidget);
    });

    test('text roles match the shared sizes and weights', () {
      final text = AppTheme.cupertinoLightTheme.textTheme;

      expect(text.textStyle.fontSize, AppThemeTokens.fontSizeBody);
      expect(text.navTitleTextStyle.fontWeight, FontWeight.w500);
      expect(
        text.navLargeTitleTextStyle.fontSize,
        AppThemeTokens.fontSizePageTitle,
      );
    });
  });
}
