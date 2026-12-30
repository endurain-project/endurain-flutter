import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:flutter/foundation.dart';

/// The clock on the wall where a night was slept, which may be another time
/// zone than the phone's, and may have been changed during the night.
class NightClock {
  const NightClock._(this._start, this._end, this._middle);

  /// The clock [night] tells, or the phone's when it tells none.
  factory NightClock.of(SleepRecord? night) {
    // The stages may start a little after the sleep does, and end before it.
    final start = night?.startedAt ?? night?.stages.firstOrNull?.start;
    final end = night?.endedAt ?? night?.stages.lastOrNull?.end;
    final startOffset = _offset(night?.localStart, start);
    final endOffset = _offset(night?.localEnd, end);
    if (start == null ||
        end == null ||
        (startOffset == null && endOffset == null)) {
      return const NightClock._(null, null, null);
    }
    final atStart = startOffset ?? endOffset!;
    final atEnd = endOffset ?? startOffset!;
    final isPhones =
        atStart == start.toLocal().timeZoneOffset &&
        atEnd == end.toLocal().timeZoneOffset;
    return isPhones
        ? const NightClock._(null, null, null)
        : NightClock._(atStart, atEnd, start.add(end.difference(start) ~/ 2));
  }

  /// Every zone's offset is a multiple of this.
  static const int _offsetStepMinutes = 15;

  /// What the clock is ahead of UTC when the night starts and when it ends;
  /// `null` for the phone's own clock, which knows when it changes.
  final Duration? _start;
  final Duration? _end;

  /// Halfway through the night, where the offset is taken to change.
  final DateTime? _middle;

  static Duration? _offset(DateTime? clock, DateTime? instant) {
    if (clock == null || instant == null) return null;
    final minutes = clock.difference(instant).inMinutes;
    return Duration(
      minutes: (minutes / _offsetStepMinutes).round() * _offsetStepMinutes,
    );
  }

  /// What the clock showed at [instant].
  DateTime at(DateTime instant) => switch ((_start, _end, _middle)) {
    (final start?, final end?, final middle?) => instant.toUtc().add(
      instant.isAfter(middle) ? end : start,
    ),
    _ => instant.toLocal(),
  };

  /// When the clock showed [clock] as the night started. Of a time it showed
  /// twice, the first.
  DateTime startInstant(DateTime clock) => switch ((_start, _end, _middle)) {
    (final start?, final end?, final middle?) =>
      clock.subtract(start).isAfter(middle)
          ? clock.subtract(end)
          : clock.subtract(start),
    _ => _phoneInstant(clock),
  };

  /// When the clock showed [clock] as the night ended. Of a time it showed
  /// twice, the second.
  DateTime endInstant(DateTime clock) => switch ((_start, _end, _middle)) {
    (final start?, final end?, final middle?) =>
      clock.subtract(end).isAfter(middle)
          ? clock.subtract(end)
          : clock.subtract(start),
    _ => lastShowing(
      _phoneInstant(clock),
      (instant) => instant.toLocal().timeZoneOffset,
    ),
  };

  /// The last instant at which a clock, [offsetAt] ahead of UTC, shows what it
  /// shows at [instant]. Once it is put back it shows some times again.
  @visibleForTesting
  static DateTime lastShowing(
    DateTime instant,
    Duration Function(DateTime instant) offsetAt,
  ) {
    // No clock is put back by more than this.
    final later = offsetAt(instant.add(const Duration(hours: 3)));
    final again = instant.add(offsetAt(instant) - later);
    return again.isAfter(instant) && offsetAt(again) == later ? again : instant;
  }

  static DateTime _phoneInstant(DateTime clock) => DateTime(
    clock.year,
    clock.month,
    clock.day,
    clock.hour,
    clock.minute,
  ).toUtc();
}
