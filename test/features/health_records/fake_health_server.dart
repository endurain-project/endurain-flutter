import 'dart:async';
import 'dart:convert';

import 'package:endurain/app/modules/health_records_controllers.dart';
import 'package:endurain/core/network/api_client.dart';
import 'package:endurain/features/health_records/controllers/health_controllers.dart';
import 'package:endurain/features/health_records/repositories/health_log_repository.dart';
import 'package:endurain/features/health_records/repositories/health_records_changes.dart';
import 'package:endurain/features/health_records/repositories/health_records_repository.dart';
import 'package:endurain/features/health_records/repositories/health_repositories.dart';
import 'package:endurain/features/health_records/repositories/health_sources_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../helpers/signed_in_api_client.dart';
import 'health_records_json.dart';

/// A server with an account that has no health data, until a test sets the
/// answers it is about.
class FakeHealthServer {
  FakeHealthServer._();

  static Future<FakeHealthServer> start() async {
    await signInToTestServer();
    return FakeHealthServer._();
  }

  /// Created on first use, so in the body of a widget test.
  late final ApiClient api = testServerApiClient(_serve);

  HealthRecordsRepository get records =>
      HealthRecordsRepository(apiClient: api);
  HealthSourcesRepository get sources => repositories.sources;

  /// What the clocks of [controllers] read.
  DateTime Function() now = DateTime.now;

  /// Everything the screens take, wired as the app does.
  late final HealthControllers controllers = HealthRecordsControllers(
    repositories: repositories,
    changes: changes,
    accountChanges: accountChanges,
    now: () => now(),
  );

  late final HealthRepositories repositories = HealthRepositories(
    records: records,
    sources: HealthSourcesRepository(apiClient: api, changes: changes),
    log: HealthLogRepository(apiClient: api, changes: changes),
  );

  /// Notified when another account signs in.
  final ChangeNotifier accountChanges = ChangeNotifier();

  /// Notified when a health record was changed.
  final HealthRecordsChanges changes = HealthRecordsChanges();

  /// Every request, oldest first.
  final List<http.Request> requests = [];

  /// The answer of `METHOD /path`, below `/api/v1`, without the query. A
  /// function gets the request, for an answer that depends on it or that has
  /// to wait.
  final Map<String, Object?> answers = {
    'GET /health/stats/daily': dashboardJson(),
    'GET /health/targets': targetsJson(),
    for (final list in ['sleep', 'steps', 'water', 'weight']) ...{
      'GET /health/$list/days': pageJson([]),
      'GET /health/$list/chart': chartJson({}),
    },
    'GET /health/sleep/chart/resting-heart-rate': chartJson({}),
    'GET /health/sleep/chart/overnight-hrv': chartJson({}),
    'GET /health/poop': pageJson([]),
    'GET /health/poop/chart': chartJson({}),
    'GET /health/fasting': pageJson([]),
    'GET /health/fasting/active': null,
    'GET /health/fasting/stats': {
      'total_fasts': 0,
      'current_streak': 0,
      'longest_streak': 0,
      'avg_duration_seconds': null,
      'total_fasting_seconds': 0,
      'completion_rate': 0.0,
    },
    'GET /health/data-sources': pageJson([sourceJson()]),
    for (final metric in ['steps', 'weight', 'water', 'sleep'])
      'GET /health/data-sources/priorities/$metric': orderJson([]),
    'GET /profile/limits': {'health_detail_days': null},
  };

  /// Answers every request with this status while set.
  int? failingWith;

  /// Fails every request as a phone without a connection does while set.
  bool isOffline = false;

  /// Holds every answer back until completed, while set.
  Completer<void>? gate;

  /// The `METHOD /path?query` of [requests] below `/api/v1`.
  List<String> get log => [
    for (final request in requests)
      '${request.method} ${_path(request)}${_query(request)}',
  ];

  /// The JSON body of the last request.
  Object? get lastBody => jsonDecode(requests.last.body);

  /// The requests that change something, as [log] has them.
  List<String> get writes => [
    for (final line in log)
      if (!line.startsWith('GET ')) line,
  ];

  static String _query(http.Request request) =>
      request.url.hasQuery ? '?${request.url.query}' : '';

  static String _path(http.Request request) =>
      request.url.path.replaceFirst('/api/v1', '');

  Future<http.Response> _serve(http.Request request) async {
    requests.add(request);
    await gate?.future;
    if (isOffline) throw http.ClientException('offline');
    if (failingWith case final status?) {
      return jsonResponse({'detail': 'failing'}, status: status);
    }
    final key = '${request.method} ${_path(request)}';
    if (!answers.containsKey(key)) {
      return jsonResponse({'detail': 'no answer for $key'}, status: 404);
    }
    final answer = answers[key];
    if (answer is http.Response) return answer;
    if (answer is Object? Function(http.Request)) {
      final made = await Future.value(answer(request));
      return made is http.Response ? made : jsonResponse(made);
    }
    return jsonResponse(answer);
  }
}
