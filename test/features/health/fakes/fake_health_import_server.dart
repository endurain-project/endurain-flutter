import 'dart:convert';

import 'package:endurain/core/models/calendar_day.dart';
import 'package:http/http.dart' as http;

import '../../../helpers/signed_in_api_client.dart';

/// Answers `POST /health/import` and what the import asks before it with the
/// rules of the server: a request is taken as a whole or not at all, and days
/// it has not reached or that are too long ago are refused.
class FakeHealthImportServer {
  FakeHealthImportServer({required this.today});

  /// The day of the account's time zone.
  CalendarDay today;

  /// Whether `/health/stats/daily` tells [today].
  bool tellsToday = false;
  bool bulkImportAllowed = true;
  int? detailDays;

  /// Whether it answers `422` for a record.
  bool Function(Map<String, dynamic> record) isInvalid = (_) => false;

  /// Answers given instead, one per import, until none is left.
  final List<http.Response> nextAnswers = [];

  /// The answer to every import of an app, by its id.
  final Map<String, http.Response> answersByApp = {};

  /// The answers given instead to the import with that number, from 0.
  final Map<int, http.Response> answerAt = {};

  /// Runs before an import that was taken is answered.
  Future<void> Function()? afterImport;

  /// The bodies of the imports asked for.
  final imports = <Map<String, dynamic>>[];

  /// What it has, by app, kind and day.
  final records = <String, Map<String, dynamic>>{};

  static http.Response problem(int status, String type, {int? retryAfter}) =>
      http.Response(
        jsonEncode({'type': type, 'title': 'Refused', 'status': status}),
        status,
        headers: {
          'content-type': 'application/problem+json',
          if (retryAfter != null) 'retry-after': '$retryAfter',
        },
      );

  Future<http.Response> answer(http.Request request) async {
    final path = request.url.path;
    if (path.endsWith('/profile/limits')) {
      return jsonResponse({
        'bulk_import_allowed': bulkImportAllowed,
        'health_detail_days': detailDays,
      });
    }
    if (path.endsWith('/health/stats/daily')) {
      return jsonResponse({if (tellsToday) 'date': '$today'});
    }
    if (!path.endsWith('/health/import')) return http.Response('', 404);
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    imports.add(body);
    if (answerAt[imports.length - 1] case final answer?) return answer;
    if (nextAnswers.isNotEmpty) return nextAnswers.removeAt(0);
    final app = body['origin_app'] as String;
    if (answersByApp[app] case final answer?) return answer;

    final items = {
      for (final kind in ['sleep', 'steps', 'weight', 'water'])
        if (body[kind] case final List<dynamic> list)
          for (final item in list.cast<Map<String, dynamic>>())
            '$app $kind ${item['date']}': item,
    };
    final earliest = bulkImportAllowed
        ? CalendarDay(2000, 1, 1)
        : today.addDays(-(detailDays ?? 30));
    if (items.values.any(isInvalid)) return problem(422, 'about:blank');
    for (final item in items.values) {
      final day = CalendarDay.tryParse(item['date'])!;
      if (day.isAfter(today) || day.isBefore(earliest)) {
        return problem(400, 'about:blank');
      }
    }
    final changed = items.entries.where(
      (item) => jsonEncode(records[item.key]) != jsonEncode(item.value),
    );
    final counts = {
      'created': 0,
      'updated': changed.length,
      'unchanged': items.length - changed.length,
    };
    records.addAll(items);
    await afterImport?.call();
    return jsonResponse({'steps': counts});
  }
}
