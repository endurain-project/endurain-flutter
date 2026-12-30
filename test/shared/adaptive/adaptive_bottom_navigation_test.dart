import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(() {
    PlatformUtils.debugIsApplePlatformOverride = false;
  });

  tearDown(PlatformUtils.debugResetOverrides);

  testWidgets('AdaptiveBottomNavigation switches material tabs', (
    tester,
  ) async {
    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: AdaptiveBottomNavigation(
          tabs: [
            AdaptiveTab(
              routeName: '/map',
              label: 'Map',
              materialIcon: Icons.map,
              cupertinoIcon: Icons.map,
              builder: (_) => const Center(child: Text('Map page')),
            ),
            AdaptiveTab(
              routeName: '/settings',
              label: 'Settings',
              materialIcon: Icons.settings,
              cupertinoIcon: Icons.settings,
              builder: (_) => const Center(child: Text('Settings page')),
            ),
          ],
        ),
      ),
    );

    expect(find.text('Map page'), findsOneWidget);
    expect(find.text('Settings page'), findsNothing);

    await tester.tap(find.text('Settings'));
    await tester.pump();

    expect(find.text('Map page'), findsNothing);
    expect(find.text('Settings page'), findsOneWidget);
  });

  for (final isApple in [false, true]) {
    testWidgets('AdaptiveBottomNavigation tells a tab when it is hidden, '
        '${isApple ? 'cupertino' : 'material'}', (tester) async {
      PlatformUtils.debugIsApplePlatformOverride = isApple;
      final visible = <String, bool>{};
      AdaptiveTab tab(String label) => AdaptiveTab(
        routeName: '/$label',
        label: label,
        materialIcon: Icons.map,
        cupertinoIcon: Icons.map,
        builder: (_) => Builder(
          builder: (context) {
            visible[label] = TickerMode.valuesOf(context).enabled;
            return const SizedBox();
          },
        ),
      );

      await tester.pumpWidget(
        AdaptiveApp(
          title: 'Test',
          home: AdaptiveBottomNavigation(tabs: [tab('Map'), tab('Settings')]),
        ),
      );
      expect(visible['Map'], isTrue);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(visible, {'Map': false, 'Settings': true});

      await tester.tap(find.text('Map'));
      await tester.pumpAndSettle();
      expect(visible, {'Map': true, 'Settings': false});
    });
  }

  for (final isApple in [false, true]) {
    testWidgets('AdaptiveBottomNavigation builds a tab when it is first '
        'opened and keeps it, ${isApple ? 'cupertino' : 'material'}', (
      tester,
    ) async {
      PlatformUtils.debugIsApplePlatformOverride = isApple;
      final created = <String>[];
      final disposed = <String>[];
      AdaptiveTab tab(String label) => AdaptiveTab(
        routeName: '/$label',
        label: label,
        materialIcon: Icons.map,
        cupertinoIcon: Icons.map,
        builder: (_) => _LifecycleProbe(
          onCreate: () => created.add(label),
          onDispose: () => disposed.add(label),
        ),
      );

      await tester.pumpWidget(
        AdaptiveApp(
          title: 'Test',
          home: AdaptiveBottomNavigation(tabs: [tab('Map'), tab('Settings')]),
        ),
      );
      expect(created, ['Map']);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Map'));
      await tester.pumpAndSettle();
      expect(created, ['Map', 'Settings']);
      expect(disposed, isEmpty);
    });
  }

  // Guards session-dependent tab content (e.g. Settings' guest/signed-in
  // state): a CupertinoTabView's root route keeps the builder it was created
  // with, so new parent state must still reach the visible tab on rebuild.
  testWidgets('AdaptiveBottomNavigation rebuilds cupertino tabs with new '
      'parent state', (tester) async {
    PlatformUtils.debugIsApplePlatformOverride = true;
    final signedIn = ValueNotifier(false);
    addTearDown(signedIn.dispose);

    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: ValueListenableBuilder<bool>(
          valueListenable: signedIn,
          builder: (context, isSignedIn, _) => AdaptiveBottomNavigation(
            tabs: [
              AdaptiveTab(
                routeName: '/settings',
                label: 'Settings',
                materialIcon: Icons.settings,
                cupertinoIcon: Icons.settings,
                builder: (_) =>
                    Center(child: Text(isSignedIn ? 'Signed in' : 'Guest')),
              ),
              AdaptiveTab(
                routeName: '/map',
                label: 'Map',
                materialIcon: Icons.map,
                cupertinoIcon: Icons.map,
                builder: (_) => const Center(child: Text('Map page')),
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Guest'), findsOneWidget);

    signedIn.value = true;
    await tester.pumpAndSettle();

    expect(find.text('Guest'), findsNothing);
    expect(find.text('Signed in'), findsOneWidget);
  });
}

class _LifecycleProbe extends StatefulWidget {
  const _LifecycleProbe({required this.onCreate, required this.onDispose});

  final VoidCallback onCreate;
  final VoidCallback onDispose;

  @override
  State<_LifecycleProbe> createState() => _LifecycleProbeState();
}

class _LifecycleProbeState extends State<_LifecycleProbe> {
  @override
  void initState() {
    super.initState();
    widget.onCreate();
  }

  @override
  void dispose() {
    widget.onDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}
