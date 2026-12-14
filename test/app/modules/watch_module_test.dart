import 'package:endurain/app/modules/watch_module.dart';
import 'package:endurain/core/models/measurement_system.dart';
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
    );

    expect(settings.autoPauseEnabled, isTrue);
    expect(settings.autoPauseDelaySeconds, 15);
  });

  test('the watch apps get the units the phone app shows', () {
    final settings = WatchModule.watchSettingsFor(
      const MovementAutoPauseConfig(),
      MeasurementSystem.imperial,
    );

    expect(settings.measurementSystem, MeasurementSystem.imperial);
  });
}
