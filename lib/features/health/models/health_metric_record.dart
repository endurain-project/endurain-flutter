import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';

/// Names one record of the import: the server keeps one per kind, day and app.
typedef HealthMetricKey = ({
  HealthMetricKind kind,
  CalendarDay day,
  String originApp,
});

/// One kind of daily health data of one day, as one app has it, ready to be
/// sent.
class HealthMetricRecord {
  HealthMetricRecord({
    required this.kind,
    required this.day,
    required this.originApp,
    required this.originName,
    required this.value,
    required this.payload,
  });

  final HealthMetricKind kind;
  final CalendarDay day;

  /// The bundle id or package name of the app the data came from.
  final String originApp;

  /// The name people know [originApp] by, or null when it is not known.
  final String? originName;

  /// The value people know the record by: steps, seconds asleep, kilograms or
  /// millilitres.
  final double value;

  /// The record as `POST /health/import` takes it.
  final Map<String, Object?> payload;

  HealthMetricKey get key => (kind: kind, day: day, originApp: originApp);

  /// Tells whether the record changed since it was last sent.
  late final String hash = sha256
      .convert(utf8.encode(jsonEncode(payload)))
      .toString();
}
