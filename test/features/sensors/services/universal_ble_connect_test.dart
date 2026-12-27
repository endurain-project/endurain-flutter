import 'package:endurain/features/sensors/models/ble_sensor_device.dart';
import 'package:endurain/features/sensors/models/sensor_connection_status.dart';
import 'package:endurain/features/sensors/services/sensor_profile.dart';
import 'package:endurain/features/sensors/services/universal_ble_sensor_connection_adapter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ble/universal_ble.dart';

/// Only the connection surface of the platform is faked. A device links up, or
/// reports that it did not, when the test calls [updateConnection].
class _FakePlatform extends UniversalBlePlatform {
  final List<String> disconnectCalls = [];

  @override
  Future<void> connect(
    String deviceId, {
    Duration? connectionTimeout,
    bool autoConnect = false,
    ConnectionPlatformConfig? platformConfig,
  }) async {}

  @override
  Future<void> disconnect(String deviceId) async =>
      disconnectCalls.add(deviceId);

  /// Android reports a device that is still connecting as disconnected.
  @override
  Future<BleConnectionState> getConnectionState(String deviceId) async =>
      BleConnectionState.disconnected;

  @override
  Future<List<BleService>> discoverServices(
    String deviceId,
    bool withDescriptors, {
    DiscoverServicesPlatformConfig? platformConfig,
  }) async {
    final profile = SensorProfiles.heartRate.first;
    return [
      BleService(profile.serviceUuid, [
        BleCharacteristic(
          profile.measurementCharacteristicUuid,
          const [],
          const [],
        ),
      ]),
    ];
  }

  // Turning notifications on and off always works.
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

void main() {
  const first = BleSensorDevice(id: 'first', name: 'Old strap');
  const second = BleSensorDevice(id: 'second', name: 'New strap');

  late _FakePlatform platform;
  late UniversalBleSensorConnectionAdapter adapter;
  late List<SensorConnectionStatus> statuses;

  setUp(() {
    platform = _FakePlatform();
    UniversalBle.setInstance(platform);
    adapter = UniversalBleSensorConnectionAdapter(
      profiles: SensorProfiles.heartRate,
    );
    statuses = [];
    adapter.connectionStatus.listen(statuses.add);
  });

  tearDown(() => adapter.dispose());

  test('an attempt that fails ends the connection it started', () async {
    final attempt = expectLater(adapter.connect(first), throwsException);
    await pumpEventQueue();
    platform.updateConnection(first.id, false);
    await attempt;

    expect(statuses, [
      SensorConnectionStatus.connecting,
      SensorConnectionStatus.failed,
    ]);
    expect(platform.disconnectCalls, [first.id]);
  });

  test('a replaced attempt leaves the newer connection alone', () async {
    final replaced = expectLater(adapter.connect(first), throwsException);
    await pumpEventQueue();
    final current = adapter.connect(second);
    await pumpEventQueue();
    platform.updateConnection(second.id, true);
    await current;

    // The platform reports the end of the replaced attempt only now.
    platform.updateConnection(first.id, false);
    await replaced;
    await pumpEventQueue();

    expect(statuses, [
      SensorConnectionStatus.connecting,
      SensorConnectionStatus.connecting,
      SensorConnectionStatus.connected,
    ]);
    expect(platform.disconnectCalls, [first.id]);
  });

  test('a disconnect during an attempt is the last thing reported', () async {
    final attempt = expectLater(adapter.connect(first), throwsA(anything));
    await pumpEventQueue();
    await adapter.disconnect();

    // The link came up just before the platform handled the disconnect.
    platform.updateConnection(first.id, true);
    await attempt;
    await pumpEventQueue();

    expect(statuses, [
      SensorConnectionStatus.connecting,
      SensorConnectionStatus.disconnected,
    ]);
  });
}
