import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/settings/repositories/crash_reporting_settings_repository.dart';
import 'package:endurain/features/settings/screens/diagnostics_screen.dart';
import 'package:endurain/features/settings/services/crash_reporting_service.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/inert_crash_reporting.dart';

/// Wraps [DiagnosticsScreen] with an injected diagnostics store and an inert
/// crash-reporting service, so these tests render the screen without needing the
/// app's service graph.
Widget _diagnosticsApp(
  DiagnosticsStore diagnostics, {
  CrashReportingService? crashReporting,
}) {
  return AdaptiveApp(
    title: 'Test',
    home: DiagnosticsScreen(
      diagnostics: diagnostics,
      crashReporting: crashReporting ?? inertCrashReportingService(),
    ),
  );
}

void main() {
  final l10n = AppLocalizationsEn();

  testWidgets('DiagnosticsScreen shows empty state', (tester) async {
    await tester.pumpWidget(
      _diagnosticsApp(_FakeDiagnosticsStore(enabled: true)),
    );

    await tester.pumpAndSettle();

    expect(find.text(l10n.diagnosticsTitle), findsOneWidget);
    expect(find.text(l10n.diagnosticsEmpty), findsOneWidget);
  });

  testWidgets('DiagnosticsScreen shows the disabled hint by default', (
    tester,
  ) async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    addTearDown(PlatformUtils.debugResetOverrides);

    await tester.pumpWidget(_diagnosticsApp(_FakeDiagnosticsStore()));

    await tester.pumpAndSettle();

    expect(find.text(l10n.diagnosticsEnable), findsOneWidget);
    expect(find.text(l10n.diagnosticsDisabled), findsOneWidget);
    expect(find.text(l10n.diagnosticsEmpty), findsNothing);
  });

  testWidgets('DiagnosticsScreen enables collection from the toggle', (
    tester,
  ) async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    addTearDown(PlatformUtils.debugResetOverrides);
    final store = _FakeDiagnosticsStore();

    await tester.pumpWidget(_diagnosticsApp(store));

    await tester.pumpAndSettle();
    expect(find.text(l10n.diagnosticsDisabled), findsOneWidget);

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();

    expect(store.isEnabled, isTrue);
    expect(find.text(l10n.diagnosticsDisabled), findsNothing);
    expect(find.text(l10n.diagnosticsEmpty), findsOneWidget);
  });

  testWidgets('DiagnosticsScreen says when a switch could not be saved', (
    tester,
  ) async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    addTearDown(PlatformUtils.debugResetOverrides);
    await tester.pumpWidget(
      _diagnosticsApp(
        _FakeDiagnosticsStore(failSaves: true),
        crashReporting: CrashReportingService(
          reporter: const NoopCrashReporter(),
          settings: CrashReportingSettingsRepository(
            preferences: FakePreferencesStore()..failWrites = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Switch), findsNWidgets(2));

    for (final index in [0, 1]) {
      final toggle = find.byType(Switch).at(index);
      await tester.tap(toggle);
      await tester.pumpAndSettle();

      expect(find.text(l10n.errorSettingSaveFailed), findsOneWidget);
      await tester.tap(find.text(l10n.ok));
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(toggle).value, isFalse);
    }
  });

  testWidgets('DiagnosticsScreen empty state is visible on iOS dark mode', (
    tester,
  ) async {
    _useIosDarkMode(tester);

    await tester.pumpWidget(
      _diagnosticsApp(_FakeDiagnosticsStore(enabled: true)),
    );

    await tester.pumpAndSettle();

    _expectBrightCupertinoText(tester, l10n.diagnosticsEmpty);
  });

  testWidgets('DiagnosticsScreen shows captured report actions', (
    tester,
  ) async {
    final report = DiagnosticsReport.fromPayload({
      'schemaVersion': 1,
      'app': 'Endurain',
      'lastUpdatedAt': '2026-06-01T12:30:00Z',
      'breadcrumbs': [
        {
          'at': '2026-06-01T12:29:00Z',
          'event': DiagnosticsEvents.activityStarted,
          'details': {'activityType': 'walk', 'pointCount': 2},
        },
      ],
      'errors': [
        {
          'at': '2026-06-01T12:30:00Z',
          'source': DiagnosticsSources.flutter,
          'type': 'AppException',
          'code': 'tokenExchangeFailed',
          'status': 403,
          'cause': 'FormatException',
          'stack': 'stack',
        },
      ],
    });

    await tester.pumpWidget(
      _diagnosticsApp(_FakeDiagnosticsStore(report: report, enabled: true)),
    );

    await tester.pumpAndSettle();

    expect(find.text(l10n.diagnosticsSummary), findsOneWidget);
    expect(find.text(l10n.diagnosticsEventsCount(1)), findsOneWidget);
    expect(find.text(l10n.diagnosticsErrorsCount(1)), findsOneWidget);
    expect(
      find.text(l10n.diagnosticsEventTitle(DiagnosticsEvents.activityStarted)),
      findsOneWidget,
    );
    expect(
      find.text(l10n.diagnosticsErrorTitle('AppException')),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        'code: tokenExchangeFailed, status: 403, cause: FormatException',
      ),
      findsOneWidget,
    );
    await _scrollToDiagnosticsActions(tester, l10n);
    expect(find.text(l10n.diagnosticsCopy), findsOneWidget);
    expect(find.text(l10n.diagnosticsClear), findsOneWidget);
    expect(find.textContaining('"breadcrumbs"'), findsOneWidget);
  });

  testWidgets('DiagnosticsScreen confirms when diagnostics are cleared', (
    tester,
  ) async {
    PlatformUtils.debugIsApplePlatformOverride = false;
    addTearDown(PlatformUtils.debugResetOverrides);
    final store = _FakeDiagnosticsStore(
      enabled: true,
      report: DiagnosticsReport.fromPayload({
        'schemaVersion': 1,
        'app': 'Endurain',
        'lastUpdatedAt': '2026-06-01T12:30:00Z',
        'breadcrumbs': [
          {'at': '2026-06-01T12:29:00Z', 'event': DiagnosticsEvents.appStarted},
        ],
        'errors': [],
      }),
    );

    await tester.pumpWidget(_diagnosticsApp(store));
    await tester.pumpAndSettle();

    await _scrollToDiagnosticsActions(tester, l10n);
    await tester.tap(find.text(l10n.diagnosticsClear));
    await tester.pumpAndSettle();

    expect(store.clearReportCallCount, 1);
    expect(find.text(l10n.diagnosticsCleared), findsOneWidget);
  });

  testWidgets(
    'DiagnosticsScreen raw report spans the same width as other sections on '
    'iOS',
    (tester) async {
      PlatformUtils.debugIsApplePlatformOverride = true;
      addTearDown(PlatformUtils.debugResetOverrides);

      final report = DiagnosticsReport.fromPayload({
        'schemaVersion': 1,
        'app': 'Endurain',
        'lastUpdatedAt': '2026-06-01T12:30:00Z',
        'breadcrumbs': [
          {
            'at': '2026-06-01T12:29:00Z',
            'event': DiagnosticsEvents.activityStarted,
          },
        ],
        'errors': [],
      });

      await tester.pumpWidget(
        _diagnosticsApp(_FakeDiagnosticsStore(report: report, enabled: true)),
      );

      await tester.pumpAndSettle();

      // A full-width list tile is the reference width for a section's content.
      final copyTileWidth = tester
          .getRect(
            find.ancestor(
              of: find.text(l10n.diagnosticsCopy),
              matching: find.byType(CupertinoListTile),
            ),
          )
          .width;
      final rawReportWidth = tester.getRect(find.byType(SelectableText)).width;

      // The raw report must fill its section like the tiles, not shrink to
      // wrap its monospace text.
      expect(rawReportWidth, greaterThanOrEqualTo(copyTileWidth - 0.5));
    },
  );
}

Future<void> _scrollToDiagnosticsActions(
  WidgetTester tester,
  AppLocalizationsEn l10n,
) async {
  await tester.scrollUntilVisible(
    find.text(l10n.diagnosticsActions),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void _useIosDarkMode(WidgetTester tester) {
  PlatformUtils.debugIsApplePlatformOverride = true;
  tester.binding.platformDispatcher.platformBrightnessTestValue =
      Brightness.dark;
  addTearDown(() {
    PlatformUtils.debugResetOverrides();
    tester.binding.platformDispatcher.clearPlatformBrightnessTestValue();
  });
}

void _expectBrightCupertinoText(WidgetTester tester, String text) {
  final finder = find.text(text);
  final textWidget = tester.widget<Text>(finder);
  final color = textWidget.style?.color;

  expect(color, isNotNull);
  final resolvedColor = CupertinoDynamicColor.resolve(
    color!,
    tester.element(finder),
  );
  expect(resolvedColor.computeLuminance(), greaterThan(0.5));
}

class _FakeDiagnosticsStore implements DiagnosticsStore {
  _FakeDiagnosticsStore({
    this.report,
    this._enabled = false,
    this.failSaves = false,
  });

  final bool failSaves;

  final DiagnosticsReport? report;
  bool _enabled;
  int clearReportCallCount = 0;

  @override
  bool get isEnabled => _enabled;

  @override
  Future<void> setEnabled(bool enabled) async {
    if (failSaves) {
      throw const AppException(AppErrorCode.settingSaveFailed);
    }
    _enabled = enabled;
  }

  @override
  Future<void> clearReport() async {
    clearReportCallCount++;
  }

  @override
  Future<void> initialize() async {}

  @override
  Future<DiagnosticsReport?> readReport() async => report;

  @override
  Future<String?> readReportText() async => report?.rawText;

  @override
  Future<void> flush() async {}

  @override
  void recordBreadcrumbSync(
    String event, {
    Map<String, Object?> details = const {},
  }) {}

  @override
  void recordErrorSync(
    Object error,
    StackTrace stackTrace, {
    String source = DiagnosticsSources.uncaught,
  }) {}

  @override
  void recordFlutterErrorSync(FlutterErrorDetails details) {}
}
