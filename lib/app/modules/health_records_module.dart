import 'package:endurain/app/app_infrastructure.dart';
import 'package:endurain/app/modules/auth_module.dart';
import 'package:endurain/features/health_records/controllers/health_overview_controller.dart';
import 'package:endurain/features/health_records/repositories/health_log_repository.dart';
import 'package:endurain/features/health_records/repositories/health_records_changes.dart';
import 'package:endurain/features/health_records/repositories/health_records_repository.dart';
import 'package:endurain/features/health_records/repositories/health_repositories.dart';
import 'package:endurain/features/health_records/repositories/health_sources_repository.dart';
import 'package:endurain/features/health_records/services/health_overview_service.dart';
import 'package:flutter/foundation.dart';

/// Wires the Health tab: the health records on the user's server. The health
/// store of the phone is `HealthModule`'s.
class HealthRecordsModule {
  HealthRecordsModule({
    required this._infra,
    required this._auth,
    required this._connectionChanges,
  });

  final AppInfrastructure _infra;
  final AuthModule _auth;

  /// Fires when another account may be signed in.
  final Listenable _connectionChanges;

  final HealthRecordsChanges _changes = HealthRecordsChanges();

  /// Makes the health screens in view read their values again, after an
  /// import changed them.
  void announceChanges() => _changes.announce();

  late final HealthRepositories repositories = HealthRepositories(
    records: HealthRecordsRepository(
      apiClient: _auth.apiClient,
      endpoints: _infra.endpoints,
    ),
    sources: HealthSourcesRepository(
      apiClient: _auth.apiClient,
      changes: _changes,
      endpoints: _infra.endpoints,
    ),
    log: HealthLogRepository(
      apiClient: _auth.apiClient,
      changes: _changes,
      endpoints: _infra.endpoints,
    ),
    changes: _changes,
    accountChanges: _connectionChanges,
  );

  /// Builds the tab's controller, which the tab owns.
  HealthOverviewController createOverviewController() =>
      HealthOverviewController(
        loadOverview: HealthOverviewService(repository: repositories.records)
            .load,
        connectionChanges: _connectionChanges,
      );
}
