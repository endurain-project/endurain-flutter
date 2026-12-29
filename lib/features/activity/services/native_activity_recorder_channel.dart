import 'dart:async';

import 'package:endurain/core/utils/json_parsing.dart';
import 'package:endurain/features/activity/models/active_activity_session.dart';
import 'package:endurain/features/activity/models/recorded_activity_point.dart';
import 'package:endurain/features/activity/models/recorded_sensor_sample.dart';
import 'package:endurain/features/activity/services/activity_location_recorder.dart';
import 'package:endurain/features/activity/services/movement_auto_pause_config.dart';
import 'package:flutter/services.dart';

/// Channel names and method/event identifiers shared with the native Android
/// and iOS background recorder implementations.
class NativeActivityRecorderChannelContract {
  const NativeActivityRecorderChannelContract._();

  /// Schema version for method arguments and event payloads. Native code
  /// rejects a call carrying another version (`unsupported_version`).
  static const int payloadVersion = 12;

  static const String methodChannelName = 'endurain/activity_recorder/methods';
  static const String eventChannelName = 'endurain/activity_recorder/events';

  // Method names.
  static const String start = 'start';
  static const String pause = 'pause';
  static const String resume = 'resume';

  /// Completes the durable session; replies with it.
  static const String stop = 'stop';
  static const String discard = 'discard';
  static const String drain = 'drain';
  static const String appendSensorSample = 'appendSensorSample';
  static const String drainSensorSamples = 'drainSensorSamples';
  static const String recover = 'recover';

  /// Records a Lap press in the durable session; replies with the session.
  static const String markLap = 'markLap';

  /// Applies a changed auto-pause setting to the active recording.
  static const String updateAutoPause = 'updateAutoPause';

  /// Speaks one sample announcement. Independent of the recorder lifecycle:
  /// the native handler never touches the durable session store.
  static const String speakAnnouncementPreview = 'speakAnnouncementPreview';

  /// Speaks one short cue (the start countdown). Like the preview, it never
  /// touches the durable session store.
  static const String speakCue = 'speakCue';

  /// Starts and ends the location warm-up that keeps the app running during
  /// the start countdown (a foreground service on Android).
  static const String beginStartWarmUp = 'beginStartWarmUp';
  static const String endStartWarmUp = 'endStartWarmUp';

  /// Android only: asks for the notification permission (API 33+) that keeps
  /// the recorder's foreground notification visible. Replies whether it is
  /// granted; recording never depends on the answer. iOS does not implement
  /// it, so callers treat a missing implementation as granted.
  static const String requestNotificationPermission =
      'requestNotificationPermission';

  /// Shows the formatted distance and pace or speed of the active recording
  /// on the iOS Live Activity and in the Android recording notification.
  static const String updateLiveActivity = 'updateLiveActivity';

  // Event payload keys.
  static const String eventType = 'type';
  static const String eventSession = 'session';
  static const String eventPoints = 'points';
  static const String eventReason = 'reason';
  static const String eventLocalSessionId = 'localSessionId';
  static const String eventPointOffset = 'pointOffset';
  static const String eventSample = 'sample';

  // Event type values.
  static const String eventStarted = 'started';
  static const String eventPointBatchAvailable = 'pointBatchAvailable';
  static const String eventPaused = 'paused';
  static const String eventResumed = 'resumed';
  static const String eventAutoPaused = 'autoPaused';
  static const String eventAutoResumed = 'autoResumed';
  static const String eventStopped = 'stopped';
  static const String eventFailed = 'failed';
  static const String eventRecoverableStateChanged = 'recoverableStateChanged';
  static const String eventSensorReading = 'sensorReading';

  // PlatformException codes raised by the native handlers. Declared here (next
  // to the method names) so Dart callers can branch on a specific native
  // failure instead of collapsing every one into a generic error.
  //
  /// Required argument missing or malformed.
  static const String errorInvalidArguments = 'invalid_arguments';

  /// The native store still holds a recoverable session, so the requested
  /// transition is not legal. Recover it before attempting another start;
  /// never discard an existing recording merely because this error occurred.
  static const String errorInvalidState = 'invalid_state';

  /// The native recorder/foreground service could not be started.
  static const String errorServiceStartFailed = 'service_start_failed';

  /// The native side rejected [payloadVersion].
  static const String errorUnsupportedVersion = 'unsupported_version';

  /// The durable point store could not be read.
  static const String errorStoreReadFailed = 'store_read_failed';
  static const String errorStoreWriteFailed = 'store_write_failed';
}

/// [ActivityLocationRecorder] backed by native platform channels.
///
/// This class isolates all platform-channel concerns from controllers and
/// widgets. The native side owns background collection and durable persistence;
/// Dart consumes versioned method results and event payloads only.
class NativeActivityRecorderChannel
    implements ActivityLocationRecorder, ActivitySensorRecorder {
  NativeActivityRecorderChannel({
    MethodChannel? methodChannel,
    EventChannel? eventChannel,
  }) : _methodChannel =
           methodChannel ??
           const MethodChannel(
             NativeActivityRecorderChannelContract.methodChannelName,
           ),
       _eventChannel =
           eventChannel ??
           const EventChannel(
             NativeActivityRecorderChannelContract.eventChannelName,
           );

  final MethodChannel _methodChannel;
  final EventChannel _eventChannel;

  Stream<ActivityRecorderEvent>? _events;

  @override
  Stream<ActivityRecorderEvent> get events {
    return _events ??= _eventChannel
        .receiveBroadcastStream()
        .map(_parseEvent)
        .where((event) => event != null)
        .cast<ActivityRecorderEvent>();
  }

  @override
  Future<void> start(ActivityRecorderStartRequest request) {
    return _methodChannel.invokeMethod<void>(
      NativeActivityRecorderChannelContract.start,
      {
        'version': NativeActivityRecorderChannelContract.payloadVersion,
        'localSessionId': request.localSessionId,
        'activityType': request.activityType.apiValue,
        'startedAt': request.startedAt.toUtcIso8601(),
        if (request.connectionOrigin != null)
          'connectionOrigin': request.connectionOrigin,
        if (request.connectionProfileId != null)
          'connectionProfileId': request.connectionProfileId,
        if (request.heartRateDeviceId != null)
          'hrDeviceId': request.heartRateDeviceId,
        if (request.powerDeviceId != null)
          'powerDeviceId': request.powerDeviceId,
        if (request.cadenceDeviceId != null)
          'cadenceDeviceId': request.cadenceDeviceId,
        if (request.backgroundConfig != null) ...{
          'notificationTitle': request.backgroundConfig!.notificationTitle,
          'notificationText': request.backgroundConfig!.notificationText,
        },
        'autoPauseEnabled': request.autoPauseConfig.enabled,
        'autoPauseDelaySeconds': request.autoPauseConfig.pauseDelay.inSeconds,
        'healthHeartRateEnabled': request.healthHeartRateEnabled,
        if (request.audioAnnouncementConfig != null)
          'audioAnnouncements': request.audioAnnouncementConfig!.toChannelMap(),
      },
    );
  }

  @override
  Future<void> pause() {
    return _methodChannel.invokeMethod<void>(
      NativeActivityRecorderChannelContract.pause,
    );
  }

  @override
  Future<void> resume() {
    return _methodChannel.invokeMethod<void>(
      NativeActivityRecorderChannelContract.resume,
    );
  }

  @override
  Future<ActiveActivitySession?> stop() =>
      _invokeForSession(NativeActivityRecorderChannelContract.stop);

  @override
  Future<ActiveActivitySession> markLap() async {
    final result = await _methodChannel.invokeMethod<Map<Object?, Object?>>(
      NativeActivityRecorderChannelContract.markLap,
      {'version': NativeActivityRecorderChannelContract.payloadVersion},
    );
    if (result == null) {
      throw const FormatException('Missing session after a lap mark.');
    }
    return ActiveActivitySession.fromJson(result);
  }

  @override
  Future<void> updateAutoPause(MovementAutoPauseConfig config) {
    return _methodChannel.invokeMethod<void>(
      NativeActivityRecorderChannelContract.updateAutoPause,
      {
        'version': NativeActivityRecorderChannelContract.payloadVersion,
        'autoPauseEnabled': config.enabled,
        'autoPauseDelaySeconds': config.pauseDelay.inSeconds,
      },
    );
  }

  @override
  Future<void> discard() {
    return _methodChannel.invokeMethod<void>(
      NativeActivityRecorderChannelContract.discard,
    );
  }

  @override
  Future<List<RecordedActivityPoint>> drain({
    int sinceOffset = 0,
    required int limit,
  }) async {
    final result = await _methodChannel.invokeMethod<List<Object?>>(
      NativeActivityRecorderChannelContract.drain,
      {
        'version': NativeActivityRecorderChannelContract.payloadVersion,
        'sinceOffset': sinceOffset,
        'limit': limit,
      },
    );
    return _parsePoints(result);
  }

  @override
  Future<void> appendSensorSample({
    required String localSessionId,
    required RecordedSensorSample sample,
  }) => _methodChannel.invokeMethod<void>(
    NativeActivityRecorderChannelContract.appendSensorSample,
    {
      'version': NativeActivityRecorderChannelContract.payloadVersion,
      'localSessionId': localSessionId,
      'sample': sample.toJson(),
    },
  );

  @override
  Future<List<RecordedSensorSample>> drainSensorSamples({
    required String localSessionId,
  }) async {
    final result = await _methodChannel.invokeMethod<List<Object?>>(
      NativeActivityRecorderChannelContract.drainSensorSamples,
      {'localSessionId': localSessionId},
    );
    if (result == null) {
      throw const FormatException('Missing recorded sensor samples.');
    }
    return [
      for (final entry in result)
        if (entry is Map)
          RecordedSensorSample.fromJson(entry)
        else
          throw const FormatException('Invalid recorded sensor sample.'),
    ];
  }

  @override
  Future<ActiveActivitySession?> recoverActiveSession() =>
      _invokeForSession(NativeActivityRecorderChannelContract.recover);

  /// The session [method] replies with; null when it has none to give, or one
  /// that cannot be read.
  Future<ActiveActivitySession?> _invokeForSession(String method) async {
    final result = await _methodChannel.invokeMethod<Map<Object?, Object?>>(
      method,
    );
    if (result == null) {
      return null;
    }
    try {
      return ActiveActivitySession.fromJson(result);
    } on FormatException {
      return null;
    }
  }

  @override
  // Intentional no-op: the EventChannel is a system broadcast owned by the
  // Android/iOS service; unsubscribing here would break other Flutter isolates
  // that share the same channel. The native service manages its own lifecycle.
  Future<void> dispose() async {}

  ActivityRecorderEvent? _parseEvent(Object? payload) {
    if (payload is! Map) {
      return null;
    }
    final type = payload[NativeActivityRecorderChannelContract.eventType];
    final session = _parseSession(
      payload[NativeActivityRecorderChannelContract.eventSession],
    );
    switch (type) {
      case NativeActivityRecorderChannelContract.eventStarted:
        return session == null ? null : ActivityRecorderEvent.started(session);
      case NativeActivityRecorderChannelContract.eventPaused:
        return session == null ? null : ActivityRecorderEvent.paused(session);
      case NativeActivityRecorderChannelContract.eventResumed:
        return session == null ? null : ActivityRecorderEvent.resumed(session);
      case NativeActivityRecorderChannelContract.eventAutoPaused:
        return session == null
            ? null
            : ActivityRecorderEvent.autoPaused(session);
      case NativeActivityRecorderChannelContract.eventAutoResumed:
        return session == null
            ? null
            : ActivityRecorderEvent.autoResumed(session);
      case NativeActivityRecorderChannelContract.eventStopped:
        return session == null ? null : ActivityRecorderEvent.stopped(session);
      case NativeActivityRecorderChannelContract.eventPointBatchAvailable:
        final localSessionId =
            payload[NativeActivityRecorderChannelContract.eventLocalSessionId];
        final pointOffset =
            payload[NativeActivityRecorderChannelContract.eventPointOffset];
        if (localSessionId is! String ||
            localSessionId.isEmpty ||
            pointOffset is! int ||
            pointOffset < 0) {
          return null;
        }
        return ActivityRecorderEvent.pointBatchAvailable(
          _parsePoints(
            payload[NativeActivityRecorderChannelContract.eventPoints],
          ),
          localSessionId: localSessionId,
          pointOffset: pointOffset,
        );
      case NativeActivityRecorderChannelContract.eventRecoverableStateChanged:
        return ActivityRecorderEvent.recoverableStateChanged(session);
      case NativeActivityRecorderChannelContract.eventFailed:
        return ActivityRecorderEvent.failed(
          _parseReason(
            payload[NativeActivityRecorderChannelContract.eventReason],
          ),
        );
      case NativeActivityRecorderChannelContract.eventSensorReading:
        return _parseSensorReading(payload);
      default:
        return null;
    }
  }

  ActivityRecorderEvent? _parseSensorReading(Map<Object?, Object?> payload) {
    final localSessionId =
        payload[NativeActivityRecorderChannelContract.eventLocalSessionId];
    final sample = payload[NativeActivityRecorderChannelContract.eventSample];
    if (localSessionId is! String || localSessionId.isEmpty || sample is! Map) {
      return null;
    }
    try {
      return ActivityRecorderEvent.sensorReading(
        RecordedSensorSample.fromJson(sample),
        localSessionId: localSessionId,
      );
    } on FormatException {
      return null;
    }
  }

  ActiveActivitySession? _parseSession(Object? value) {
    if (value is! Map) {
      return null;
    }
    try {
      return ActiveActivitySession.fromJson(value);
    } on FormatException {
      return null;
    }
  }

  /// Parses stored points, skipping malformed entries. The result keeps the
  /// stored entry count and each point's index among the stored entries so
  /// point offsets stay aligned with the native store.
  RecordedActivityPointBatch _parsePoints(Object? value) {
    if (value is! List) {
      return RecordedActivityPointBatch(const [], sourceCount: 0);
    }
    final points = <RecordedActivityPoint>[];
    final sourceIndices = <int>[];
    for (var index = 0; index < value.length; index++) {
      final entry = value[index];
      if (entry is! Map) {
        continue;
      }
      try {
        points.add(RecordedActivityPoint.fromJson(entry));
        sourceIndices.add(index);
      } on FormatException {
        continue;
      }
    }
    return RecordedActivityPointBatch(
      points,
      sourceCount: value.length,
      sourceIndices: sourceIndices,
    );
  }

  ActivityRecorderFailureReason _parseReason(Object? value) {
    for (final reason in ActivityRecorderFailureReason.values) {
      if (reason.name == value) {
        return reason;
      }
    }
    return ActivityRecorderFailureReason.locationStreamFailed;
  }
}
