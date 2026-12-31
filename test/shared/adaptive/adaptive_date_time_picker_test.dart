import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(PlatformUtils.debugResetOverrides);

  final first = DateTime(2026, 12);
  final last = DateTime(2026, 12, 29, 9, 41);

  /// Opens a picker with [open] and gives what it resolves to.
  Future<List<Object?>> show(
    WidgetTester tester,
    Future<Object?> Function(BuildContext context) open, {
    required bool isApple,
  }) async {
    PlatformUtils.debugIsApplePlatformOverride = isApple;
    final results = <Object?>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => results.add(await open(context)),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return results;
  }

  Future<DateTime?> day(BuildContext context) => showAdaptiveDatePicker(
    context: context,
    title: 'Day',
    initial: DateTime(2027),
    first: first,
    last: last,
    cancelLabel: 'No',
    confirmLabel: 'Yes',
  );

  Future<DateTime?> dayAndTime(BuildContext context) =>
      showAdaptiveDateTimePicker(
        context: context,
        title: 'When',
        initial: DateTime(2026, 12, 29, 9, 30),
        first: first,
        last: last,
        cancelLabel: 'No',
        confirmLabel: 'Yes',
      );

  Future<TimeOfDay?> time(BuildContext context) => showAdaptiveTimePicker(
    context: context,
    title: 'Time',
    initial: const TimeOfDay(hour: 23, minute: 5),
    cancelLabel: 'No',
    confirmLabel: 'Yes',
  );

  for (final isApple in [false, true]) {
    final platform = isApple ? 'cupertino' : 'material';

    testWidgets(
      'a day starts at midnight, within the days allowed, $platform',
      (tester) async {
        final results = await show(tester, day, isApple: isApple);
        await tester.tap(find.text('Yes'));
        await tester.pumpAndSettle();

        expect(results, [DateTime(2026, 12, 29)]);
      },
    );

    testWidgets('a time of day, $platform', (tester) async {
      final results = await show(tester, time, isApple: isApple);
      await tester.tap(find.text('Yes'));
      await tester.pumpAndSettle();

      expect(results, [const TimeOfDay(hour: 23, minute: 5)]);
    });

    testWidgets('closing picks nothing, $platform', (tester) async {
      final results = await show(tester, dayAndTime, isApple: isApple);
      await tester.tap(find.text('No'));
      await tester.pumpAndSettle();

      expect(results, [null]);
    });
  }

  testWidgets('material asks for the day and then the time', (tester) async {
    final results = await show(tester, dayAndTime, isApple: false);
    await tester.tap(find.text('28'));
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
    expect(results, isEmpty);
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();

    expect(results, [DateTime(2026, 12, 28, 9, 30)]);
  });

  testWidgets('a time past the last one becomes the last one', (tester) async {
    final results = await show(tester, dayAndTime, isApple: false);
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PM'));
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();

    expect(results, [last]);
  });

  testWidgets('material keeps the seconds of what was not changed', (
    tester,
  ) async {
    final initial = DateTime(2026, 12, 28, 9, 30, 12);
    final results = await show(
      tester,
      (context) => showAdaptiveDateTimePicker(
        context: context,
        title: 'When',
        initial: initial,
        first: first,
        last: last,
        cancelLabel: 'No',
        confirmLabel: 'Yes',
      ),
      isApple: false,
    );
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('Yes'));
      await tester.pumpAndSettle();
    }

    expect(results, [initial]);
  });

  testWidgets('cupertino has the day and the time on one sheet', (
    tester,
  ) async {
    final results = await show(tester, dayAndTime, isApple: true);
    expect(find.byType(CupertinoDatePicker), findsOne);
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();

    expect(results, [DateTime(2026, 12, 29, 9, 30)]);
  });
}
