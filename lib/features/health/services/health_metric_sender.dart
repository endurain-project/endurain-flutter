import 'package:endurain/core/config/api_endpoints.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/core/network/api_client.dart';
import 'package:endurain/features/health/models/health_metric_import_run.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_record.dart';

/// The days the server takes health data for. `today` is the day of the
/// account's own time zone, or `null` when the server does not tell it.
typedef HealthMetricServerDays = ({CalendarDay first, CalendarDay? today});

extension HealthMetricServerDaysRange on HealthMetricServerDays {
  /// Whether the server takes [day] now. One it has not reached is sent once
  /// it has.
  bool takes(CalendarDay day) =>
      !day.isBefore(first) && !(today != null && day.isAfter(today!));
}

/// What the server said to one request: the records it has now, or the one it
/// does not accept. `changed` tells whether anything there is new.
typedef HealthMetricSendResult = ({
  List<HealthMetricRecord> taken,
  List<HealthMetricRecord> refused,
  bool changed,
});

/// The most days the server takes in one request.
const healthMetricBatchDays = 31;

/// The oldest day the server ever takes.
final _firstDay = CalendarDay(2000, 1, 1);

/// How far back an account that may not import history can import, when the
/// server names no other number of days.
const _recentDays = 30;

/// How often a request the server put off is sent again before the import
/// gives up.
const _maxWaits = 5;

/// The longest the import waits for the server at a time.
const _longestWait = Duration(minutes: 1);

/// Sends daily health data to `POST /health/import`.
///
/// Every request is tied to the profile it is for, so data read for one
/// account never reaches another when the user signs in to it meanwhile.
class HealthMetricSender {
  HealthMetricSender({
    required this._apiClient,
    required this._endpoints,
    this._ensureServerSupported,
    Future<void> Function(Duration duration)? wait,
  }) : _wait = wait ?? Future<void>.delayed;

  final ApiClient _apiClient;
  final ApiEndpoints _endpoints;

  /// Throws `serverVersionUnsupported` while the server is older than this
  /// app supports, so nothing is sent that the server would refuse.
  final Future<void> Function()? _ensureServerSupported;
  final Future<void> Function(Duration duration) _wait;

  /// The days [profile] may import. [today] is the day on this phone. Stopped
  /// like [send].
  Future<HealthMetricServerDays> days(
    ConnectionProfile profile, {
    required CalendarDay today,
    HealthMetricCancellation? cancellation,
  }) async {
    await _ensureServerSupported?.call();
    Future<Map<String, dynamic>> get(String endpoint) => _waitingForServer(
      () => _apiClient.getJsonObject(
        endpoint,
        failureCode: AppErrorCode.healthDataImportFailed,
        expectedOrigin: profile.origin,
        expectedProfileId: profile.id,
      ),
      cancellation,
    );
    final limits = await get(_endpoints.profileLimitsEndpoint);
    final stats = await get(_endpoints.healthDailyStatsEndpoint);
    final serverToday = CalendarDay.tryParse(stats['date']);
    if (limits['bulk_import_allowed'] == true) {
      return (first: _firstDay, today: serverToday);
    }
    final days = switch (limits['health_detail_days']) {
      final int days => days,
      _ => _recentDays,
    };
    // Without the server's day, it can be a day ahead of this phone's.
    final recent = (serverToday ?? today.addDays(1)).addDays(-days);
    return (
      first: recent.isAfter(_firstDay) ? recent : _firstDay,
      today: serverToday,
    );
  }

  /// Sends [records], all from one app and of at most [healthMetricBatchDays]
  /// days. [today] is the day on this phone.
  ///
  /// The server takes a request as a whole or not at all, and tells which
  /// record it does not accept only in words. So a refused request is sent
  /// again in halves, until each such record is alone. Today's records go apart
  /// first: they are refused while the account's time zone is still in
  /// yesterday, and taken later.
  ///
  /// [onResult] is told every answer before the next request, so what the
  /// server took is known also when a later request fails. Once
  /// [cancellation] says so nothing more is sent, and a wait for the server
  /// ends with [HealthMetricImportCancelled].
  ///
  /// Throws [AppException] when the server can take none of them now, with
  /// [AppErrorCode.healthDataAppIdentityRequired] when it wants to know the
  /// app and [AppErrorCode.healthDataSourceLimit] when it takes no more apps.
  Future<void> send(
    List<HealthMetricRecord> records, {
    required ConnectionProfile profile,
    required CalendarDay today,
    required HealthMetricCancellation cancellation,
    required Future<void> Function(HealthMetricSendResult result) onResult,
  }) async {
    if (cancellation.isCancelled) return;
    final bool changed;
    try {
      changed = await _post(records, profile, cancellation);
    } on AppException catch (error) {
      final isRefused =
          error.code == AppErrorCode.healthDataImportFailed &&
          (error.statusCode == 400 || error.statusCode == 422);
      if (!isRefused) rethrow;
      if (records.length == 1) {
        final isEarly =
            error.statusCode == 400 && !records.single.day.isBefore(today);
        if (!isEarly) {
          await onResult((taken: const [], refused: records, changed: false));
        }
        return;
      }
      final (first, second) = _split(records, today);
      for (final half in [first, second]) {
        await send(
          half,
          profile: profile,
          today: today,
          cancellation: cancellation,
          onResult: onResult,
        );
      }
      return;
    }
    await onResult((taken: records, refused: const [], changed: changed));
  }

  static (List<HealthMetricRecord>, List<HealthMetricRecord>) _split(
    List<HealthMetricRecord> records,
    CalendarDay today,
  ) {
    final past = [
      for (final record in records)
        if (record.day.isBefore(today)) record,
    ];
    if (past.isNotEmpty && past.length < records.length) {
      return (
        past,
        [
          for (final record in records)
            if (!record.day.isBefore(today)) record,
        ],
      );
    }
    final half = records.length ~/ 2;
    return (records.sublist(0, half), records.sublist(half));
  }

  /// Returns whether [records] changed anything on the server.
  Future<bool> _post(
    List<HealthMetricRecord> records,
    ConnectionProfile profile,
    HealthMetricCancellation cancellation,
  ) async {
    final body = {
      'origin_app': records.first.originApp,
      'origin_name': ?records.first.originName,
      for (final kind in HealthMetricKind.values)
        if (records.any((record) => record.kind == kind))
          kind.name: [
            for (final record in records)
              if (record.kind == kind) record.payload,
          ],
    };
    final counts = await _waitingForServer(
      () => _apiClient.postJsonObject(
        _endpoints.healthImportEndpoint,
        body: body,
        failureCode: AppErrorCode.healthDataImportFailed,
        expectedOrigin: profile.origin,
        expectedProfileId: profile.id,
      ),
      cancellation,
    );
    return counts.values.whereType<Map<String, dynamic>>().any(
      (kind) => kind['created'] != 0 || kind['updated'] != 0,
    );
  }

  /// Runs [request], again after the time the server asks to wait. A long wait
  /// is left to a later import.
  Future<T> _waitingForServer<T>(
    Future<T> Function() request,
    HealthMetricCancellation? cancellation,
  ) async {
    for (var waits = 0; ; waits++) {
      try {
        return await request();
      } on AppException catch (error) {
        final wait = error.retryAfter;
        if (error.code != AppErrorCode.healthDataImportFailed ||
            wait == null ||
            wait > _longestWait ||
            waits == _maxWaits) {
          throw _named(error);
        }
        final waited = _wait(wait);
        await (cancellation?.during(waited) ?? waited);
      }
    }
  }

  /// [error] with a code of its own for the refusals the user can do something
  /// about.
  static AppException _named(AppException error) {
    final code = switch (error.problemType) {
      'urn:endurain:error:app-identity-required' =>
        AppErrorCode.healthDataAppIdentityRequired,
      'urn:endurain:error:health-data-source-limit' =>
        AppErrorCode.healthDataSourceLimit,
      _ => null,
    };
    if (code == null) return error;
    return AppException(
      code,
      cause: error,
      statusCode: error.statusCode,
      problemType: error.problemType,
    );
  }
}
