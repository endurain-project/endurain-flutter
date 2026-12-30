import 'package:endurain/core/config/api_endpoints.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/network/api_client.dart';
import 'package:endurain/features/health_records/models/health_data_source.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_page.dart';
import 'package:endurain/features/health_records/models/health_source_order.dart';
import 'package:endurain/features/health_records/repositories/health_records_changes.dart';
import 'package:endurain/features/health_records/repositories/health_write.dart';

/// Where the user's health records come from, and which source comes first.
///
/// Every failure is an [AppException]; for the changes, see
/// [sendHealthWrite].
class HealthSourcesRepository {
  const HealthSourcesRepository({
    required this._apiClient,
    required this._changes,
    this._endpoints = ApiEndpoints.defaults,
  });

  /// The most the server gives at once.
  static const int _pageSize = 200;

  /// The most sources an order takes. The rest follow by age.
  static const int _longestOrder = 50;

  final ApiClient _apiClient;
  final HealthRecordsChanges _changes;
  final ApiEndpoints _endpoints;

  /// All of the user's sources, the oldest first.
  Future<List<HealthDataSource>> sources() async {
    final sources = <HealthDataSource>[];
    int? page = 1;
    while (page != null) {
      final json = await _apiClient.getJsonObject(
        '${_endpoints.healthDataSourcesEndpoint}'
        '?page_number=$page&num_records=$_pageSize',
        failureCode: AppErrorCode.healthRecordsLoadFailed,
      );
      final HealthPage<HealthDataSource> result;
      try {
        result = HealthPage.fromJson(json, HealthDataSource.fromJson);
      } on FormatException catch (error) {
        throw AppException(AppErrorCode.unexpectedResponseFormat, cause: error);
      }
      sources.addAll(result.items);
      page = result.next;
    }
    return sources;
  }

  /// The user's order of the sources for [metric].
  Future<HealthSourceOrder> order(HealthMetric metric) async {
    final json = await _apiClient.getJsonObject(
      _orderEndpoint(metric),
      failureCode: AppErrorCode.healthRecordsLoadFailed,
    );
    try {
      return HealthSourceOrder.fromJson(json);
    } on FormatException catch (error) {
      throw AppException(AppErrorCode.unexpectedResponseFormat, cause: error);
    }
  }

  /// Puts [sources] first for [metric], in place of [order].
  Future<void> saveOrder(
    HealthMetric metric,
    HealthSourceOrder order,
    List<HealthDataSource> sources,
  ) => sendHealthWrite(
    _changes,
    () => _apiClient.putJsonObject(
      _orderEndpoint(metric),
      body: {
        'data_source_ids': [
          for (final source in sources.take(_longestOrder)) source.id,
        ],
      },
      ifMatch: healthEntityTag(order.version),
      failureCode: AppErrorCode.healthRecordsSaveFailed,
    ),
  );

  /// Gives [source] a [name], or its own one back without.
  Future<void> rename(HealthDataSource source, String? name) => sendHealthWrite(
    _changes,
    () => _apiClient.patchJsonObject(
      '${_endpoints.healthDataSourcesEndpoint}/'
      '${Uri.encodeComponent(source.id)}',
      body: {'name': name},
      ifMatch: healthEntityTag(source.version),
      failureCode: AppErrorCode.healthRecordsSaveFailed,
    ),
  );

  String _orderEndpoint(HealthMetric metric) =>
      '${_endpoints.healthDataSourcesEndpoint}/priorities/${metric.name}';
}
