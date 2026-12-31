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
import 'package:endurain/features/health_records/repositories/health_metric_endpoint.dart';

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
        _withQuery(
          '${metric.recordsEndpoint(_endpoints)}/chart${switch (metric) {
            HealthMetric.restingHeartRate => '/resting-heart-rate',
            HealthMetric.overnightHrv => '/overnight-hrv',
            HealthMetric.fasting => throw ArgumentError.value(metric, 'metric'),
            _ => '',
          }}',
          _since(from),
        ),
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
  }) => _days(
    metric,
    _since(from),
    page: page,
    pageSize: pageSize,
    filter: switch (metric) {
      HealthMetric.restingHeartRate => 'has_resting_heart_rate',
      HealthMetric.overnightHrv => 'has_overnight_hrv',
      _ => null,
    },
  );

  /// Every source's record of [day], or `null` without any.
  Future<HealthDay<HealthRecord>?> day(
    HealthMetric metric,
    CalendarDay day,
  ) async {
    final page = await _days(metric, {
      'start_date': '$day',
      'end_date': '$day',
    }, pageSize: 1);
    return page.items.firstOrNull;
  }

  Future<HealthPage<HealthDay<HealthRecord>>> _days(
    HealthMetric metric,
    Map<String, String> range, {
    int page = 1,
    required int pageSize,
    String? filter,
  }) {
    final HealthRecord Function(Map<String, dynamic> json) parse =
        switch (metric) {
          HealthMetric.sleep ||
          HealthMetric.restingHeartRate ||
          HealthMetric.overnightHrv => SleepRecord.fromJson,
          HealthMetric.weight => WeightRecord.fromJson,
          HealthMetric.steps => StepsRecord.fromJson,
          HealthMetric.water => WaterRecord.fromJson,
          HealthMetric.fasting || HealthMetric.bowelMovements =>
            throw ArgumentError.value(metric, 'metric'),
        };
    return _page(
      '${metric.recordsEndpoint(_endpoints)}/days',
      range: range,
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
    range: _since(null),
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

  /// One fast.
  Future<FastingSession> fast(String id) => _object(
    '${_endpoints.healthFastingEndpoint}/${Uri.encodeComponent(id)}',
    FastingSession.fromJson,
  );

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
    range: _since(from),
    page: page,
    pageSize: pageSize,
    parse: BowelMovement.fromJson,
  );

  /// One bowel movement.
  Future<BowelMovement> bowelMovement(String id) => _object(
    '${_endpoints.healthBowelMovementsEndpoint}/${Uri.encodeComponent(id)}',
    BowelMovement.fromJson,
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
    required Map<String, String> range,
    required int page,
    required int pageSize,
    Map<String, String> filter = const {},
    required T Function(Map<String, dynamic> json) parse,
  }) => _object(
    _withQuery(endpoint, {
      ...range,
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
