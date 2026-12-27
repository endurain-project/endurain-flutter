import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:endurain/features/watch/models/watch_link_status.dart';
import 'package:endurain/features/watch/models/watch_session_handoff.dart';
import 'package:endurain/features/watch/models/watch_settings.dart';
import 'package:endurain/features/watch/models/watch_transport_event.dart';
import 'package:endurain/features/watch/services/watch_transport_adapter.dart';
import 'package:flutter/services.dart';

/// Channel names, method/event identifiers, and error codes shared with the
/// native watch transports (Wearable Data Layer on Android, WatchConnectivity
/// on iOS).
///
/// Mirrors the shape of `NativeActivityRecorderChannelContract` so both native
/// bridges follow one convention.
class WatchTransportChannelContract {
  const WatchTransportChannelContract._();

  /// Schema version for method arguments and event payloads. The native
  /// channel handlers ship in the same app build, so they reject any other
  /// version with an `unsupported_version` error; the handoffs they pass on
  /// follow the version rule in [WatchSessionHandoff].
  static const int payloadVersion = WatchSessionHandoff.currentPayloadVersion;

  static const String methodChannelName = 'endurain/watch_transport/methods';
  static const String eventChannelName = 'endurain/watch_transport/events';

  // Method names.
  static const String linkStatus = 'linkStatus';

  /// Returns the paths of the files in the inbox, oldest first. Dart reads
  /// them itself: a session can be too large for the native side to parse and
  /// send in the memory Android gives an app.
  static const String pendingHandoffs = 'pendingHandoffs';
  static const String acknowledgeHandoff = 'acknowledgeHandoff';

  /// Empties the inbox, whether or not this app version can read a session
  /// in it, and acknowledges each to the watch.
  static const String discardHandoffs = 'discardHandoffs';
  static const String publishSettings = 'publishSettings';

  // Method argument keys.
  static const String argVersion = 'version';
  static const String argSessionId = 'sessionId';
  static const String argAutoPauseEnabled = 'autoPauseEnabled';
  static const String argAutoPauseDelaySeconds = 'autoPauseDelaySeconds';

  /// `metric` or `imperial`, as the Dart `MeasurementSystem` names them. An
  /// optional key: a watch app that does not know it reads the rest of the
  /// settings, so it needs no new [payloadVersion].
  static const String argMeasurementSystem = 'measurementSystem';

  /// A JSON object from activity type API value to `SplitInterval.toJson`,
  /// sent as a string so both watch links carry it as is. Optional, like
  /// [argMeasurementSystem].
  static const String argSplitIntervals = 'splitIntervals';

  /// A JSON array of the API values of the favorite activity types, sent as
  /// a string like [argSplitIntervals]. Optional, like
  /// [argMeasurementSystem].
  static const String argFavoriteActivityTypes = 'favoriteActivityTypes';

  /// The origin and profile id of the account signed in on the phone, which
  /// a watch workout started now belongs to (the session's
  /// `connectionOrigin` and `connectionProfileId` in the handoff). Both are
  /// left out while no account is signed in. Optional, like
  /// [argMeasurementSystem].
  static const String argConnectionOrigin = 'connectionOrigin';
  static const String argConnectionProfileId = 'connectionProfileId';

  // Event payload keys.
  static const String eventType = 'type';
  static const String eventLinkStatus = 'linkStatus';

  // Event type values.
  static const String eventLinkStatusChanged = 'linkStatusChanged';
  static const String eventHandoffAvailable = 'handoffAvailable';

  // PlatformException codes raised by the native handlers.
  //
  /// Required argument missing or malformed.
  static const String errorInvalidArguments = 'invalid_arguments';

  /// The native side rejected [payloadVersion].
  static const String errorUnsupportedVersion = 'unsupported_version';

  /// The inbox could not be read.
  static const String errorStoreReadFailed = 'store_read_failed';
}

/// [WatchTransportAdapter] backed by platform channels.
///
/// The native sides are `ios/Runner/Watch/WatchTransportChannel.swift`
/// (WatchConnectivity) and
/// `android/app/src/main/kotlin/com/endurain/endurain/watch/WatchTransportChannel.kt`
/// (the Wearable Data Layer, or an "unsupported" stub in builds without the
/// Wear OS link). Where no native handler is registered (the test
/// host, other platforms), every call raises [MissingPluginException]; that
/// is translated into the "unsupported" result so the seam stays inert.
class MethodChannelWatchTransport implements WatchTransportAdapter {
  MethodChannelWatchTransport({
    MethodChannel? methodChannel,
    EventChannel? eventChannel,
  }) : _methodChannel = methodChannel ?? _defaultMethodChannel,
       _eventChannel = eventChannel ?? _defaultEventChannel;

  static const MethodChannel _defaultMethodChannel = MethodChannel(
    WatchTransportChannelContract.methodChannelName,
  );

  static const EventChannel _defaultEventChannel = EventChannel(
    WatchTransportChannelContract.eventChannelName,
  );

  final MethodChannel _methodChannel;
  final EventChannel _eventChannel;

  StreamController<WatchTransportEvent>? _events;
  StreamSubscription<dynamic>? _nativeEvents;
  bool _disposed = false;

  @override
  Stream<WatchTransportEvent> get events {
    if (_disposed) {
      // A disposed transport must not re-activate the native stream.
      return const Stream<WatchTransportEvent>.empty();
    }
    final existing = _events;
    if (existing != null) {
      return existing.stream;
    }
    final controller = StreamController<WatchTransportEvent>.broadcast();
    _events = controller;
    unawaited(_activate(controller));
    return controller.stream;
  }

  /// Activates the native broadcast stream only once the transport is known to
  /// exist.
  ///
  /// `EventChannel.receiveBroadcastStream` reports an activation failure (such
  /// as the [MissingPluginException] raised on a build without the native
  /// bridge) through `FlutterError.reportError` rather than through the
  /// returned stream, which would surface as a false crash report. Probing the
  /// method channel first keeps the seam genuinely inert instead of merely
  /// quiet.
  Future<void> _activate(
    StreamController<WatchTransportEvent> controller,
  ) async {
    if (!await _transportIsPresent() || !identical(_events, controller)) {
      await controller.close();
      return;
    }
    _nativeEvents = _eventChannel.receiveBroadcastStream().listen(
      (payload) {
        final event = _parseEvent(payload);
        if (event != null) {
          controller.add(event);
        }
      },
      onError: controller.addError,
      onDone: () => unawaited(controller.close()),
    );
  }

  /// Whether the native transport answered the probe at all.
  ///
  /// Only a missing bridge or an explicit `unsupported` answer suppresses the
  /// push stream: a transient native failure must not disable watch events for
  /// the rest of the process lifetime.
  Future<bool> _transportIsPresent() async {
    try {
      final result = await _methodChannel.invokeMethod<String>(
        WatchTransportChannelContract.linkStatus,
        {
          WatchTransportChannelContract.argVersion:
              WatchTransportChannelContract.payloadVersion,
        },
      );
      return result != WatchLinkStatus.unsupported.toJson();
    } on MissingPluginException {
      return false;
    } catch (_) {
      return true;
    }
  }

  @override
  Future<List<String>> pendingHandoffs() async {
    try {
      return await _methodChannel.invokeListMethod<String>(
            WatchTransportChannelContract.pendingHandoffs,
            {
              WatchTransportChannelContract.argVersion:
                  WatchTransportChannelContract.payloadVersion,
            },
          ) ??
          const [];
    } on MissingPluginException {
      return const [];
    }
  }

  // In the background: parsing hours of points would freeze the screen.
  @override
  Future<WatchSessionHandoff?> readHandoff(String path) =>
      Isolate.run(() => _parseHandoff(path));

  static WatchSessionHandoff? _parseHandoff(String path) {
    final bytes = File(path).readAsBytesSync();
    try {
      // Fused, so the text is never held as a string of its own.
      final json = utf8.decoder.fuse(const JsonDecoder()).convert(bytes);
      return json is Map ? WatchSessionHandoff.fromJson(json) : null;
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> acknowledgeHandoff(String sessionId) async {
    try {
      await _methodChannel.invokeMethod<void>(
        WatchTransportChannelContract.acknowledgeHandoff,
        {
          WatchTransportChannelContract.argVersion:
              WatchTransportChannelContract.payloadVersion,
          WatchTransportChannelContract.argSessionId: sessionId,
        },
      );
    } on MissingPluginException {
      return;
    }
  }

  @override
  Future<void> discardHandoffs() async {
    try {
      await _methodChannel.invokeMethod<void>(
        WatchTransportChannelContract.discardHandoffs,
        {
          WatchTransportChannelContract.argVersion:
              WatchTransportChannelContract.payloadVersion,
        },
      );
    } on MissingPluginException {
      return;
    }
  }

  @override
  Future<void> publishSettings(WatchSettings settings) async {
    try {
      await _methodChannel.invokeMethod<void>(
        WatchTransportChannelContract.publishSettings,
        {
          WatchTransportChannelContract.argVersion:
              WatchTransportChannelContract.payloadVersion,
          WatchTransportChannelContract.argAutoPauseEnabled:
              settings.autoPauseEnabled,
          WatchTransportChannelContract.argAutoPauseDelaySeconds:
              settings.autoPauseDelaySeconds,
          WatchTransportChannelContract.argMeasurementSystem: settings
              .measurementSystem
              .toJson(),
          WatchTransportChannelContract.argSplitIntervals: jsonEncode(
            settings.splitIntervals,
          ),
          WatchTransportChannelContract.argFavoriteActivityTypes: jsonEncode(
            settings.favoriteActivityTypes,
          ),
          if (settings.account case final account?) ...{
            WatchTransportChannelContract.argConnectionOrigin: account.origin,
            WatchTransportChannelContract.argConnectionProfileId: account.id,
          },
        },
      );
    } on MissingPluginException {
      return;
    }
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    // Cancelling the native subscription deactivates the EventChannel on the
    // platform side; the broadcast controller is closed so late listeners get
    // a terminated stream instead of a silent one.
    await _nativeEvents?.cancel();
    _nativeEvents = null;
    final controller = _events;
    _events = null;
    await controller?.close();
  }

  WatchTransportEvent? _parseEvent(Object? payload) {
    if (payload is! Map) {
      return null;
    }
    switch (payload[WatchTransportChannelContract.eventType]) {
      case WatchTransportChannelContract.eventLinkStatusChanged:
        return WatchTransportEvent.linkStatusChanged(
          WatchLinkStatus.fromJson(
            payload[WatchTransportChannelContract.eventLinkStatus],
          ),
        );
      case WatchTransportChannelContract.eventHandoffAvailable:
        return const WatchTransportEvent.handoffAvailable();
      default:
        return null;
    }
  }
}
