import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/services/platform/user_certificate_service.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(UserCertificateService.channelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final fixture = jsonDecode(
    File('test/fixtures/private_certificate_authority.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final caCertificate = fixture['caCertificate'] as String;

  late SecureServerSocket server;
  late SecurityContext context;
  late _RecordingDiagnostics diagnostics;

  setUp(() async {
    server = await SecureServerSocket.bind(
      InternetAddress.loopbackIPv4,
      0,
      SecurityContext()
        ..useCertificateChainBytes(
          utf8.encode(fixture['serverCertificate'] as String),
        )
        ..usePrivateKeyBytes(utf8.encode(fixture['serverKey'] as String)),
    );
    // A refused handshake is also an error on the server's side.
    server.listen((socket) => socket.destroy(), onError: (_) {});
    context = SecurityContext(withTrustedRoots: true);
    diagnostics = _RecordingDiagnostics();
  });

  tearDown(() async {
    messenger.setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
    await server.close();
  });

  void install(List<String> certificates) {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, UserCertificateService.getUserCertificates);
      return certificates;
    });
  }

  UserCertificateService service() =>
      UserCertificateService(context: context, diagnostics: diagnostics);

  Future<void> connect({SecurityContext? context, Object host = 'localhost'}) =>
      SecureSocket.connect(
        host,
        server.port,
        context: context,
      ).then((socket) => socket.destroy());

  test('trusts a server whose authority the user installed', () async {
    install([caCertificate]);
    await expectLater(
      connect(context: context),
      throwsA(isA<HandshakeException>()),
    );

    await service().trustInstalled();

    await connect(context: context);
  });

  test('changes the trust every connection of the app uses', () async {
    install([caCertificate]);
    await expectLater(connect(), throwsA(isA<HandshakeException>()));

    await UserCertificateService().trustInstalled();

    await connect();
  });

  test('still refuses a certificate issued to another host', () async {
    install([caCertificate]);
    await service().trustInstalled();

    await expectLater(
      connect(context: context, host: InternetAddress.loopbackIPv4),
      throwsA(isA<HandshakeException>()),
    );
  });

  test('reads the certificates again without harm', () async {
    install([caCertificate]);

    await service().trustInstalled();
    await service().trustInstalled();

    await connect(context: context);
    expect(diagnostics.events, isEmpty);
  });

  test('skips a certificate it cannot use and trusts the others', () async {
    install([
      '-----BEGIN CERTIFICATE-----\nAAAA\n-----END CERTIFICATE-----\n',
      caCertificate,
    ]);

    await service().trustInstalled();

    await connect(context: context);
    expect(diagnostics.events, [DiagnosticsEvents.userCertificatesFailed]);
  });

  test('records that the certificates cannot be read', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'unavailable'),
    );

    await service().trustInstalled();

    expect(diagnostics.events, [DiagnosticsEvents.userCertificatesFailed]);
  });

  test('gives up on a platform that does not answer', () {
    messenger.setMockMethodCallHandler(
      channel,
      (_) => Completer<Object?>().future,
    );

    fakeAsync((async) {
      var finished = false;
      unawaited(service().trustInstalled().then((_) => finished = true));

      async.elapse(const Duration(seconds: 5));

      expect(finished, isTrue);
    });
    expect(diagnostics.events, [DiagnosticsEvents.userCertificatesFailed]);
  });

  test('leaves iOS alone, where the system trust already applies', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    var calls = 0;
    messenger.setMockMethodCallHandler(channel, (_) async {
      calls++;
      return <String>[];
    });

    await service().trustInstalled();

    expect(calls, 0);
    expect(diagnostics.events, isEmpty);
  });
}

class _RecordingDiagnostics extends NoopDiagnosticsRecorder {
  final List<String> events = [];

  @override
  void recordBreadcrumbSync(
    String event, {
    Map<String, Object?> details = const {},
  }) => events.add(event);
}
