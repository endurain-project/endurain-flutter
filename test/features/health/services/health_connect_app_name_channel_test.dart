import 'package:endurain/features/health/services/health_connect_app_name_channel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('endurain/health_connect_app_name');
  const names = HealthConnectAppNameChannel();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('asks for the name of a package', () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return 'Samsung Health';
    });

    expect(await names.nameOf('com.sec.android.app.shealth'), 'Samsung Health');
    expect(calls.single.method, 'getAppName');
    expect(calls.single.arguments, 'com.sec.android.app.shealth');
  });

  test('has no name for an app Android does not show', () async {
    messenger.setMockMethodCallHandler(channel, (_) async => null);

    expect(await names.nameOf('com.example.hidden'), isNull);
  });

  test('a failed read leaves the app without a name', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'unavailable'),
    );

    expect(await names.nameOf('com.example.run'), isNull);
  });

  test('a missing channel leaves the app without a name', () async {
    expect(await names.nameOf('com.example.run'), isNull);
  });
}
