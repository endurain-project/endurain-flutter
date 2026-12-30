import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health_records/controllers/fasting_controller.dart';
import 'package:endurain/features/health_records/controllers/health_controllers.dart';
import 'package:endurain/features/health_records/controllers/health_day_controller.dart';
import 'package:endurain/features/health_records/controllers/health_entry_controller.dart';
import 'package:endurain/features/health_records/controllers/health_metric_controller.dart';
import 'package:endurain/features/health_records/controllers/health_night_controller.dart';
import 'package:endurain/features/health_records/controllers/health_overview_controller.dart';
import 'package:endurain/features/health_records/controllers/health_sources_controller.dart';
import 'package:endurain/features/health_records/controllers/health_target_controller.dart';
import 'package:endurain/features/health_records/models/bowel_movement.dart';
import 'package:endurain/features/health_records/models/fasting_session.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/repositories/health_repositories.dart';
import 'package:endurain/features/health_records/services/health_overview_service.dart';
import 'package:flutter/foundation.dart';

/// Wires the controllers of the Health tab to [HealthRepositories].
class HealthRecordsControllers implements HealthControllers {
  const HealthRecordsControllers({
    required this._repositories,
    required this.changes,
    required this.accountChanges,
    this._now = DateTime.now,
  });

  final HealthRepositories _repositories;
  final DateTime Function() _now;

  @override
  final Listenable changes;

  @override
  final Listenable accountChanges;

  @override
  HealthOverviewController overview() => HealthOverviewController(
    loadOverview: HealthOverviewService(
      repository: _repositories.records,
      now: _now,
    ).load,
    connectionChanges: accountChanges,
  );

  @override
  HealthMetricController<HealthDay<HealthRecord>> metric(HealthMetric metric) =>
      HealthMetricController(
        metric: metric,
        repository: _repositories.records,
        sources: _repositories.sources,
        readPage: ({from, page = 1}) =>
            _repositories.records.days(metric, from: from, page: page),
        now: _now,
      );

  @override
  HealthMetricController<BowelMovement> bowelMovements() =>
      HealthMetricController(
        metric: HealthMetric.bowelMovements,
        repository: _repositories.records,
        sources: _repositories.sources,
        readPage: _repositories.records.bowelMovements,
        now: _now,
      );

  @override
  FastingController fasting() =>
      FastingController(repositories: _repositories, now: _now);

  @override
  HealthNightController night(SleepRecord night, {required int otherSources}) =>
      HealthNightController(
        night: night,
        otherSources: otherSources,
        repository: _repositories.records,
      );

  @override
  HealthSourcesController sources(HealthMetric metric) =>
      HealthSourcesController(
        repository: _repositories.sources,
        metric: metric,
      );

  @override
  HealthDayController day(HealthMetric metric, {CalendarDay? day}) =>
      HealthDayController(
        metric: metric,
        repositories: _repositories,
        day: day,
        now: _now,
      );

  @override
  HealthTargetController target() =>
      HealthTargetController(repositories: _repositories);

  @override
  HealthEntryController<FastingSession> fast(FastingSession? fast) =>
      HealthEntryController(
        metric: HealthMetric.fasting,
        log: _repositories.log,
        entry: fast,
        read: _repositories.records.fast,
      );

  @override
  HealthEntryController<BowelMovement> bowelMovement(BowelMovement? entry) =>
      HealthEntryController(
        metric: HealthMetric.bowelMovements,
        log: _repositories.log,
        entry: entry,
        read: _repositories.records.bowelMovement,
      );
}
