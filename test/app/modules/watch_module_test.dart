import 'package:endurain/app/modules/watch_module.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
import 'package:endurain/features/activity/models/favorite_activity_types.dart';
import 'package:endurain/features/activity/models/split_interval.dart';
import 'package:endurain/features/activity/models/split_settings.dart';
import 'package:endurain/features/activity/services/movement_auto_pause_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the watch apps get the phone auto-pause choice and delay', () {
    final settings = WatchModule.watchSettingsFor(
      const MovementAutoPauseConfig(
        enabled: true,
        pauseDelay: Duration(seconds: 15),
      ),
      MeasurementSystem.metric,
      const SplitSettings(),
      FavoriteActivityTypes.defaults,
      null,
    );

    expect(settings.autoPauseEnabled, isTrue);
    expect(settings.autoPauseDelaySeconds, 15);
  });

  test('the watch apps get the units the phone app shows', () {
    final settings = WatchModule.watchSettingsFor(
      const MovementAutoPauseConfig(),
      MeasurementSystem.imperial,
      const SplitSettings(),
      FavoriteActivityTypes.defaults,
      null,
    );

    expect(settings.measurementSystem, MeasurementSystem.imperial);
  });

  test('the watch apps get the split of every activity type', () {
    const timeSplit = SplitInterval(
      unit: SplitIntervalUnit.time,
      timeSeconds: 600,
    );
    final settings = WatchModule.watchSettingsFor(
      const MovementAutoPauseConfig(),
      MeasurementSystem.imperial,
      const SplitSettings().withInterval(ActivityType.run, timeSplit),
      FavoriteActivityTypes.defaults,
      null,
    );

    expect(
      settings.splitIntervals.keys,
      ActivityType.values.map((type) => type.apiValue),
    );
    expect(settings.splitIntervals['run'], timeSplit.toJson());
    // A type never set takes its default in the phone's units.
    expect(
      settings.splitIntervals['ride'],
      SplitInterval.defaultsFor(
        ActivityType.ride,
        measurementSystem: MeasurementSystem.imperial,
      ).toJson(),
    );
  });

  test('the watch apps get the favorite activities in order', () {
    final settings = WatchModule.watchSettingsFor(
      const MovementAutoPauseConfig(),
      MeasurementSystem.metric,
      const SplitSettings(),
      FavoriteActivityTypes.defaults.withTypeAt(0, ActivityType.nordicSki),
      null,
    );

    expect(settings.favoriteActivityTypes, [
      'nordic_ski',
      'ride',
      'walk',
      'hike',
    ]);
  });

  test('the watch apps get the signed-in account', () {
    const account = ConnectionProfile(
      id: 'https://a.test#me',
      origin: 'https://a.test',
      kind: ConnectionKind.selfHosted,
    );

    final settings = WatchModule.watchSettingsFor(
      const MovementAutoPauseConfig(),
      MeasurementSystem.metric,
      const SplitSettings(),
      FavoriteActivityTypes.defaults,
      account,
    );

    expect(settings.account, same(account));
  });
}
