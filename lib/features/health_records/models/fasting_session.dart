import 'package:endurain/core/utils/json_parsing.dart';
import 'package:endurain/features/health_records/models/health_entry.dart';

/// How a fast went, or that it still runs.
enum FastingStatus {
  inProgress('in_progress'),
  completed('completed'),
  broken('broken'),
  cancelled('cancelled');

  const FastingStatus(this.wireName);

  /// The server's name.
  final String wireName;

  static FastingStatus? fromJson(Object? value) =>
      values.where((status) => status.wireName == value).firstOrNull;
}

/// The fasting protocols the server knows.
enum FastingType {
  sixteenEight('16:8', 16),
  eighteenSix('18:6', 18),
  twentyFour('20:4', 20),
  oneMealADay('OMAD', 23),
  oneDay('24h', 24),
  dayAndAHalf('36h', 36),
  twoDays('48h', 48),
  threeDays('72h', 72),
  custom('custom', null);

  const FastingType(this.wireName, this.hours);

  /// The server's name.
  final String wireName;

  /// How long the protocol's fast lasts; `null` for one the user sets.
  final int? hours;

  static FastingType? fromJson(Object? value) =>
      values.where((type) => type.wireName == value).firstOrNull;
}

/// How long a fast lasts, which is what the dashboard says of the one in
/// progress.
class FastingSummary {
  const FastingSummary({
    required this.startedAt,
    required this.status,
    this.endedAt,
    this.durationSeconds,
  });

  factory FastingSummary.fromJson(Map<String, dynamic> json) {
    return FastingSummary(
      startedAt: jsonRequiredDateTime(
        json['fast_start_time'],
        'fast_start_time',
      ),
      status: FastingStatus.fromJson(json['status']),
      endedAt: jsonDateTime(json['fast_end_time']),
      durationSeconds: jsonInt(json['actual_duration_seconds']),
    );
  }

  final DateTime startedAt;

  /// `null` for a status this app does not know.
  final FastingStatus? status;
  final DateTime? endedAt;

  /// How long a fast that ended lasted.
  final int? durationSeconds;

  bool get isInProgress => status == FastingStatus.inProgress;

  /// How long the fast has lasted at [now], or lasted.
  int secondsAt(DateTime now) => isInProgress
      ? now.difference(startedAt).inSeconds.clamp(0, 1 << 31)
      : durationSeconds ?? endedAt?.difference(startedAt).inSeconds ?? 0;
}

/// One fast, as the user logged it.
class FastingSession extends FastingSummary implements HealthEntry {
  const FastingSession({
    required this.id,
    required this.version,
    required super.startedAt,
    required super.status,
    super.endedAt,
    super.durationSeconds,
    this.type,
    this.targetSeconds,
    this.notes,
  });

  factory FastingSession.fromJson(Map<String, dynamic> json) {
    final summary = FastingSummary.fromJson(json);
    return FastingSession(
      id: jsonRequiredString(json['id'], 'id'),
      version: jsonRequiredInt(json['version'], 'version'),
      startedAt: summary.startedAt,
      status: summary.status,
      endedAt: summary.endedAt,
      durationSeconds: summary.durationSeconds,
      type: FastingType.fromJson(json['fasting_type']),
      targetSeconds: jsonInt(json['target_duration_seconds']),
      notes: jsonString(json['notes']),
    );
  }

  @override
  final String id;
  @override
  final int version;
  final FastingType? type;
  final int? targetSeconds;
  final String? notes;
}

/// What the user's fasts add up to.
class FastingStats {
  const FastingStats({
    required this.totalFasts,
    required this.currentStreakDays,
    required this.longestStreakDays,
    required this.totalSeconds,
    required this.completionPercent,
    this.averageSeconds,
  });

  factory FastingStats.fromJson(Map<String, dynamic> json) {
    return FastingStats(
      totalFasts: jsonRequiredInt(json['total_fasts'], 'total_fasts'),
      currentStreakDays: jsonRequiredInt(
        json['current_streak'],
        'current_streak',
      ),
      longestStreakDays: jsonRequiredInt(
        json['longest_streak'],
        'longest_streak',
      ),
      totalSeconds: jsonRequiredInt(
        json['total_fasting_seconds'],
        'total_fasting_seconds',
      ),
      completionPercent: jsonRequiredDouble(
        json['completion_rate'],
        'completion_rate',
      ),
      averageSeconds: jsonInt(json['avg_duration_seconds']),
    );
  }

  final int totalFasts;
  final int currentStreakDays;
  final int longestStreakDays;
  final int totalSeconds;
  final double completionPercent;

  /// `null` before the first fast that ended.
  final int? averageSeconds;
}
