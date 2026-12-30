import 'dart:async';

import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health_records/controllers/health_overview_controller.dart';
import 'package:endurain/features/health_records/models/health_dashboard.dart';
import 'package:endurain/features/health_records/models/health_overview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

HealthOverview _overview(int steps) => HealthOverview(
  dashboard: HealthDashboard(steps: steps),
  today: CalendarDay(2026, 12, 29),
  trends: const {},
  recoveryMetrics: const [],
  isEmpty: false,
);

void main() {
  late List<Completer<HealthOverview>> loads;
  late ValueNotifier<int> connection;
  late HealthOverviewController controller;

  setUp(() {
    loads = [];
    connection = ValueNotifier(0);
    controller = HealthOverviewController(
      loadOverview: () {
        loads.add(Completer());
        return loads.last.future;
      },
      connectionChanges: connection,
    );
  });

  test('loads, and keeps the values when a later load fails', () async {
    final first = controller.load();
    expect(controller.isLoading, isTrue);
    loads[0].complete(_overview(1));
    await first;
    expect(controller.isLoading, isFalse);
    expect(controller.overview!.dashboard.steps, 1);

    final second = controller.load();
    loads[1].completeError(const AppException(AppErrorCode.networkUnavailable));
    await second;
    expect(controller.overview!.dashboard.steps, 1);
    expect(controller.error!.code, AppErrorCode.networkUnavailable);

    final third = controller.load();
    loads[2].complete(_overview(3));
    await third;
    expect(controller.overview!.dashboard.steps, 3);
    expect(controller.error, isNull);
  });

  test('the answer of a load overtaken by another is dropped', () async {
    final first = controller.load();
    final second = controller.load();
    loads[1].complete(_overview(2));
    await second;
    loads[0].complete(_overview(1));
    await first;

    expect(controller.overview!.dashboard.steps, 2);
  });

  test('another account never sees the values of the one before', () async {
    final first = controller.load();
    loads[0].complete(_overview(1));
    await first;

    final running = controller.load();
    connection.value++;
    expect(controller.overview, isNull);
    expect(controller.isLoading, isFalse);

    loads[1].complete(_overview(2));
    await running;
    expect(controller.overview, isNull);
  });

  test('stops listening once disposed', () {
    controller.dispose();
    connection.value++;
  });
}
