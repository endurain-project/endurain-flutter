import 'package:endurain/core/services/platform/url_launcher_service.dart';
import 'package:endurain/features/activity/controllers/local_activity_history_controller.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/gpx_route.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/screens/activity_details_screen.dart';
import 'package:endurain/features/activity/services/activity_upload_service.dart';
import 'package:endurain/features/activity/widgets/activity_route_map.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

import '../../../helpers/device_locale.dart';
import '../../../helpers/fake_share_service.dart';

final _l10n = AppLocalizationsEn();

final _baseRecord = LocalActivityRecord(
  id: 'rec-1',
  activityType: ActivityType.run,
  startedAt: DateTime.utc(2024, 1, 1, 8),
  endedAt: DateTime.utc(2024, 1, 1, 9),
  elapsedDurationSeconds: 3661,
  distanceMeters: 5000.0,
  averageSpeedMetersPerSecond: 2.5,
  pointCount: 200,
  activityFileName: 'rec-1.gpx',
  uploadStatus: LocalActivityUploadStatus.pending,
  createdAt: DateTime.utc(2024, 1, 1),
  updatedAt: DateTime.utc(2024, 1, 1),
);

// ---------------------------------------------------------------------------
// Phase 14 — loading and missing states
// ---------------------------------------------------------------------------

void main() {
  // Unit rendering follows the device region, and the test harness
  // reports en-US (imperial) by default. Pin a metric region so these
  // metric assertions are explicit rather than harness-dependent.
  setUp(() => useDeviceLocale(metricDeviceLocale));

  group('ActivityDetailsScreen – Phase 14: loading/missing states', () {
    testWidgets('loading state shows AdaptiveLoadingIndicator', (tester) async {
      final controller = _LoadingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        AdaptiveApp(
          title: 'Test',
          home: ActivityDetailsScreen(
            urlLauncher: const UrlLauncherService(),
            recordId: 'rec-1',
            controller: controller,
          ),
        ),
      );

      await tester.pump();

      expect(find.byType(AdaptiveLoadingIndicator), findsOneWidget);
      expect(find.text(_l10n.activityHistoryDetailsMissing), findsNothing);
    });

    testWidgets('missing record shows activityHistoryDetailsMissing', (
      tester,
    ) async {
      final controller = _MissingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        AdaptiveApp(
          title: 'Test',
          home: ActivityDetailsScreen(
            urlLauncher: const UrlLauncherService(),
            recordId: 'rec-1',
            controller: controller,
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text(_l10n.activityHistoryDetailsMissing), findsOneWidget);
      expect(find.byType(AdaptiveLoadingIndicator), findsNothing);
    });
  });

  // -------------------------------------------------------------------------
  // Phase 15 — summary section
  // -------------------------------------------------------------------------

  group('ActivityDetailsScreen – Phase 15: summary section', () {
    testWidgets('shows activity type label', (tester) async {
      final controller = _LoadedController(record: _baseRecord);
      addTearDown(controller.dispose);

      await _pumpDetails(tester, controller);

      expect(find.text(_l10n.activityTypeRun), findsOneWidget);
    });

    testWidgets('shows formatted duration', (tester) async {
      final controller = _LoadedController(record: _baseRecord);
      addTearDown(controller.dispose);

      await _pumpDetails(tester, controller);

      // 3661 seconds → 1:01:01
      expect(find.text('1:01:01'), findsOneWidget);
      expect(find.text(_l10n.activityStatElapsedTime), findsNothing);
    });

    testWidgets('shows the moving time, the elapsed time and the pace', (
      tester,
    ) async {
      final controller = _LoadedController(
        record: _baseRecord.copyWith(movingDurationSeconds: 2000.9),
      );
      addTearDown(controller.dispose);

      await _pumpDetails(tester, controller);

      expect(find.text('33:20'), findsOneWidget);
      expect(find.text(_l10n.activityStatElapsedTime), findsOneWidget);
      expect(find.text('1:01:01'), findsOneWidget);
      expect(find.text(_l10n.activityStatPace), findsOneWidget);
      expect(find.text('6:40 min/km'), findsOneWidget);
      expect(find.text(_l10n.activityHistoryAverageSpeed), findsNothing);
    });

    testWidgets('shows the average speed of a run without a moving time', (
      tester,
    ) async {
      final controller = _LoadedController(record: _baseRecord);
      addTearDown(controller.dispose);

      await _pumpDetails(tester, controller);

      expect(find.text(_l10n.activityHistoryAverageSpeed), findsOneWidget);
      expect(find.text('9.0 km/h'), findsOneWidget);
      expect(find.text(_l10n.activityStatPace), findsNothing);
    });

    testWidgets('shows point count', (tester) async {
      final controller = _LoadedController(record: _baseRecord);
      addTearDown(controller.dispose);

      await _pumpDetails(tester, controller);

      expect(find.text('200'), findsOneWidget);
    });

    testWidgets('shows upload status pending', (tester) async {
      final controller = _LoadedController(record: _baseRecord);
      addTearDown(controller.dispose);

      await _pumpDetails(tester, controller);

      expect(find.text(_l10n.activityUploadStatusPending), findsOneWidget);
    });

    testWidgets('shows upload status uploaded', (tester) async {
      final record = LocalActivityRecord(
        id: _baseRecord.id,
        activityType: _baseRecord.activityType,
        startedAt: _baseRecord.startedAt,
        endedAt: _baseRecord.endedAt,
        elapsedDurationSeconds: _baseRecord.elapsedDurationSeconds,
        distanceMeters: _baseRecord.distanceMeters,
        pointCount: _baseRecord.pointCount,
        activityFileName: _baseRecord.activityFileName,
        uploadStatus: LocalActivityUploadStatus.uploaded,
        createdAt: _baseRecord.createdAt,
        updatedAt: _baseRecord.updatedAt,
      );
      final controller = _LoadedController(record: record);
      addTearDown(controller.dispose);

      await _pumpDetails(tester, controller);

      expect(find.text(_l10n.activityUploadStatusUploaded), findsOneWidget);
    });

    testWidgets('shows the file available when hasActivityFile is true', (
      tester,
    ) async {
      final controller = _LoadedController(
        record: _baseRecord,
        hasActivityFileValue: true,
      );
      addTearDown(controller.dispose);

      await _pumpDetails(tester, controller);

      expect(find.text(_l10n.activityHistoryFileAvailable), findsOneWidget);
    });

    testWidgets('shows the file missing when hasActivityFile is false', (
      tester,
    ) async {
      final controller = _LoadedController(record: _baseRecord);
      addTearDown(controller.dispose);

      await _pumpDetails(tester, controller);

      expect(find.text(_l10n.activityHistoryFileMissing), findsOneWidget);
    });

    testWidgets('looks for the file once each time the record is read', (
      tester,
    ) async {
      final controller = _FileCheckController(record: _baseRecord);
      addTearDown(controller.dispose);
      await _pumpDetails(tester, controller);
      expect(controller.fileChecks, 1);

      controller.notifyListeners();
      await tester.pumpAndSettle();
      expect(controller.fileChecks, 1);

      // Read again after its file was deleted, with nothing else changed.
      controller
        ..hasFile = false
        ..current = _baseRecord.copyWith()
        ..notifyListeners();
      await tester.pumpAndSettle();

      expect(controller.fileChecks, 2);
      expect(find.text(_l10n.activityHistoryFileMissing), findsOneWidget);
      expect(find.text(_l10n.activityExportFile), findsNothing);
    });

    testWidgets('shows max speed and elevation gain when present', (
      tester,
    ) async {
      final controller = _LoadedController(
        record: _baseRecord.copyWith(
          maxSpeedMetersPerSecond: 5.0,
          elevationGainMeters: 123.0,
        ),
      );
      addTearDown(controller.dispose);

      await _pumpDetails(tester, controller);

      expect(find.text(_l10n.activityStatMaxSpeed), findsOneWidget);
      expect(find.text('18.0 km/h'), findsOneWidget);
      expect(find.text(_l10n.activityStatElevationGain), findsOneWidget);
      expect(find.text('123 m'), findsOneWidget);
    });

    testWidgets('hides max speed and elevation gain when absent', (
      tester,
    ) async {
      final controller = _LoadedController(record: _baseRecord);
      addTearDown(controller.dispose);

      await _pumpDetails(tester, controller);

      expect(find.text(_l10n.activityStatMaxSpeed), findsNothing);
      expect(find.text(_l10n.activityStatElevationGain), findsNothing);
    });
  });

  // -------------------------------------------------------------------------
  // Phase 16 — action section
  // -------------------------------------------------------------------------

  Future<void> scrollToActionsSection(WidgetTester tester) async {
    final actionsHeader = find.text(_l10n.activityHistoryActions);
    await tester.scrollUntilVisible(
      actionsHeader,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  group('ActivityDetailsScreen – Phase 16: actions section', () {
    testWidgets('retry and delete actions shown for pending upload', (
      tester,
    ) async {
      final controller = _LoadedController(record: _baseRecord);
      addTearDown(controller.dispose);

      await _pumpDetails(tester, controller);
      await scrollToActionsSection(tester);

      expect(find.text(_l10n.activityRetryUpload), findsOneWidget);
      expect(find.text(_l10n.activityDeleteLocal), findsOneWidget);
    });

    testWidgets('retry action hidden for uploaded record', (tester) async {
      final record = LocalActivityRecord(
        id: _baseRecord.id,
        activityType: _baseRecord.activityType,
        startedAt: _baseRecord.startedAt,
        endedAt: _baseRecord.endedAt,
        elapsedDurationSeconds: _baseRecord.elapsedDurationSeconds,
        distanceMeters: _baseRecord.distanceMeters,
        pointCount: _baseRecord.pointCount,
        activityFileName: _baseRecord.activityFileName,
        uploadStatus: LocalActivityUploadStatus.uploaded,
        createdAt: _baseRecord.createdAt,
        updatedAt: _baseRecord.updatedAt,
      );
      final controller = _LoadedController(record: record);
      addTearDown(controller.dispose);

      await _pumpDetails(tester, controller);
      await scrollToActionsSection(tester);

      expect(find.text(_l10n.activityRetryUpload), findsNothing);
      expect(find.text(_l10n.activityDeleteLocal), findsOneWidget);
    });

    testWidgets(
      'busy state shows loading indicator in actions and hides buttons',
      (tester) async {
        final controller = _LoadedController(record: _baseRecord, busy: true);
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          AdaptiveApp(
            title: 'Test',
            home: ActivityDetailsScreen(
              urlLauncher: const UrlLauncherService(),
              recordId: _baseRecord.id,
              controller: controller,
            ),
          ),
        );
        // Pump a few frames — avoid pumpAndSettle due to continuous animation.
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await scrollToActionsSection(tester);

        expect(find.text(_l10n.activityRetryUpload), findsNothing);
        expect(find.text(_l10n.activityDeleteLocal), findsNothing);
        expect(find.byType(AdaptiveLoadingIndicator), findsOneWidget);
      },
    );

    testWidgets('share tile visible when hasActivityFile is true', (
      tester,
    ) async {
      final controller = _LoadedController(
        record: _baseRecord,
        hasActivityFileValue: true,
      );
      addTearDown(controller.dispose);

      await _pumpDetails(tester, controller);
      await scrollToActionsSection(tester);

      expect(find.text(_l10n.activityExportFile), findsOneWidget);
    });

    testWidgets('share tile hidden when hasActivityFile is false', (
      tester,
    ) async {
      final controller = _LoadedController(
        record: _baseRecord,
        hasActivityFileValue: false,
      );
      addTearDown(controller.dispose);

      await _pumpDetails(tester, controller);
      await scrollToActionsSection(tester);

      expect(find.text(_l10n.activityExportFile), findsNothing);
    });
  });

  // -------------------------------------------------------------------------
  // Phase 17 — route preview map
  // -------------------------------------------------------------------------

  group('ActivityDetailsScreen – Phase 17: route map', () {
    GpxRoute route() => const GpxRoute(
      segments: [
        [LatLng(41.10, -8.60), LatLng(41.11, -8.59)],
      ],
    );

    testWidgets('shows the route map when a route and tile provider exist', (
      tester,
    ) async {
      final controller = _LoadedController(
        record: _baseRecord,
        hasActivityFileValue: true,
        route: route(),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        AdaptiveApp(
          title: 'Test',
          home: ActivityDetailsScreen(
            urlLauncher: const UrlLauncherService(),
            recordId: _baseRecord.id,
            controller: controller,
            tileServerUrlProvider: () async =>
                'https://tile.example/{z}/{x}/{y}.png',
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ActivityRouteMap), findsOneWidget);
    });

    testWidgets('omits the route map without a tile provider', (tester) async {
      final controller = _LoadedController(
        record: _baseRecord,
        hasActivityFileValue: true,
        route: route(),
      );
      addTearDown(controller.dispose);

      await _pumpDetails(tester, controller);

      expect(find.byType(ActivityRouteMap), findsNothing);
    });
  });

  group('ActivityDetailsScreen – embedded pane', () {
    testWidgets('has no navigation bar of its own', (tester) async {
      final controller = _LoadedController(record: _baseRecord);
      addTearDown(controller.dispose);

      await _pumpDetails(tester, controller, embedded: true);

      expect(find.text(_l10n.activityHistorySummary), findsOneWidget);
      expect(find.text(_l10n.activityHistoryDetailsTitle), findsNothing);
    });

    testWidgets('reports a delete instead of popping', (tester) async {
      final controller = _DeletableController(record: _baseRecord);
      addTearDown(controller.dispose);
      var deleted = 0;

      await _pumpDetails(
        tester,
        controller,
        embedded: true,
        onDeleted: () => deleted += 1,
      );
      await tester.scrollUntilVisible(
        find.text(_l10n.activityDeleteLocal),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      // scrollUntilVisible stops once the tile is built, which can still be
      // just below the window depending on font metrics.
      await tester.ensureVisible(find.text(_l10n.activityDeleteLocal));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_l10n.activityDeleteLocal));
      await tester.pumpAndSettle();
      // Confirm in the dialog.
      await tester.tap(find.text(_l10n.activityDeleteLocal).last);
      await tester.pumpAndSettle();

      expect(controller.deletedIds, [_baseRecord.id]);
      expect(deleted, 1);
      expect(find.byType(ActivityDetailsScreen), findsOneWidget);
    });
  });
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Future<void> _pumpDetails(
  WidgetTester tester,
  LocalActivityHistoryController controller, {
  bool embedded = false,
  VoidCallback? onDeleted,
}) async {
  final details = ActivityDetailsScreen(
    urlLauncher: const UrlLauncherService(),
    recordId: _baseRecord.id,
    controller: controller,
    embedded: embedded,
    onDeleted: onDeleted,
  );
  await tester.pumpWidget(
    AdaptiveApp(
      title: 'Test',
      // An embedded pane sits inside its host's scaffold.
      home: embedded ? AdaptiveScaffold(body: details) : details,
    ),
  );
  await tester.pumpAndSettle();
}

// ---------------------------------------------------------------------------
// Fake controllers
// ---------------------------------------------------------------------------

class _LoadingController extends LocalActivityHistoryController {
  _LoadingController()
    : super(
        activeConnectionProfile: () async => null,
        accountChanges: ChangeNotifier(),
        repository: LocalActivityRepository(
          supportDirectoryProvider: () async => throw StateError('unused'),
        ),
        uploadService: ActivityUploadService(),
        shareService: FakeShareService(),
      );

  @override
  bool get isLoading => true;

  @override
  LocalActivityRecord? recordById(String id) => null;

  @override
  Future<bool> hasActivityFile(LocalActivityRecord record) async => false;

  @override
  Future<void> load() async {}
}

class _MissingController extends LocalActivityHistoryController {
  _MissingController()
    : super(
        activeConnectionProfile: () async => null,
        accountChanges: ChangeNotifier(),
        repository: LocalActivityRepository(
          supportDirectoryProvider: () async => throw StateError('unused'),
        ),
        uploadService: ActivityUploadService(),
        shareService: FakeShareService(),
      );

  @override
  bool get isLoading => false;

  @override
  LocalActivityRecord? recordById(String id) => null;

  @override
  Future<bool> hasActivityFile(LocalActivityRecord record) async => false;

  @override
  Future<void> load() async {}
}

class _LoadedController extends LocalActivityHistoryController {
  _LoadedController({
    required this.record,
    this.hasActivityFileValue = false,
    this.route,
    this._busy = false,
  }) : super(
         activeConnectionProfile: () async => null,
         accountChanges: ChangeNotifier(),
         repository: LocalActivityRepository(
           supportDirectoryProvider: () async => throw StateError('unused'),
         ),
         uploadService: ActivityUploadService(),
         shareService: FakeShareService(),
       );

  final LocalActivityRecord record;
  final bool hasActivityFileValue;
  final GpxRoute? route;
  final bool _busy;

  @override
  bool get isLoading => false;

  @override
  LocalActivityRecord? recordById(String id) => id == record.id ? record : null;

  @override
  bool isBusy(String id) => _busy && id == record.id;

  @override
  Future<bool> hasActivityFile(LocalActivityRecord r) async =>
      hasActivityFileValue;

  @override
  Future<GpxRoute?> loadRoute(LocalActivityRecord r) async => route;

  @override
  Future<void> load() async {}
}

class _FileCheckController extends _LoadedController {
  _FileCheckController({required super.record}) : current = record;

  LocalActivityRecord current;
  bool hasFile = true;
  int fileChecks = 0;

  @override
  LocalActivityRecord? recordById(String id) => current;

  @override
  Future<bool> hasActivityFile(LocalActivityRecord r) async {
    fileChecks++;
    return hasFile;
  }
}

class _DeletableController extends _LoadedController {
  _DeletableController({required super.record});

  final List<String> deletedIds = [];

  @override
  Future<void> delete(String id) async => deletedIds.add(id);
}
