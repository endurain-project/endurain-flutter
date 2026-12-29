import 'dart:convert';
import 'dart:io';

import 'package:endurain/features/activity/models/recording_live_activity_content.dart';
import 'package:endurain/features/activity/models/recording_metrics_format.dart';
import 'package:endurain/features/activity/services/native_activity_recorder_channel.dart';
import 'package:endurain/features/activity/services/recording_live_activity_adapter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const content = RecordingLiveActivityContent(
    localSessionId: 'session_1',
    title: 'Run',
    distanceLabel: 'Distance',
    distanceValue: '5.20 km',
    speedLabel: 'Pace',
    speedValue: '5:12 min/km',
    pausedLabel: 'Paused',
    staleLabel: 'Open Endurain to keep recording',
    metricsFormat: RecordingMetricsFormat(
      maxSpeedMetersPerSecond: 12,
      showsPace: true,
      useImperialUnits: false,
      decimalSeparator: '.',
      groupingSeparator: ',',
      shortDistanceTemplate: '{value} m',
      longDistanceTemplate: '{value} km',
      speedTemplate: '{value} min/km',
    ),
  );

  test('sends the content of the channel contract', () async {
    const channel = MethodChannel(
      NativeActivityRecorderChannelContract.methodChannelName,
    );
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    await MethodChannelRecordingLiveActivityAdapter(methodChannel: channel)
        .update(content);

    expect(
      calls.single.method,
      NativeActivityRecorderChannelContract.updateLiveActivity,
    );
    final contract = jsonDecode(
      File('test/fixtures/recorder_channel_contract.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    expect(calls.single.arguments, contract['liveActivityUpdate']);
  });

  test('the unsupported adapter does nothing', () async {
    await const UnsupportedRecordingLiveActivityAdapter().update(content);
  });

  test('equal content compares equal', () {
    expect(
      content,
      const RecordingLiveActivityContent(
        localSessionId: 'session_1',
        title: 'Run',
        distanceLabel: 'Distance',
        distanceValue: '5.20 km',
        speedLabel: 'Pace',
        speedValue: '5:12 min/km',
        pausedLabel: 'Paused',
        staleLabel: 'Open Endurain to keep recording',
        metricsFormat: RecordingMetricsFormat(
          maxSpeedMetersPerSecond: 12,
          showsPace: true,
          useImperialUnits: false,
          decimalSeparator: '.',
          groupingSeparator: ',',
          shortDistanceTemplate: '{value} m',
          longDistanceTemplate: '{value} km',
          speedTemplate: '{value} min/km',
        ),
      ),
    );
    expect(content.hashCode, isNot(0));
  });
}
