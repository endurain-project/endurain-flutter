import 'package:endurain/features/health_records/repositories/health_log_repository.dart';
import 'package:endurain/features/health_records/repositories/health_records_repository.dart';
import 'package:endurain/features/health_records/repositories/health_sources_repository.dart';

/// What the controllers of the Health tab read from and write to.
class HealthRepositories {
  const HealthRepositories({
    required this.records,
    required this.sources,
    required this.log,
  });

  final HealthRecordsRepository records;
  final HealthSourcesRepository sources;
  final HealthLogRepository log;
}
