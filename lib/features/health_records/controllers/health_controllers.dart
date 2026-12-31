import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health_records/controllers/fasting_controller.dart';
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
import 'package:flutter/foundation.dart';

/// Builds the controllers of the Health tab, its pages and its sheets, each
/// owned by the one that asked for it.
abstract interface class HealthControllers {
  /// Fires after every change this phone made to the health data on the
  /// server.
  Listenable get changes;

  /// Fires when another account may be signed in.
  Listenable get accountChanges;

  HealthOverviewController overview();

  /// Of a [metric] with one value per day.
  HealthMetricController<HealthDay<HealthRecord>> metric(HealthMetric metric);

  HealthMetricController<BowelMovement> bowelMovements();

  FastingController fasting();

  /// Of [night], which as many as [otherSources] recorded too.
  HealthNightController night(SleepRecord night, {required int otherSources});

  /// Of the sources, with their order for [metric].
  HealthSourcesController sources(HealthMetric metric);

  /// Of the records of [metric] on [day], or today without one.
  HealthDayController day(HealthMetric metric, {CalendarDay? day});

  HealthTargetController target();

  /// Of [fast], or a new one without.
  HealthEntryController<FastingSession> fast(FastingSession? fast);

  /// Of [entry], or a new one without.
  HealthEntryController<BowelMovement> bowelMovement(BowelMovement? entry);
}
