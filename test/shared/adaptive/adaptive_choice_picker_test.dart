import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/shared/adaptive/adaptive_choice_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(PlatformUtils.debugResetOverrides);
  tearDown(PlatformUtils.debugResetOverrides);

  late Future<String?> result;

  Future<void> open(WidgetTester tester, {String? selected = 'b'}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () {
              result = showAdaptiveChoicePicker<String>(
                context: context,
                title: 'Pick one',
                cancelLabel: 'Dismiss',
                selected: selected,
                choices: const [
                  AdaptiveChoice(value: 'a', label: 'Alpha'),
                  AdaptiveChoice(value: 'b', label: 'Beta'),
                ],
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  group('Material', () {
    setUp(() => PlatformUtils.debugIsApplePlatformOverride = false);

    testWidgets('shows a dialog and returns the tapped value', (tester) async {
      await open(tester);

      expect(find.byType(SimpleDialog), findsOneWidget);
      expect(find.text('Pick one'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);

      await tester.tap(find.text('Alpha'));
      await tester.pumpAndSettle();

      expect(await result, 'a');
    });

    testWidgets('marks nothing when no entry is selected', (tester) async {
      await open(tester, selected: null);

      expect(find.byIcon(Icons.check), findsNothing);
    });

    testWidgets('returns null when dismissed', (tester) async {
      await open(tester);

      await tester.tapAt(const Offset(2, 2));
      await tester.pumpAndSettle();

      expect(await result, isNull);
    });
  });

  group('Cupertino', () {
    setUp(() => PlatformUtils.debugIsApplePlatformOverride = true);

    testWidgets('shows an action sheet and returns the tapped value', (
      tester,
    ) async {
      await open(tester);

      expect(find.byType(CupertinoActionSheet), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.check_mark), findsOneWidget);

      await tester.tap(find.text('Beta'));
      await tester.pumpAndSettle();

      expect(await result, 'b');
    });

    testWidgets('cancel resolves to null', (tester) async {
      await open(tester);

      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();

      expect(await result, isNull);
    });
  });

  for (final isApple in [false, true]) {
    testWidgets('tells screen readers which entry is chosen '
        '(${isApple ? 'iPhone' : 'Android'})', (tester) async {
      PlatformUtils.debugIsApplePlatformOverride = isApple;
      final handle = tester.ensureSemantics();
      await open(tester);

      for (final (label, isSelected) in [('Alpha', false), ('Beta', true)]) {
        expect(
          tester.getSemantics(find.text(label)),
          isSemantics(
            label: label,
            isSelected: isSelected,
            hasSelectedState: true,
            hasTapAction: true,
          ),
        );
      }
      handle.dispose();
    });
  }

  group('sections', () {
    Future<void> openSectioned(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () {
                result = showAdaptiveChoicePicker<String>(
                  context: context,
                  title: 'Pick one',
                  cancelLabel: 'Dismiss',
                  selected: 'b',
                  choices: const [
                    AdaptiveChoice(
                      value: 'a',
                      label: 'Alpha',
                      sectionTitle: 'First',
                    ),
                    AdaptiveChoice(
                      value: 'b',
                      label: 'Beta',
                      sectionTitle: 'First',
                    ),
                    AdaptiveChoice(
                      value: 'c',
                      label: 'Gamma',
                      sectionTitle: 'Second',
                    ),
                  ],
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
    }

    for (final apple in [false, true]) {
      testWidgets('lists one titled section per group (apple: $apple)', (
        tester,
      ) async {
        PlatformUtils.debugIsApplePlatformOverride = apple;
        await openSectioned(tester);

        expect(find.text('First'), findsOneWidget);
        expect(find.text('Second'), findsOneWidget);
        expect(find.byType(SimpleDialog), findsNothing);
        expect(find.byType(CupertinoActionSheet), findsNothing);
        expect(
          find.byIcon(apple ? CupertinoIcons.check_mark : Icons.check),
          findsOneWidget,
        );

        await tester.tap(find.text('Gamma'));
        await tester.pumpAndSettle();

        expect(await result, 'c');
      });
    }

    testWidgets('keeps the Apple sheet clear of a landscape side inset', (
      tester,
    ) async {
      PlatformUtils.debugIsApplePlatformOverride = true;
      const inset = 40.0;
      tester.view.padding = FakeViewPadding(
        left: inset * tester.view.devicePixelRatio,
        right: inset * tester.view.devicePixelRatio,
      );
      addTearDown(tester.view.reset);
      await openSectioned(tester);

      final width =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      expect(
        tester.getRect(find.text('Pick one')).left,
        greaterThanOrEqualTo(inset),
      );
      expect(
        tester.getRect(find.text('Dismiss')).right,
        lessThanOrEqualTo(width - inset),
      );
    });

    testWidgets('the cancel button of the Apple sheet resolves to null', (
      tester,
    ) async {
      PlatformUtils.debugIsApplePlatformOverride = true;
      await openSectioned(tester);

      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();

      expect(await result, isNull);
    });
  });
}
