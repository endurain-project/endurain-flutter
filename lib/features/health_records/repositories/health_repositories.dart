import 'package:endurain/features/health_records/repositories/health_log_repository.dart';
import 'package:endurain/features/health_records/repositories/health_records_changes.dart';
import 'package:endurain/features/health_records/repositories/health_records_repository.dart';
import 'package:endurain/features/health_records/repositories/health_sources_repository.dart';
import 'package:flutter/foundation.dart';

/// What the Health tab and the pages it opens read from and write to.
class HealthRepositories {
  const HealthRepositories({
    required this.records,
    required this.sources,
    required this.log,
    required this.changes,
    required this.accountChanges,
  });

  final HealthRecordsRepository records;
  final HealthSourcesRepository sources;
  final HealthLogRepository log;

  /// Fires after every change that [sources] and [log] made.
  final HealthRecordsChanges changes;

  /// Fires when another account may be signed in.
  final Listenable accountChanges;
}
