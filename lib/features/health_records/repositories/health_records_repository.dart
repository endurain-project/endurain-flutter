import 'package:endurain/core/config/api_endpoints.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/core/network/api_client.dart';
import 'package:endurain/core/utils/json_parsing.dart';
import 'package:endurain/features/health_records/models/bowel_movement.dart';
import 'package:endurain/features/health_records/models/fasting_session.dart';
import 'package:endurain/features/health_records/models/health_chart_series.dart';
import 'package:endurain/features/health_records/models/health_dashboard.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_page.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/models/health_targets.dart';

/// Reads the signed-in user's health records from the server.
///
/// Every failure is an [AppException]: [AppErrorCode.healthRecordsLoadFailed]
/// when the server refuses, [AppErrorCode.unexpectedResponseFormat] when its
/// answer cannot be read, or what the connection failed with.
class HealthRecordsRepository {
  const HealthRecordsRepository({
    required this._apiClient,
    this._endpoints = ApiEndpoints.defaults,
  });

  /// How many items one page of a list asks for.
  static const int pageSize = 30;

  final ApiClient _apiClient;
  final ApiEndpoints _endpoints;

  /// Today's values and the user's targets.
  Future<HealthDashboard> dashboard() =>
      _object(_endpoints.healthDailyStatsEndpoint, HealthDashboard.fromJson);

  /// The user's targets.
  Future<HealthTargets> targets() =>
      _object(_endpoints.healthTargetsEndpoint, HealthTargets.fromJson);

  /// [metric] over time, from the day [from] on or, without one, everything.
  /// Fasting has no chart.
  Future<HealthChartSeries> chart(HealthMetric metric, {CalendarDay? from}) =>
      _object(
        _withQuery(switch (metric) {
          HealthMetric.sleep => '${_endpoints.healthSleepEndpoint}/chart',
          HealthMetric.restingHeartRate =>
            '${_endpoints.healthSleepEndpoint}/chart/resting-heart-rate',
          HealthMetric.overnightHrv =>
            '${_endpoints.healthSleepEndpoint}/chart/overnight-hrv',
          HealthMetric.weight => '${_endpoints.healthWeightEndpoint}/chart',
          HealthMetric.steps => '${_endpoints.healthStepsEndpoint}/chart',
          HealthMetric.water => '${_endpoints.healthWaterEndpoint}/chart',
          HealthMetric.bowelMovements =>
            '${_endpoints.healthBowelMovementsEndpoint}/chart',
          HealthMetric.fasting => throw ArgumentError.value(metric, 'metric'),
        }, _since(from)),
        HealthChartSeries.fromJson,
      );

  /// The days with a value of [metric], newest first, with every source's
  /// record. Fasting and bowel movements have no days: see [fasts] and
  /// [bowelMovements].
  Future<HealthPage<HealthDay<HealthRecord>>> days(
    HealthMetric metric, {
    CalendarDay? from,
    int page = 1,
    int pageSize = pageSize,
  }) {
    final (endpoint, parse, filter) = switch (metric) {
      HealthMetric.sleep => (
        _endpoints.healthSleepEndpoint,
        SleepRecord.fromJson,
        null,
      ),
      HealthMetric.restingHeartRate => (
        _endpoints.healthSleepEndpoint,
        SleepRecord.fromJson,
        'has_resting_heart_rate',
      ),
      HealthMetric.overnightHrv => (
        _endpoints.healthSleepEndpoint,
        SleepRecord.fromJson,
        'has_overnight_hrv',
      ),
      HealthMetric.weight => (
        _endpoints.healthWeightEndpoint,
        WeightRecord.fromJson,
        null,
      ),
      HealthMetric.steps => (
        _endpoints.healthStepsEndpoint,
        StepsRecord.fromJson,
        null,
      ),
      HealthMetric.water => (
        _endpoints.healthWaterEndpoint,
        WaterRecord.fromJson,
        null,
      ),
      HealthMetric.fasting || HealthMetric.bowelMovements =>
        throw ArgumentError.value(metric, 'metric'),
    };
    return _page(
      '$endpoint/days',
      from: from,
      page: page,
      pageSize: pageSize,
      filter: {?filter: 'true'},
      parse: (json) => HealthDay.fromJson(json, parse),
    );
  }

  /// One night with its stages.
  Future<SleepRecord> night(String id) => _object(
    '${_endpoints.healthSleepEndpoint}/${Uri.encodeComponent(id)}',
    SleepRecord.fromJson,
  );

  /// The user's fasts, newest first.
  Future<HealthPage<FastingSession>> fasts({
    int page = 1,
    int pageSize = pageSize,
  }) => _page(
    _endpoints.healthFastingEndpoint,
    page: page,
    pageSize: pageSize,
    parse: FastingSession.fromJson,
  );

  /// The fast in progress, or `null`.
  Future<FastingSession?> activeFast() async {
    final json = await _apiClient.getJson(
      '${_endpoints.healthFastingEndpoint}/active',
      failureCode: AppErrorCode.healthRecordsLoadFailed,
    );
    return json == null ? null : _parsed(json, FastingSession.fromJson);
  }

  /// What the user's fasts add up to.
  Future<FastingStats> fastingStats() => _object(
    '${_endpoints.healthFastingEndpoint}/stats',
    FastingStats.fromJson,
  );

  /// The user's bowel movements, newest first.
  Future<HealthPage<BowelMovement>> bowelMovements({
    CalendarDay? from,
    int page = 1,
    int pageSize = pageSize,
  }) => _page(
    _endpoints.healthBowelMovementsEndpoint,
    from: from,
    page: page,
    pageSize: pageSize,
    parse: BowelMovement.fromJson,
  );

  /// How many days back the server shows the details of health records, or
  /// `null` when it shows them all.
  Future<int?> detailDays() => _object(
    _endpoints.profileLimitsEndpoint,
    (json) => jsonInt(json['health_detail_days']),
  );

  static Map<String, String> _since(CalendarDay? from) => from == null
      ? const {'interval': 'all_time'}
      : {'start_date': from.toString()};

  static String _withQuery(String endpoint, Map<String, String> query) =>
      '$endpoint?${Uri(queryParameters: query).query}';

  Future<HealthPage<T>> _page<T>(
    String endpoint, {
    CalendarDay? from,
    required int page,
    required int pageSize,
    Map<String, String> filter = const {},
    required T Function(Map<String, dynamic> json) parse,
  }) => _object(
    _withQuery(endpoint, {
      ..._since(from),
      'page_number': '$page',
      'num_records': '$pageSize',
      ...filter,
    }),
    (json) => HealthPage.fromJson(json, parse),
  );

  Future<T> _object<T>(
    String endpoint,
    T Function(Map<String, dynamic> json) parse,
  ) async => _parsed(
    await _apiClient.getJsonObject(
      endpoint,
      failureCode: AppErrorCode.healthRecordsLoadFailed,
    ),
    parse,
  );

  static T _parsed<T>(
    Object json,
    T Function(Map<String, dynamic> json) parse,
  ) {
    try {
      return parse(json as Map<String, dynamic>);
    } catch (error) {
      throw AppException(AppErrorCode.unexpectedResponseFormat, cause: error);
    }
  }
}
