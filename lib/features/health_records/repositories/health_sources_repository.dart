import 'package:endurain/core/config/api_endpoints.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/network/api_client.dart';
import 'package:endurain/features/health_records/models/health_data_source.dart';
import 'package:endurain/features/health_records/models/health_page.dart';

/// Reads where the user's health records come from.
class HealthSourcesRepository {
  const HealthSourcesRepository({
    required this._apiClient,
    this._endpoints = ApiEndpoints.defaults,
  });

  /// The most the server gives at once.
  static const int _pageSize = 200;

  final ApiClient _apiClient;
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
}
