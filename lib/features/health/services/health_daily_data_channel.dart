import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_night.dart';
import 'package:flutter/services.dart';
import 'package:health/health.dart';

/// Channel name, methods and keys shared with `HealthDailyDataChannel.kt` and
/// `HealthDailyDataChannel.swift`, pinned by
/// test/fixtures/health_daily_data.json. Errors have the codes of the `health`
/// plugin.
class HealthDailyDataChannelContract {
  const HealthDailyDataChannelContract._();

  static const String channelName = 'endurain/health_daily_data';

  /// Replies the step total of every local day from [keyStartDay] to
  /// [keyEndDay] that has one, by day (`yyyy-mm-dd`).
  static const String stepTotals = 'stepTotals';

  /// Replies the heart rate of each of [keyNights], in order; null for a
  /// night without one.
  static const String heartRates = 'heartRates';

  /// Replies when the oldest data of [keyKinds] starts, or null.
  static const String earliestSampleStart = 'earliestSampleStart';

  /// Replies when the history the user lets the app read starts, by kind,
  /// without those nothing limits. iOS only.
  static const String readableHistoryStarts = 'readableHistoryStarts';

  static const String keyStartDay = 'startDay';
  static const String keyEndDay = 'endDay';
  static const String keyNights = 'nights';
  static const String keySources = 'sources';
  static const String keyStartMs = 'startMs';
  static const String keyEndMs = 'endMs';
  static const String keyAverage = 'average';
  static const String keyLowest = 'lowest';
  static const String keyHighest = 'highest';
  static const String keyKinds = 'kinds';
}

/// Reads the daily health data the `health` plugin cannot give: step totals of
/// calendar days, which are not all 24 hours long, the heart rate of a night
/// by app, and where the stored data begins.
///
/// Throws a [HealthException], like the plugin.
class HealthDailyDataChannel {
  const HealthDailyDataChannel({
    MethodChannel channel = const MethodChannel(
      HealthDailyDataChannelContract.channelName,
    ),
  }) : _channel = channel;

  final MethodChannel _channel;

  /// The health store's step total of each day from [first] to [last] that has
  /// one.
  Future<Map<CalendarDay, int>> stepTotals(
    CalendarDay first,
    CalendarDay last,
  ) async {
    final reply = await _invoke<Map<Object?, Object?>>(
      HealthDailyDataChannelContract.stepTotals,
      {
        HealthDailyDataChannelContract.keyStartDay: '$first',
        HealthDailyDataChannelContract.keyEndDay: '$last',
      },
    );
    return {
      for (final MapEntry(:key, :value) in (reply ?? const {}).entries)
        if ((CalendarDay.tryParse(key), value) case (
          final day?,
          final num steps,
        ))
          day: steps.round(),
    };
  }

  /// The heart rate of each of [nights], as its own app or device measured it.
  Future<List<HealthNightHeartRate?>> heartRates(
    List<HealthNight> nights,
  ) async {
    if (nights.isEmpty) return const [];
    final reply = await _invoke<List<Object?>>(
      HealthDailyDataChannelContract.heartRates,
      {
        HealthDailyDataChannelContract.keyNights: [
          for (final night in nights)
            {
              HealthDailyDataChannelContract.keySources: [night.sourceId],
              HealthDailyDataChannelContract.keyStartMs:
                  night.start.millisecondsSinceEpoch,
              HealthDailyDataChannelContract.keyEndMs:
                  night.end.millisecondsSinceEpoch,
            },
        ],
      },
    );
    return [
      for (final heartRate in reply ?? const <Object?>[])
        switch (heartRate) {
          {
            HealthDailyDataChannelContract.keyAverage: final num average,
            HealthDailyDataChannelContract.keyLowest: final num lowest,
            HealthDailyDataChannelContract.keyHighest: final num highest,
          } =>
            (
              average: average.toDouble(),
              lowest: lowest.toDouble(),
              highest: highest.toDouble(),
            ),
          _ => null,
        },
    ];
  }

  /// When the oldest data of [kinds] starts, or `null` without any.
  Future<DateTime?> earliestSampleStart(Set<HealthMetricKind> kinds) async {
    final milliseconds = await _invoke<int>(
      HealthDailyDataChannelContract.earliestSampleStart,
      {
        HealthDailyDataChannelContract.keyKinds: [
          for (final kind in kinds) kind.name,
        ],
      },
    );
    return milliseconds == null ? null : _instant(milliseconds);
  }

  /// When the history of each kind the user lets the app read starts, without
  /// those nothing limits. iOS only.
  Future<Map<HealthMetricKind, DateTime>> readableHistoryStarts() async {
    final reply = await _invoke<Map<Object?, Object?>>(
      HealthDailyDataChannelContract.readableHistoryStarts,
    );
    return {
      for (final kind in HealthMetricKind.values)
        if (reply?[kind.name] case final int milliseconds)
          kind: _instant(milliseconds),
    };
  }

  static DateTime _instant(int milliseconds) =>
      DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true);

  Future<T?> _invoke<T>(String method, [Object? arguments]) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on PlatformException catch (error) {
      throw HealthPlatformException(null, error);
    }
  }
}
