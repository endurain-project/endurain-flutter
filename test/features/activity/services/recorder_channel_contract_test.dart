import 'dart:convert';
import 'dart:io';

import 'package:endurain/features/activity/services/activity_location_recorder.dart';
import 'package:endurain/features/activity/services/native_activity_recorder_channel.dart';
import 'package:flutter_test/flutter_test.dart';

// The Kotlin (RecorderChannelContractTest.kt) and Swift
// (NativeSharedVectorsTests.swift) tests check their constants against the
// same file, so the three sides of the recorder channel cannot drift.

typedef _Contract = NativeActivityRecorderChannelContract;

/// Every platform's entries of [key]: Dart calls both platforms, so it
/// declares the shared, Android-only and iOS-only values.
Set<String> _allPlatforms(Map<String, dynamic> contract, String key) {
  final lists = contract[key] as Map<String, dynamic>;
  return {
    for (final platform in ['shared', 'androidOnly', 'iosOnly'])
      ...(lists[platform] as List<dynamic>).cast<String>(),
  };
}

void main() {
  final contract = jsonDecode(
    File('test/fixtures/recorder_channel_contract.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  test('payload version and channel names match the contract', () {
    expect(_Contract.payloadVersion, contract['payloadVersion']);
    expect(_Contract.methodChannelName, contract['methodChannel']);
    expect(_Contract.eventChannelName, contract['eventChannel']);
  });

  test('method names match the contract', () {
    expect({
      _Contract.start,
      _Contract.pause,
      _Contract.resume,
      _Contract.stop,
      _Contract.discard,
      _Contract.drain,
      _Contract.appendSensorSample,
      _Contract.drainSensorSamples,
      _Contract.recover,
      _Contract.speakAnnouncementPreview,
      _Contract.speakCue,
      _Contract.beginStartWarmUp,
      _Contract.endStartWarmUp,
      _Contract.requestNotificationPermission,
      _Contract.updateLiveActivity,
      _Contract.markLap,
      _Contract.updateAutoPause,
    }, _allPlatforms(contract, 'methods'));
  });

  test('event types match the contract', () {
    expect({
      _Contract.eventStarted,
      _Contract.eventPointBatchAvailable,
      _Contract.eventPaused,
      _Contract.eventResumed,
      _Contract.eventAutoPaused,
      _Contract.eventAutoResumed,
      _Contract.eventStopped,
      _Contract.eventFailed,
      _Contract.eventRecoverableStateChanged,
      _Contract.eventSensorReading,
    }, _allPlatforms(contract, 'eventTypes'));
  });

  test('failure reasons match the contract', () {
    expect({
      for (final reason in ActivityRecorderFailureReason.values) reason.name,
    }, _allPlatforms(contract, 'failureReasons'));
  });

  test('error codes match the contract', () {
    expect({
      _Contract.errorInvalidArguments,
      _Contract.errorInvalidState,
      _Contract.errorServiceStartFailed,
      _Contract.errorUnsupportedVersion,
      _Contract.errorStoreReadFailed,
      _Contract.errorStoreWriteFailed,
    }, _allPlatforms(contract, 'errorCodes'));
  });
}
