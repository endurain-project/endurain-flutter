import 'dart:convert';

import 'package:endurain/core/config/api_endpoints.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/network/api_client.dart';
import 'package:endurain/core/network/api_response.dart';
import 'package:endurain/core/utils/id_generation.dart';
import 'package:endurain/features/health_records/models/bowel_movement.dart';
import 'package:endurain/features/health_records/models/fasting_session.dart';
import 'package:endurain/features/health_records/models/health_entry.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/models/health_targets.dart';
import 'package:endurain/features/health_records/repositories/health_metric_endpoint.dart';
import 'package:endurain/features/health_records/repositories/health_records_changes.dart';
import 'package:endurain/features/health_records/repositories/health_write.dart';

typedef _Unanswered = ({
  HealthMetric metric,
  Map<String, Object?> values,
  String key,
});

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

  /// What was sent without hearing back, by its content. Sending the same again
  /// with its key does not log it twice.
  final Map<String, _Unanswered> _unanswered = {};

  /// Logs an entry of [metric] with [values].
  Future<void> create(HealthMetric metric, Map<String, Object?> values) async {
    final endpoint = metric.recordsEndpoint(_endpoints);
    final request = '$endpoint ${jsonEncode(values)}';
    final sent = _unanswered.putIfAbsent(
      request,
      () => (metric: metric, values: values, key: _newKey()),
    );
    try {
      await _writing(
        metric,
        () => _apiClient.postJsonObject(
          endpoint,
          body: values,
          idempotencyKey: sent.key,
          failureCode: _failure,
        ),
      );
    } on AppException catch (error) {
      if (_isAnswer(error)) _unanswered.remove(request);
      rethrow;
    }
    _unanswered.remove(request);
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
  ) async {
    await _writing(
      metric,
      () => _apiClient.patchJsonObject(
        _entryEndpoint(metric, entry),
        body: changes,
        ifMatch: healthEntityTag(entry.version),
        failureCode: _failure,
      ),
    );
    _answeredBy(metric, entry);
  }

  Future<void> delete(HealthMetric metric, HealthEntry entry) async {
    await _writing(
      metric,
      () => _apiClient.delete(
        _entryEndpoint(metric, entry),
        ifMatch: healthEntityTag(entry.version),
        failureCode: _failure,
      ),
    );
    _answeredBy(metric, entry);
  }

  /// [entry], now changed or deleted, may be what was sent without an answer.
  /// The same logged again is then a new entry, which the server would not make
  /// for a key it has seen.
  void _answeredBy(HealthMetric metric, HealthEntry entry) =>
      _unanswered.removeWhere(
        (_, sent) => sent.metric == metric && _isOf(sent.values, entry),
      );

  /// Whether [entry] is of the day or the time [values] were logged for.
  static bool _isOf(Map<String, Object?> values, HealthEntry entry) =>
      switch (entry) {
        HealthRecord(:final day, :final isOwnEntry) =>
          isOwnEntry && values['date'] == '$day',
        FastingSession(:final startedAt) => _isAt(
          values['fast_start_time'],
          startedAt,
        ),
        BowelMovement(:final occurredAt) => _isAt(
          values['date_time'],
          occurredAt,
        ),
        _ => false,
      };

  /// Whether [sent] is [time], of which the server may drop the fraction of a
  /// second.
  static bool _isAt(Object? sent, DateTime time) =>
      sent is String &&
      DateTime.parse(sent).difference(time).abs() < const Duration(seconds: 1);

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
