import 'package:endurain/core/services/platform/url_launcher_service.dart';
import 'package:endurain/features/activity/controllers/local_activity_history_controller.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';
import 'package:endurain/features/activity/repositories/local_activity_repository.dart';
import 'package:endurain/features/activity/screens/activity_details_screen.dart';
import 'package:endurain/features/activity/services/activity_upload_service.dart';
import 'package:endurain/features/activity/services/gpx_route_parser.dart';
import 'package:endurain/features/activity/widgets/activity_details_summary.dart';
import 'package:endurain/features/activity/widgets/activity_route_map.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

import '../../../helpers/device_locale.dart';
import '../../../helpers/fake_share_service.dart';

final _l10n = AppLocalizationsEn();

final _record = LocalActivityRecord(
  id: 'rec-1',
  activityType: ActivityType.run,
  startedAt: DateTime.utc(2024, 1, 1, 8),
  endedAt: DateTime.utc(2024, 1, 1, 9),
  elapsedDurationSeconds: 3661,
  distanceMeters: 5000,
  averageSpeedMetersPerSecond: 2.5,
  maxSpeedMetersPerSecond: 4,
  elevationGainMeters: 40,
  pointCount: 200,
  activityFileName: 'rec-1.gpx',
  uploadStatus: LocalActivityUploadStatus.pending,
  createdAt: DateTime.utc(2024, 1, 1),
  updatedAt: DateTime.utc(2024, 1, 1),
);

const _route = GpxRoute(
  segments: [
    [LatLng(41.10, -8.60), LatLng(41.11, -8.59)],
  ],
);

void main() {
  setUp(() => useDeviceLocale(metricDeviceLocale));

  Future<_RecordingController> pumpDetails(
    WidgetTester tester, {
    required Size size,
    GpxRoute? route = _route,
    List<RecordingLap> laps = const [],
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final controller = _RecordingController(route: route, laps: laps);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: ActivityDetailsScreen(
          urlLauncher: const UrlLauncherService(),
          recordId: _record.id,
          controller: controller,
          tileServerUrlProvider: () async =>
              'https://tile.example/{z}/{x}/{y}.png',
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    return controller;
  }

  group('ActivityDetailsScreen layout', () {
    testWidgets('leaves laps out for a recording without laps', (tester) async {
      await pumpDetails(tester, size: const Size(390, 2000));

      expect(find.text(_l10n.activityLapsHeading), findsNothing);
    });

    testWidgets('lists the stored laps of a recording with laps', (
      tester,
    ) async {
      await pumpDetails(
        tester,
        size: const Size(390, 2000),
        laps: [
          RecordingLap(
            number: 1,
            startedAt: _record.startedAt,
            durationSeconds: 300,
            distanceMeters: 1000,
          ),
          RecordingLap(
            number: 2,
            startedAt: _record.startedAt.add(const Duration(minutes: 5)),
            durationSeconds: 240,
            distanceMeters: 800,
          ),
        ],
      );

      expect(find.text(_l10n.activityLapsHeading), findsOneWidget);
      expect(find.text(_l10n.activityLapNumber(1)), findsOneWidget);
      expect(
        find.text(_l10n.activityLapSummary('5:00', '1.00 km', '5:00 min/km')),
        findsOneWidget,
      );
      expect(find.text(_l10n.activityLapNumber(2)), findsOneWidget);
      expect(
        find.text(_l10n.activityLapSummary('4:00', '800 m', '5:00 min/km')),
        findsOneWidget,
      );
    });

    testWidgets('puts the route map above the details on a phone', (
      tester,
    ) async {
      await pumpDetails(tester, size: const Size(390, 844));

      final map = tester.getRect(find.byType(ActivityRouteMap));
      final summary = tester.getRect(find.byType(ActivityDetailsSummary));
      expect(map.bottom, lessThanOrEqualTo(summary.top));
      expect(map.height, ActivityRouteMap.defaultHeight);
    });

    testWidgets('puts the route map beside the details on a wide window', (
      tester,
    ) async {
      await pumpDetails(tester, size: const Size(1200, 800));

      final map = tester.getRect(find.byType(ActivityRouteMap));
      final summary = tester.getRect(find.byType(ActivityDetailsSummary));
      expect(map.right, lessThanOrEqualTo(summary.left));
      // The map fills its column's height instead of a phone-sized strip.
      expect(map.height, greaterThan(ActivityRouteMap.defaultHeight * 2));
    });

    testWidgets('keeps one column on a wide window without a route', (
      tester,
    ) async {
      await pumpDetails(tester, size: const Size(1200, 800), route: null);

      expect(find.byType(ActivityRouteMap), findsNothing);
      expect(find.byType(ActivityDetailsSummary), findsOneWidget);
    });
  });

  group('ActivityDetailsScreen share sheet', () {
    for (final size in const [Size(390, 844), Size(1200, 800)]) {
      testWidgets('anchors the share popover to the export tile at $size', (
        tester,
      ) async {
        final controller = await pumpDetails(tester, size: size);
        final tile = find.widgetWithText(
          AdaptiveListTile,
          _l10n.activityExportFile,
        );
        await tester.scrollUntilVisible(
          find.text(_l10n.activityExportFile),
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.pumpAndSettle();

        await tester.tap(tile);
        await tester.pump();

        expect(controller.exportOrigins, [tester.getRect(tile)]);
      });
    }
  });

  group('ActivityDetailsScreen accessibility', () {
    testWidgets('meets the tap target and label guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpDetails(tester, size: const Size(390, 844));

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('labels the route map for screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpDetails(tester, size: const Size(390, 844));

      expect(
        find.bySemanticsLabel(_l10n.activityRouteMapSemanticsLabel),
        findsOneWidget,
      );
      handle.dispose();
    });

    for (final size in const [Size(320, 640), Size(1200, 800)]) {
      testWidgets('lays out at twice the text size at $size', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await pumpDetails(tester, size: size);

        expect(tester.takeException(), isNull);
        expect(find.byType(ActivityDetailsSummary), findsOneWidget);
      });
    }
  });
}

/// A loaded record whose exports are recorded instead of shared.
class _RecordingController extends LocalActivityHistoryController {
  _RecordingController({required this.route, this.laps = const []})
    : super(
        activeConnectionProfile: () async => null,
        accountChanges: ChangeNotifier(),
        repository: LocalActivityRepository(
          supportDirectoryProvider: () async => throw StateError('unused'),
        ),
        uploadService: ActivityUploadService(),
        shareService: FakeShareService(),
      );

  final GpxRoute? route;
  final List<RecordingLap> laps;
  final List<Rect?> exportOrigins = [];

  @override
  bool get isLoading => false;

  @override
  LocalActivityRecord? recordById(String id) =>
      id == _record.id ? _record : null;

  @override
  Future<bool> hasActivityFile(LocalActivityRecord record) async => true;

  @override
  Future<GpxRoute?> loadRoute(LocalActivityRecord record) async => route;

  @override
  Future<List<RecordingLap>> loadLaps(LocalActivityRecord record) async => laps;

  @override
  Future<void> exportActivityFile(
    String id, {
    String? subject,
    Rect? sharePositionOrigin,
  }) async => exportOrigins.add(sharePositionOrigin);

  @override
  Future<void> load() async {}
}
