import 'dart:convert';
import 'dart:io';

import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health/services/health_connect_access_channel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(HealthConnectAccessChannelContract.channelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('the contract matches test/fixtures/health_access.json', () {
    final fixture = jsonDecode(
      File('test/fixtures/health_access.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final contract =
        (fixture['healthConnect'] as Map<String, dynamic>)['channel']
            as Map<String, dynamic>;

    expect(contract, {
      'name': HealthConnectAccessChannelContract.channelName,
      'methodRequest': HealthConnectAccessChannelContract.requestPermissions,
      'methodStatus': HealthConnectAccessChannelContract.permissionStatus,
      'methodDailyRequest':
          HealthConnectAccessChannelContract.requestDailyPermissions,
      'methodDailyStatus':
          HealthConnectAccessChannelContract.dailyPermissionStatus,
      'keyRequested': HealthConnectAccessChannelContract.keyRequested,
      'keyGranted': HealthConnectAccessChannelContract.keyGranted,
      'errorUnavailable': HealthConnectAccessChannelContract.errorUnavailable,
      'errorRequestInProgress':
          HealthConnectAccessChannelContract.errorRequestInProgress,
    });
  });

  test('reads the requested and granted permissions of each method', () async {
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return {
        'requested': ['a', 'b'],
        'granted': ['a'],
      };
    });
    const access = HealthConnectAccessChannel();

    final status = await access.status();
    final request = await access.request();

    expect(calls, ['permissionStatus', 'requestPermissions']);
    expect(status.requested, {'a', 'b'});
    expect(status.granted, {'a'});
    expect(request.granted, {'a'});
  });

  test('the request for daily health data has methods of its own', () async {
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return {'requested': <String>[], 'granted': <String>[]};
    });
    const access = HealthConnectAccessChannel.daily();

    await access.status();
    await access.request();

    expect(calls, ['dailyPermissionStatus', 'requestDailyPermissions']);
  });

  test('an unavailable Health Connect is reported as unavailable', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'UNAVAILABLE'),
    );

    await expectLater(
      const HealthConnectAccessChannel().request(),
      throwsA(
        isA<AppException>().having(
          (e) => e.code,
          'code',
          AppErrorCode.healthUnavailable,
        ),
      ),
    );
  });

  test('a request while another shows replies the status', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'requestPermissions') {
        throw PlatformException(code: 'REQUEST_IN_PROGRESS');
      }
      return {
        'requested': ['a'],
        'granted': ['a'],
      };
    });

    final reply = await const HealthConnectAccessChannel().request();

    expect(reply.granted, {'a'});
  });

  test('a refused request is reported as denied', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'OTHER'),
    );

    await expectLater(
      const HealthConnectAccessChannel().request(),
      throwsA(
        isA<AppException>().having(
          (e) => e.code,
          'code',
          AppErrorCode.healthPermissionDenied,
        ),
      ),
    );
  });

  test('a missing channel is reported as unavailable', () async {
    await expectLater(
      const HealthConnectAccessChannel().status(),
      throwsA(
        isA<AppException>().having(
          (e) => e.code,
          'code',
          AppErrorCode.healthUnavailable,
        ),
      ),
    );
  });
}
