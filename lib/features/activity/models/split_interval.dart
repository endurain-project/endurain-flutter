import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/features/activity/models/activity_type.dart';

/// Whether a [SplitInterval] closes a split on distance or on elapsed time.
enum SplitIntervalUnit {
  distance('distance'),
  time('time');

  const SplitIntervalUnit(this.apiValue);

  final String apiValue;

  static SplitIntervalUnit fromJson(Object? value) {
    return switch (value) {
      'time' => SplitIntervalUnit.time,
      _ => SplitIntervalUnit.distance,
    };
  }

  String toJson() => apiValue;
}

/// How long one split of a recording is, for one activity type.
///
/// The recording screen shows splits of this length and the spoken
/// announcements fire at the end of each one. Only the field matching [unit]
/// is meaningful; the other is retained so switching the segmented control in
/// settings does not lose the previously configured value. Both fields are
/// clamped to a sane, non-zero range so a corrupt or hand-edited preference
/// can never produce a zero or negative split, which would otherwise close a
/// split on every single location fix.
class SplitInterval {
  const SplitInterval({
    this.unit = SplitIntervalUnit.distance,
    this.distanceMeters = defaultDistanceMeters,
    this.timeSeconds = defaultTimeSeconds,
  });

  /// The split for [type] until the user stores one: 5 km or 5 mi for cycling
  /// types, 1 km or 1 mi for everything else.
  factory SplitInterval.defaultsFor(
    ActivityType type, {
    MeasurementSystem measurementSystem = MeasurementSystem.metric,
  }) {
    final distanceUnits = type.group == ActivityTypeGroup.cycling ? 5 : 1;
    final metersPerUnit = measurementSystem == MeasurementSystem.imperial
        ? UnitConversions.metersPerMile
        : UnitConversions.metersPerKilometer;
    return SplitInterval(distanceMeters: distanceUnits * metersPerUnit);
  }

  factory SplitInterval.fromJson(Object? json) {
    if (json is! Map) {
      return const SplitInterval();
    }
    final distance = json['distanceMeters'];
    final time = json['timeSeconds'];
    return SplitInterval(
      unit: SplitIntervalUnit.fromJson(json['unit']),
      distanceMeters:
          (distance is num ? distance.toDouble() : defaultDistanceMeters).clamp(
            minDistanceMeters,
            maxDistanceMeters,
          ),
      timeSeconds: (time is num ? time.toInt() : defaultTimeSeconds).clamp(
        minTimeSeconds,
        maxTimeSeconds,
      ),
    );
  }

  /// One kilometre, a sensible default for distance splits.
  static const double defaultDistanceMeters = 1000;

  /// Five minutes, a sensible default for time splits.
  static const int defaultTimeSeconds = 300;

  static const double minDistanceMeters = 100;
  static const double maxDistanceMeters = 50000;
  static const int minTimeSeconds = 60;
  static const int maxTimeSeconds = 3600;

  final SplitIntervalUnit unit;
  final double distanceMeters;
  final int timeSeconds;

  SplitInterval copyWith({
    SplitIntervalUnit? unit,
    double? distanceMeters,
    int? timeSeconds,
  }) {
    return SplitInterval(
      unit: unit ?? this.unit,
      distanceMeters: (distanceMeters ?? this.distanceMeters).clamp(
        minDistanceMeters,
        maxDistanceMeters,
      ),
      timeSeconds: (timeSeconds ?? this.timeSeconds).clamp(
        minTimeSeconds,
        maxTimeSeconds,
      ),
    );
  }

  Map<String, Object?> toJson() => {
    'unit': unit.toJson(),
    'distanceMeters': distanceMeters,
    'timeSeconds': timeSeconds,
  };

  @override
  bool operator ==(Object other) {
    return other is SplitInterval &&
        other.unit == unit &&
        other.distanceMeters == distanceMeters &&
        other.timeSeconds == timeSeconds;
  }

  @override
  int get hashCode => Object.hash(unit, distanceMeters, timeSeconds);
}
