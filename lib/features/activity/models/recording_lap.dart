import 'package:endurain/core/utils/json_parsing.dart';

/// A Lap press during a recording: when it happened and the recording's
/// moving seconds at that moment.
///
/// The native recorder writes the marks into the active session (`laps` in
/// `session.json`), so a recovered recording keeps them. Lap N runs from mark
/// N-1 (or the start) to mark N (or Stop).
class RecordingLapMark {
  const RecordingLapMark({
    required this.at,
    required this.elapsedSeconds,
    this.distanceMeters,
  });

  final DateTime at;
  final int elapsedSeconds;

  /// The distance the watch measured at the press, if it had one. A phone
  /// mark never carries it; the phone uses it only for a workout without a
  /// route, as a workout with one takes lap distances from its filtered track.
  final double? distanceMeters;

  /// The mark as a session's `laps` entry; `distanceMeters` is written only
  /// when set.
  Map<String, Object?> toJson() => {
    'at': at.toUtcIso8601(),
    'elapsedSeconds': elapsedSeconds,
    if (distanceMeters != null) 'distanceMeters': distanceMeters,
  };

  /// The marks in a session's `laps` value. A value that is not a list is no
  /// marks; an entry without a valid `at` or a non-negative integer
  /// `elapsedSeconds` is skipped, as the native recorders do. A mark's
  /// `distanceMeters` is kept when it is a finite, non-negative number and is
  /// otherwise no distance, the mark staying
  /// (`test/fixtures/lap_mark_vectors.json`).
  static List<RecordingLapMark> listFromJson(Object? value) {
    if (value is! List) {
      return const [];
    }
    return List.unmodifiable([
      for (final entry in value)
        if (entry is Map) ?_fromJson(entry),
    ]);
  }

  static RecordingLapMark? _fromJson(Map<dynamic, dynamic> json) {
    final at = json['at'];
    final elapsedSeconds = json['elapsedSeconds'];
    if (at is! String || at.isEmpty || elapsedSeconds is! int) {
      return null;
    }
    final parsedAt = jsonDateTime(at);
    if (parsedAt == null || elapsedSeconds < 0) {
      return null;
    }
    final distance = jsonDouble(json['distanceMeters']);
    return RecordingLapMark(
      at: parsedAt,
      elapsedSeconds: elapsedSeconds,
      distanceMeters: distance != null && distance >= 0 ? distance : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RecordingLapMark &&
      other.at == at &&
      other.elapsedSeconds == elapsedSeconds &&
      other.distanceMeters == distanceMeters;

  @override
  int get hashCode => Object.hash(at, elapsedSeconds, distanceMeters);
}

/// One lap of a recording: its number from 1, when it started, its moving
/// time and the filtered distance covered in it.
class RecordingLap {
  const RecordingLap({
    required this.number,
    required this.startedAt,
    required this.durationSeconds,
    required this.distanceMeters,
  });

  final int number;
  final DateTime startedAt;
  final int durationSeconds;
  final double distanceMeters;

  /// The lap's average speed, or `null` for a lap without moving time.
  double? get averageSpeedMetersPerSecond =>
      durationSeconds > 0 ? distanceMeters / durationSeconds : null;

  /// The laps closed by [marks] followed by the one still running (or closed
  /// by Stop), or no laps when there is no mark.
  ///
  /// [markDistances] holds the recording's filtered distance at each mark,
  /// [totalSeconds] and [totalDistanceMeters] the recording's moving time and
  /// distance now, which bound the last lap.
  static List<RecordingLap> fromMarks({
    required DateTime startedAt,
    required List<RecordingLapMark> marks,
    required List<double> markDistances,
    required int totalSeconds,
    required double totalDistanceMeters,
  }) {
    if (marks.isEmpty) {
      return const [];
    }
    final laps = <RecordingLap>[];
    var lapStart = startedAt;
    var lapStartSeconds = 0;
    var lapStartDistance = 0.0;
    for (var index = 0; index <= marks.length; index++) {
      final isLast = index == marks.length;
      final endSeconds = isLast ? totalSeconds : marks[index].elapsedSeconds;
      final endDistance = isLast ? totalDistanceMeters : markDistances[index];
      laps.add(
        RecordingLap(
          number: index + 1,
          startedAt: lapStart,
          durationSeconds: _nonNegative(endSeconds - lapStartSeconds),
          distanceMeters: endDistance > lapStartDistance
              ? endDistance - lapStartDistance
              : 0,
        ),
      );
      if (!isLast) {
        lapStart = marks[index].at;
        lapStartSeconds = marks[index].elapsedSeconds;
        lapStartDistance = markDistances[index];
      }
    }
    return List.unmodifiable(laps);
  }

  static int _nonNegative(int value) => value < 0 ? 0 : value;
}
