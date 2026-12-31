import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_record.dart';

/// What this phone remembers of a [HealthMetricRecord] it sent: the value, and
/// whether the server took it.
class HealthMetricEntry {
  const HealthMetricEntry({
    required this.key,
    required this.originName,
    required this.value,
    required this.hash,
    required this.updatedAt,
    this.error,
  });

  /// [record] as the server answered it at [updatedAt]: taken, or refused
  /// with [error].
  HealthMetricEntry.of(
    HealthMetricRecord record, {
    required this.updatedAt,
    this.error,
  }) : key = record.key,
       originName = record.originName,
       value = record.value,
       hash = record.hash;

  final HealthMetricKey key;

  /// The name people know the app of [key] by, or null when it is not known.
  final String? originName;

  /// See [HealthMetricRecord.value].
  final double value;

  /// See [HealthMetricRecord.hash].
  final String hash;

  /// When it was sent.
  final DateTime updatedAt;

  /// Why the server refused it, or `null` when it took it.
  final AppErrorCode? error;

  HealthMetricKind get kind => key.kind;
  CalendarDay get day => key.day;
}
