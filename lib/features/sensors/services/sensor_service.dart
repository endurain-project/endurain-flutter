import 'dart:async';

import 'package:endurain/features/sensors/models/ble_sensor_device.dart';
import 'package:endurain/features/sensors/models/sensor_bluetooth_state.dart';
import 'package:endurain/features/sensors/models/sensor_connection_status.dart';
import 'package:endurain/features/sensors/models/sensor_measurement.dart';
import 'package:endurain/features/sensors/models/sensor_permission_result.dart';
import 'package:endurain/features/sensors/repositories/sensor_preferences_repository.dart';
import 'package:endurain/features/sensors/services/sensor_connection_adapter.dart';

/// App-lifetime coordinator for a single external sensor (a heart-rate strap,
/// power meter, or cadence sensor).
///
/// Wraps a [SensorConnectionAdapter] and adds the small amount of state the rest
/// of the app needs: the latest measurement, the current connection status, the
/// connected device, and a remembered device for reconnecting. One instance is
/// created per measurement (heart rate, power, cadence), each remembering its
/// device under a distinct preferences `rememberedKey`.
///
/// It is owned by the composition root so a live connection survives navigation between
/// screens. Route controllers observe it; they must not dispose it.
class SensorService {
  SensorService({
    required SensorConnectionAdapter adapter,
    required SensorPreferencesRepository preferences,
    required String rememberedKey,
    bool Function()? canAutoReconnect,
    List<Duration> reconnectDelays = defaultReconnectDelays,
  }) : assert(reconnectDelays.isNotEmpty),
       _adapter = adapter,
       _preferences = preferences,
       _rememberedKey = rememberedKey,
       _canAutoReconnect = canAutoReconnect ?? _alwaysAllowReconnect,
       _reconnectDelays = reconnectDelays {
    _statusSubscription = _adapter.connectionStatus.listen(_handleStatus);
    _measurementSubscription = _adapter.measurements.listen(_handleMeasurement);
    _bluetoothSubscription = _adapter.bluetoothState.listen(
      _handleBluetoothState,
    );
  }

  static bool _alwaysAllowReconnect() => true;

  /// Waits between automatic attempts to connect the remembered sensor. The
  /// first is short because a platform may not expose a paired sensor right
  /// after a cold launch. The last repeats until the sensor connects, the user
  /// disconnects or forgets it, or the service is disposed.
  static const List<Duration> defaultReconnectDelays = [
    Duration(seconds: 2),
    Duration(seconds: 5),
    Duration(seconds: 10),
    Duration(seconds: 30),
  ];

  final SensorConnectionAdapter _adapter;
  final SensorPreferencesRepository _preferences;
  final String _rememberedKey;

  /// Gate for automatic reconnection. Returns `false` while another owner (the
  /// native recorder during an Android recording) holds the sensor, so
  /// best-effort reconnect attempts never fight that handoff connection.
  final bool Function() _canAutoReconnect;

  final List<Duration> _reconnectDelays;

  /// The in-flight [autoConnectRemembered] / [tryReconnectRemembered] runs.
  /// Set synchronously, before the first await, so concurrent callers (cold
  /// launch, resume, Bluetooth becoming ready) join one attempt instead of
  /// tearing down each other's connection.
  Future<void>? _autoConnectFuture;
  Future<bool>? _reconnectFuture;

  /// Whether the user wants the sensor linked: set by a successful [connect]
  /// and by looking for the remembered sensor, cleared by [disconnect],
  /// [forget] and [dispose]. Only then does a failed attempt or a dropped link
  /// lead to another attempt.
  bool _keepLinked = false;
  Timer? _reconnectTimer;
  int _reconnectDelayIndex = 0;

  /// Identifies the latest [connect], automatic attempt or [disconnect], so
  /// what an earlier one still has to finish leaves the later one alone.
  int _linkRequest = 0;

  /// Whether the latest attempt was made automatically. The outcome of a single
  /// one is not reported: the search goes on.
  bool _isAutomaticAttempt = false;
  bool _disposed = false;

  final StreamController<SensorConnectionStatus> _statusController =
      StreamController<SensorConnectionStatus>.broadcast();
  final StreamController<SensorMeasurement> _measurementController =
      StreamController<SensorMeasurement>.broadcast();
  final StreamController<SensorBluetoothState> _bluetoothController =
      StreamController<SensorBluetoothState>.broadcast();

  StreamSubscription<SensorConnectionStatus>? _statusSubscription;
  StreamSubscription<SensorMeasurement>? _measurementSubscription;
  StreamSubscription<SensorBluetoothState>? _bluetoothSubscription;

  SensorConnectionStatus _status = SensorConnectionStatus.disconnected;
  SensorMeasurement? _latestMeasurement;
  BleSensorDevice? _connectedDevice;
  SensorBluetoothState _bluetoothState = SensorBluetoothState.unknown;

  /// The most recent connection status.
  SensorConnectionStatus get status => _status;

  /// The most recent measurement, or `null` before the first reading.
  SensorMeasurement? get latestMeasurement => _latestMeasurement;

  /// The device currently connected or being connected to, or `null`.
  BleSensorDevice? get connectedDevice => _connectedDevice;

  /// Whether a sensor is currently connected.
  bool get isConnected => _status == SensorConnectionStatus.connected;

  /// Connection status transitions.
  Stream<SensorConnectionStatus> get connectionStatus =>
      _statusController.stream;

  /// Live measurements from the connected sensor.
  Stream<SensorMeasurement> get measurements => _measurementController.stream;

  /// Host Bluetooth adapter state changes.
  Stream<SensorBluetoothState> get bluetoothState =>
      _bluetoothController.stream;

  /// Resolves the current Bluetooth adapter state once.
  Future<SensorBluetoothState> currentBluetoothState() =>
      _adapter.currentBluetoothState();

  /// Requests the runtime permissions needed to scan and connect.
  Future<SensorPermissionResult> ensurePermissions() =>
      _adapter.ensurePermissions();

  /// Scans for nearby sensors of this service's kind.
  Stream<List<BleSensorDevice>> scan({
    Duration timeout = const Duration(seconds: 15),
  }) => _adapter.scanForSensors(timeout: timeout);

  /// Stops an in-progress scan.
  Future<void> stopScan() => _adapter.stopScan();

  /// Connects to [device] and remembers it for future reconnects, replacing any
  /// automatic attempt.
  ///
  /// Rethrows if the connection attempt fails, in which case the device is not
  /// remembered.
  Future<void> connect(BleSensorDevice device) =>
      _link(device, _startLinkRequest(), isAutomatic: false);

  Future<void> _link(
    BleSensorDevice device,
    int request, {
    required bool isAutomatic,
  }) async {
    _isAutomaticAttempt = isAutomatic;
    _connectedDevice = device;
    if (!isAutomatic) {
      _setStatus(SensorConnectionStatus.connecting);
    } else if (_status != SensorConnectionStatus.failed) {
      // A failure the user caused stays visible while the search goes on.
      _setStatus(SensorConnectionStatus.reconnecting);
    }
    try {
      await _adapter.connect(device);
    } catch (_) {
      if (request == _linkRequest) {
        _connectedDevice = null;
        _scheduleReconnect();
      }
      rethrow;
    }
    _keepLinked = true;
    _reconnectDelayIndex = 0;
    await _preferences.saveRemembered(key: _rememberedKey, device: device);
  }

  /// Disconnects the active sensor without forgetting it.
  Future<void> disconnect() async {
    // Before the adapter reports `disconnected`, so this is not mistaken for a
    // dropped link.
    _keepLinked = false;
    _reconnectDelayIndex = 0;
    final request = _startLinkRequest();
    await _adapter.disconnect();
    if (request == _linkRequest) {
      _connectedDevice = null;
    }
  }

  /// Takes over from the attempt that is running or waiting, if any.
  int _startLinkRequest() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectFuture = null;
    return ++_linkRequest;
  }

  /// Returns the remembered sensor, if any.
  Future<BleSensorDevice?> rememberedDevice() =>
      _preferences.getRemembered(key: _rememberedKey);

  /// Whether a sensor has been paired and remembered.
  Future<bool> hasRememberedDevice() async =>
      await _preferences.getRemembered(key: _rememberedKey) != null;

  /// Disconnects and clears the remembered sensor.
  Future<void> forget() async {
    await disconnect();
    await _preferences.clearRemembered(key: _rememberedKey);
  }

  /// Looks for the remembered sensor, starting with an attempt right away.
  ///
  /// While attempts fail, more follow after [defaultReconnectDelays] until the
  /// sensor connects or the user disconnects or forgets it. They pause while
  /// Bluetooth is not ready; becoming ready starts the next one.
  ///
  /// Returns whether an attempt was made. A call made while one is already in
  /// flight joins it and returns its result. No-ops (returning `false`) when a
  /// sensor is already connected or the user is connecting one, nothing is
  /// remembered, or Bluetooth is not ready. Never throws.
  Future<bool> tryReconnectRemembered() {
    final inFlight = _reconnectFuture;
    if (inFlight != null) {
      return inFlight;
    }
    if (_disposed ||
        !_canAutoReconnect() ||
        _status == SensorConnectionStatus.connected ||
        _status == SensorConnectionStatus.connecting) {
      return Future<bool>.value(false);
    }
    final attempt = _reconnectRemembered(_startLinkRequest());
    _reconnectFuture = attempt;
    return attempt.whenComplete(() {
      if (identical(_reconnectFuture, attempt)) {
        _reconnectFuture = null;
      }
    });
  }

  Future<bool> _reconnectRemembered(int request) async {
    final BleSensorDevice? remembered;
    final bool isBluetoothReady;
    try {
      remembered = await _preferences.getRemembered(key: _rememberedKey);
      // The state can turn ready, and be reported, while it is being read.
      isBluetoothReady =
          await _adapter.currentBluetoothState() ==
              SensorBluetoothState.ready ||
          _bluetoothState == SensorBluetoothState.ready;
    } catch (_) {
      // Storage or adapter unavailable: a search under way tries again later.
      if (request == _linkRequest) {
        _scheduleReconnect();
      }
      return false;
    }
    if (request != _linkRequest || remembered == null || !isBluetoothReady) {
      return false;
    }
    _keepLinked = true;
    try {
      await _link(remembered, request, isAutomatic: true);
    } catch (_) {
      // Best-effort: _link has scheduled the next attempt.
    }
    return true;
  }

  /// Best-effort automatic reconnect for app/screen open.
  ///
  /// Activates the Bluetooth stack — requesting permission is a no-op when it
  /// was already granted for a previously-paired sensor — and looks for the
  /// remembered sensor. Unlike [tryReconnectRemembered] it does not require the
  /// adapter to already report ready: activating the stack is what transitions
  /// iOS to ready, after which the ready-triggered reconnect (or the immediate
  /// attempt below) establishes the link without the user visiting the Sensors
  /// screen. A no-op when nothing is remembered or a link already exists.
  ///
  /// A call made while a run is already in flight joins it.
  Future<void> autoConnectRemembered() {
    final inFlight = _autoConnectFuture;
    if (inFlight != null) {
      return inFlight;
    }
    if (!_canAutoReconnect() ||
        _status == SensorConnectionStatus.connected ||
        _status == SensorConnectionStatus.connecting) {
      return Future<void>.value();
    }
    final run = _autoConnectRemembered();
    _autoConnectFuture = run;
    return run.whenComplete(() {
      if (identical(_autoConnectFuture, run)) {
        _autoConnectFuture = null;
      }
    });
  }

  Future<void> _autoConnectRemembered() async {
    if (await _preferences.getRemembered(key: _rememberedKey) == null) {
      return;
    }
    try {
      await _adapter.ensurePermissions();
    } catch (_) {
      // Best-effort activation; the attempt below still runs.
    }
    await tryReconnectRemembered();
  }

  /// Schedules the next automatic attempt, backing off through
  /// [_reconnectDelays].
  void _scheduleReconnect() {
    if (_disposed || !_keepLinked || !_canAutoReconnect()) {
      return;
    }
    final delay = _reconnectDelays[_reconnectDelayIndex];
    if (_reconnectDelayIndex < _reconnectDelays.length - 1) {
      _reconnectDelayIndex++;
    }
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(delay, () => unawaited(tryReconnectRemembered()));
  }

  Future<void> dispose() async {
    _disposed = true;
    _keepLinked = false;
    _startLinkRequest();
    await _statusSubscription?.cancel();
    await _measurementSubscription?.cancel();
    await _bluetoothSubscription?.cancel();
    await _statusController.close();
    await _measurementController.close();
    await _bluetoothController.close();
    await _adapter.dispose();
  }

  void _handleStatus(SensorConnectionStatus status) {
    if (_isAutomaticAttempt &&
        (status == SensorConnectionStatus.connecting ||
            status == SensorConnectionStatus.failed)) {
      return;
    }
    final wasConnected = isConnected;
    _setStatus(status);
    // A link the user did not end (out of range, sensor slept, radio glitch):
    // the adapter only reports it, so look for the sensor from here.
    if (status == SensorConnectionStatus.disconnected && wasConnected) {
      _reconnectDelayIndex = 0;
      _scheduleReconnect();
    }
  }

  void _setStatus(SensorConnectionStatus status) {
    _status = status;
    if (status == SensorConnectionStatus.disconnected ||
        status == SensorConnectionStatus.failed) {
      _latestMeasurement = null;
    }
    if (!_statusController.isClosed) {
      _statusController.add(status);
    }
  }

  void _handleMeasurement(SensorMeasurement measurement) {
    _latestMeasurement = measurement;
    if (!_measurementController.isClosed) {
      _measurementController.add(measurement);
    }
  }

  void _handleBluetoothState(SensorBluetoothState state) {
    final previous = _bluetoothState;
    _bluetoothState = state;
    if (!_bluetoothController.isClosed) {
      _bluetoothController.add(state);
    }
    // Re-establish a remembered connection as soon as Bluetooth becomes ready
    // again (the user re-enabled it, or it powered up shortly after launch).
    if (state == SensorBluetoothState.ready &&
        previous != SensorBluetoothState.ready) {
      unawaited(tryReconnectRemembered());
    }
  }
}
