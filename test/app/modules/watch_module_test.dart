import 'package:endurain/app/modules/watch_module.dart';
import 'package:endurain/core/models/measurement_system.dart';
import 'package:endurain/features/activity/models/activity_type.dart';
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
    );

    expect(settings.autoPauseEnabled, isTrue);
    expect(settings.autoPauseDelaySeconds, 15);
  });

  test('the watch apps get the units the phone app shows', () {
    final settings = WatchModule.watchSettingsFor(
      const MovementAutoPauseConfig(),
      MeasurementSystem.imperial,
      const SplitSettings(),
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
}
