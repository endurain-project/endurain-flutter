import 'dart:convert';

import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/split_interval.dart';

/// Persisted split preferences: the [SplitInterval] of each [ActivityType].
///
/// Immutable: every mutation returns a new instance, matching the other
/// settings models in this app.
class SplitSettings {
  const SplitSettings({
    Map<ActivityType, SplitInterval> intervalsByActivityType = const {},
  }) : _intervalsByActivityType = intervalsByActivityType;

  /// Parses a value previously produced by [toJsonString]. Falls back to the
  /// defaults for `null`, empty or malformed input so a corrupt preference
  /// never blocks recording.
  factory SplitSettings.fromJsonString(String? source) {
    if (source == null || source.isEmpty) {
      return const SplitSettings();
    }
    try {
      final decoded = jsonDecode(source);
      final rawIntervals = decoded is Map ? decoded['intervals'] : null;
      if (rawIntervals is! Map) {
        return const SplitSettings();
      }
      return SplitSettings(
        intervalsByActivityType: {
          for (final entry in rawIntervals.entries)
            ActivityType.fromApiValue(entry.key as String?):
                SplitInterval.fromJson(entry.value),
        },
      );
    } on FormatException {
      return const SplitSettings();
    }
  }

  final Map<ActivityType, SplitInterval> _intervalsByActivityType;

  /// The configured split for [type], or the default when the user has never
  /// customized it.
  SplitInterval intervalFor(
    ActivityType type, {
    MeasurementSystem measurementSystem = MeasurementSystem.metric,
  }) {
    return _intervalsByActivityType[type] ??
        SplitInterval.defaultsFor(type, measurementSystem: measurementSystem);
  }

  /// The split the user explicitly configured for [type], or `null` when they
  /// never have.
  ///
  /// Unlike [intervalFor] this never substitutes a default, so callers can
  /// distinguish "stored, and equal to the metric default" from "never stored,
  /// so the measurement-system-dependent default still applies".
  SplitInterval? storedIntervalFor(ActivityType type) =>
      _intervalsByActivityType[type];

  /// Returns a copy with [type]'s split replaced by [interval].
  SplitSettings withInterval(ActivityType type, SplitInterval interval) {
    return SplitSettings(
      intervalsByActivityType: {..._intervalsByActivityType, type: interval},
    );
  }

  String toJsonString() {
    return jsonEncode({
      'intervals': {
        for (final entry in _intervalsByActivityType.entries)
          entry.key.apiValue: entry.value.toJson(),
      },
    });
  }
}
