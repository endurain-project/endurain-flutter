import 'dart:async';
import 'dart:typed_data';

import 'package:endurain/features/sensors/models/ble_sensor_device.dart';
import 'package:endurain/features/sensors/models/sensor_bluetooth_state.dart';
import 'package:endurain/features/sensors/models/sensor_connection_status.dart';
import 'package:endurain/features/sensors/models/sensor_measurement.dart';
import 'package:endurain/features/sensors/models/sensor_permission_result.dart';
import 'package:endurain/features/sensors/services/sensor_connection_adapter.dart';
import 'package:endurain/features/sensors/services/sensor_measurement_decoder.dart';
import 'package:endurain/features/sensors/services/sensor_profile.dart';
import 'package:universal_ble/universal_ble.dart';

/// [SensorConnectionAdapter] backed by `universal_ble` (BSD-3-Clause, no Google
/// Play Services, F-Droid compatible).
///
/// This is the concrete BLE boundary for cycling/running sensors. It keeps all
/// plugin types contained here so nothing else in the app imports the Bluetooth
/// stack, and it requests the runtime BLE permissions itself. An instance is
/// constructed for one measurement's [SensorProfile]s (power, or cadence): it
/// scans for any of their services and, on connect, subscribes to whichever
/// profile the device actually exposes.
class UniversalBleSensorConnectionAdapter implements SensorConnectionAdapter {
  UniversalBleSensorConnectionAdapter({required List<SensorProfile> profiles})
    : assert(profiles.isNotEmpty),
      _profiles = List<SensorProfile>.unmodifiable(profiles);

  final List<SensorProfile> _profiles;

  static const Duration _connectTimeout = Duration(seconds: 20);

  final StreamController<SensorConnectionStatus> _statusController =
      StreamController<SensorConnectionStatus>.broadcast();
  final StreamController<SensorMeasurement> _measurementController =
      StreamController<SensorMeasurement>.broadcast();

  String? _deviceId;
  String? _serviceUuid;
  String? _characteristicUuid;
  StreamSubscription<bool>? _connectionSubscription;
  StreamSubscription<Uint8List>? _valueSubscription;

  /// Identifies the latest [connect] or [disconnect], so an attempt it replaced
  /// neither reports a status nor ends the newer connection when it finishes.
  int _request = 0;

  @override
  Stream<SensorConnectionStatus> get connectionStatus =>
      _statusController.stream;

  @override
  Stream<SensorMeasurement> get measurements => _measurementController.stream;

  @override
  Stream<SensorBluetoothState> get bluetoothState =>
      UniversalBle.availabilityStream.map(_mapAvailability);

  @override
  Future<SensorBluetoothState> currentBluetoothState() async {
    return _mapAvailability(await UniversalBle.getBluetoothAvailabilityState());
  }

  @override
  Future<SensorPermissionResult> ensurePermissions() async {
    try {
      await UniversalBle.requestPermissions();
    } catch (_) {
      // The plugin throws when the user refuses a runtime permission.
      return SensorPermissionResult.denied;
    }
    try {
      return SensorPermissionResult.fromBluetoothState(
        await currentBluetoothState(),
      );
    } catch (_) {
      return SensorPermissionResult.unavailable;
    }
  }

  @override
  Stream<List<BleSensorDevice>> scanForSensors({
    Duration timeout = const Duration(seconds: 15),
  }) {
    late final StreamController<List<BleSensorDevice>> controller;
    StreamSubscription<BleDevice>? scanSubscription;
    Timer? timeoutTimer;
    var cancelled = false;
    var scanStarted = false;
    final discovered = <String, BleSensorDevice>{};

    Future<void> beginScan() async {
      scanSubscription = UniversalBle.scanStream.listen((device) {
        if (controller.isClosed) {
          return;
        }
        discovered[device.deviceId] = BleSensorDevice(
          id: device.deviceId,
          name: device.name ?? '',
          rssi: device.rssi,
        );
        final devices = discovered.values.toList(growable: false)
          ..sort((a, b) => (b.rssi ?? -1000).compareTo(a.rssi ?? -1000));
        controller.add(devices);
      }, onError: controller.addError);
      try {
        await UniversalBle.startScan(
          scanFilter: ScanFilter(
            withServices: _profiles
                .map((profile) => profile.serviceUuid)
                .toList(growable: false),
          ),
        );
      } catch (error, stackTrace) {
        if (!controller.isClosed) {
          controller.addError(error, stackTrace);
          await controller.close();
        }
        return;
      }
      scanStarted = true;
      if (cancelled) {
        // The listener went away while the scan was starting; onCancel's
        // stopScan may have run before the scan began, so stop it here.
        await stopScan().catchError((Object _) {});
        return;
      }
      // universal_ble scans until stopped, so end the stream after [timeout] so
      // listeners can reset their "scanning" state. A closed controller does
      // not run onCancel, so stop the scan and drop the subscription here.
      timeoutTimer = Timer(timeout, () {
        unawaited(scanSubscription?.cancel());
        unawaited(stopScan().catchError((Object _) {}));
        if (!controller.isClosed) {
          unawaited(controller.close());
        }
      });
    }

    controller = StreamController<List<BleSensorDevice>>(
      onListen: beginScan,
      onCancel: () async {
        cancelled = true;
        timeoutTimer?.cancel();
        await scanSubscription?.cancel();
        // While startScan is still queued, stopScan would wait behind it and
        // stall this cancel; beginScan stops the scan itself once it starts.
        if (scanStarted) {
          await stopScan();
        }
      },
    );
    return controller.stream;
  }

  @override
  Future<void> stopScan() async {
    if (await UniversalBle.isScanning()) {
      await UniversalBle.stopScan();
    }
  }

  @override
  Future<void> connect(BleSensorDevice device) async {
    final request = ++_request;
    await _teardownConnection();
    _checkCurrent(request);
    final deviceId = device.id;
    _deviceId = deviceId;
    _emitStatus(SensorConnectionStatus.connecting);

    _connectionSubscription = UniversalBle.connectionStream(deviceId).listen((
      isConnected,
    ) {
      if (!isConnected && _deviceId == deviceId && _valueSubscription != null) {
        // The link dropped after we had subscribed; surface the loss.
        _emitStatus(SensorConnectionStatus.disconnected);
      }
    });

    try {
      await UniversalBle.connect(deviceId, timeout: _connectTimeout);
      _checkCurrent(request);
      await _subscribeToMeasurements(deviceId, request);
      _checkCurrent(request);
      _emitStatus(SensorConnectionStatus.connected);
    } catch (error) {
      if (request == _request) {
        _emitStatus(SensorConnectionStatus.failed);
        await _teardownConnection();
      }
      rethrow;
    }
  }

  void _checkCurrent(int request) {
    if (request != _request) {
      throw StateError('Replaced by a newer connect or disconnect');
    }
  }

  @override
  Future<void> disconnect() async {
    final request = ++_request;
    await _teardownConnection();
    if (request == _request) {
      _emitStatus(SensorConnectionStatus.disconnected);
    }
  }

  @override
  Future<void> dispose() async {
    _request++;
    await _teardownConnection();
    await _statusController.close();
    await _measurementController.close();
  }

  Future<void> _subscribeToMeasurements(String deviceId, int request) async {
    final services = await UniversalBle.discoverServices(deviceId);
    _checkCurrent(request);

    // Pick the first supported profile the device actually exposes (a cadence
    // adapter may support both CSC and RSC; a device advertises one of them).
    for (final profile in _profiles) {
      final service = _firstOrNull(
        services,
        (candidate) => _uuidEquals(candidate.uuid, profile.serviceUuid),
      );
      if (service == null) {
        continue;
      }
      final characteristic = _firstOrNull(
        service.characteristics,
        (candidate) =>
            _uuidEquals(candidate.uuid, profile.measurementCharacteristicUuid),
      );
      if (characteristic == null) {
        continue;
      }

      _serviceUuid = service.uuid;
      _characteristicUuid = characteristic.uuid;
      final decoder = profile.createDecoder();

      _valueSubscription = UniversalBle.characteristicValueStream(
        deviceId,
        characteristic.uuid,
      ).listen((data) => _onValue(decoder, data));

      await UniversalBle.subscribeNotifications(
        deviceId,
        service.uuid,
        characteristic.uuid,
      );
      return;
    }

    throw StateError('No supported sensor profile found on device');
  }

  void _onValue(SensorMeasurementDecoder decoder, List<int> data) {
    if (_measurementController.isClosed) {
      return;
    }
    for (final measurement in decoder.decode(data, DateTime.now())) {
      _measurementController.add(measurement);
    }
  }

  Future<void> _teardownConnection() async {
    await _valueSubscription?.cancel();
    _valueSubscription = null;
    await _connectionSubscription?.cancel();
    _connectionSubscription = null;

    final deviceId = _deviceId;
    final serviceUuid = _serviceUuid;
    final characteristicUuid = _characteristicUuid;
    _deviceId = null;
    _serviceUuid = null;
    _characteristicUuid = null;

    if (deviceId != null) {
      if (serviceUuid != null && characteristicUuid != null) {
        try {
          await UniversalBle.unsubscribe(
            deviceId,
            serviceUuid,
            characteristicUuid,
          );
        } catch (_) {
          // Best-effort: a device that is already gone must not throw out of
          // teardown/dispose.
        }
      }
      try {
        await UniversalBle.disconnect(deviceId);
      } catch (_) {
        // Best-effort teardown.
      }
    }
  }

  void _emitStatus(SensorConnectionStatus status) {
    if (!_statusController.isClosed) {
      _statusController.add(status);
    }
  }

  SensorBluetoothState _mapAvailability(AvailabilityState state) {
    switch (state) {
      case AvailabilityState.poweredOn:
        return SensorBluetoothState.ready;
      case AvailabilityState.poweredOff:
      case AvailabilityState.resetting:
        return SensorBluetoothState.off;
      case AvailabilityState.unauthorized:
        return SensorBluetoothState.unauthorized;
      case AvailabilityState.unsupported:
        return SensorBluetoothState.unsupported;
      case AvailabilityState.unknown:
        return SensorBluetoothState.unknown;
    }
  }

  /// Compares two BLE UUIDs regardless of short (16-bit) vs long (128-bit) form.
  static bool _uuidEquals(String a, String b) =>
      BleUuidParser.string(a) == BleUuidParser.string(b);

  static T? _firstOrNull<T>(Iterable<T> items, bool Function(T) test) {
    for (final item in items) {
      if (test(item)) {
        return item;
      }
    }
    return null;
  }
}
