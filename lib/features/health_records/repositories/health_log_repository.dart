import 'dart:convert';

import 'package:endurain/core/config/api_endpoints.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/network/api_client.dart';
import 'package:endurain/core/network/api_response.dart';
import 'package:endurain/core/utils/id_generation.dart';
import 'package:endurain/features/health_records/models/fasting_session.dart';
import 'package:endurain/features/health_records/models/health_entry.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_targets.dart';
import 'package:endurain/features/health_records/repositories/health_metric_endpoint.dart';
import 'package:endurain/features/health_records/repositories/health_records_changes.dart';
import 'package:endurain/features/health_records/repositories/health_write.dart';

/// Writes what the user logs to the server, and announces it.
///
/// Values go by the server's names, in its units. Every failure is an
/// [AppException]: see [sendHealthWrite].
class HealthLogRepository {
  HealthLogRepository({
    required this._apiClient,
    required this._changes,
    this._endpoints = ApiEndpoints.defaults,
    this._newKey = uniqueSuffix,
  });

  static const AppErrorCode _failure = AppErrorCode.healthRecordsSaveFailed;

  final ApiClient _apiClient;
  final HealthRecordsChanges _changes;
  final ApiEndpoints _endpoints;
  final String Function() _newKey;

  /// The keys of what was sent without hearing back. Sending the same again
  /// with its key does not log it twice.
  final Map<String, String> _unansweredKeys = {};

  /// Logs an entry of [metric] with [values].
  Future<void> create(HealthMetric metric, Map<String, Object?> values) async {
    final endpoint = metric.recordsEndpoint(_endpoints);
    final request = '$endpoint ${jsonEncode(values)}';
    final key = _unansweredKeys.putIfAbsent(request, _newKey);
    try {
      await _writing(
        metric,
        () => _apiClient.postJsonObject(
          endpoint,
          body: values,
          idempotencyKey: key,
          failureCode: _failure,
        ),
      );
    } on AppException catch (error) {
      if (_isAnswer(error)) _unansweredKeys.remove(request);
      rethrow;
    }
    _unansweredKeys.remove(request);
  }

  /// Whether [refusal] says that the request was not carried out, and will not
  /// be: a server or a proxy that failed may still have saved it.
  static bool _isAnswer(AppException refusal) {
    final status = refusal.statusCode;
    return status != null &&
        status < 500 &&
        refusal.problemType != ApiResponse.idempotencyKeyInFlightType;
  }

  /// Changes the [changes] of [entry] and leaves the rest as it is.
  Future<void> update(
    HealthMetric metric,
    HealthEntry entry,
    Map<String, Object?> changes,
  ) => _writing(
    metric,
    () => _apiClient.patchJsonObject(
      _entryEndpoint(metric, entry),
      body: changes,
      ifMatch: healthEntityTag(entry.version),
      failureCode: _failure,
    ),
  );

  Future<void> delete(HealthMetric metric, HealthEntry entry) async {
    await _writing(
      metric,
      () => _apiClient.delete(
        _entryEndpoint(metric, entry),
        ifMatch: healthEntityTag(entry.version),
        failureCode: _failure,
      ),
    );
    // It may be what was sent without an answer. The same logged again is then
    // a new entry, which the server would not make for a key it has seen.
    _unansweredKeys.removeWhere(
      (request, _) =>
          request.startsWith('${metric.recordsEndpoint(_endpoints)} '),
    );
  }

  /// Ends the fast in progress at [endedAt].
  Future<void> endFast(
    FastingSession fast,
    FastingStatus status, {
    required DateTime endedAt,
  }) => sendHealthWrite(
    _changes,
    // The one conflict there is: the fast has ended already.
    conflict: AppErrorCode.healthEntryChanged,
    () => _apiClient.postJsonObject(
      '${_entryEndpoint(HealthMetric.fasting, fast)}/complete',
      body: {
        'fast_end_time': endedAt.toUtc().toIso8601String(),
        'status': status.wireName,
      },
      ifMatch: healthEntityTag(fast.version),
      failureCode: _failure,
    ),
  );

  /// Changes the [changes] of [targets]; a `null` removes the target.
  Future<void> updateTargets(
    HealthTargets targets,
    Map<String, Object?> changes,
  ) => sendHealthWrite(
    _changes,
    () => _apiClient.patchJsonObject(
      _endpoints.healthTargetsEndpoint,
      body: changes,
      ifMatch: healthEntityTag(targets.version),
      failureCode: _failure,
    ),
  );

  String _entryEndpoint(HealthMetric metric, HealthEntry entry) =>
      '${metric.recordsEndpoint(_endpoints)}/${Uri.encodeComponent(entry.id)}';

  Future<void> _writing(HealthMetric metric, Future<void> Function() write) =>
      sendHealthWrite(
        _changes,
        write,
        conflict: metric == HealthMetric.fasting
            ? AppErrorCode.healthFastOverlaps
            : AppErrorCode.healthEntryExists,
      );
}
