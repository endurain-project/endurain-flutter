import 'dart:async';

import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/auth/server_version_service.dart';
import 'package:endurain/core/config/app_config.dart';
import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/server_version.dart';
import 'package:endurain/core/network/base_http_client.dart';
import 'package:endurain/core/utils/server_url_resolver.dart';
import 'package:endurain/features/auth/controllers/server_compatibility_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../helpers/recording_diagnostics.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late RecordingDiagnostics diagnostics;
  late List<Future<http.Response> Function()> answers;
  late int requests;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    await SecureStorageService().setServerUrl('https://example.test');
    diagnostics = RecordingDiagnostics();
    answers = [];
    requests = 0;
  });

  http.Response version(String value) =>
      http.Response('{"version":"$value"}', 200);

  ServerCompatibilityController controller({VoidCallback? onSupportRestored}) {
    final controller = ServerCompatibilityController(
      onSupportRestored: onSupportRestored,
      serverVersionService: ServerVersionService(
        urlResolver: ServerUrlResolver(
          storage: SecureStorageService(),
          config: AppConfig.defaults,
        ),
        client: BaseHttpClient(
          httpClient: MockClient((request) {
            requests++;
            return answers.removeAt(0)();
          }),
        ),
      ),
      diagnostics: diagnostics,
    );
    addTearDown(controller.dispose);
    return controller;
  }

  test('starts with no warning', () {
    expect(controller().unsupportedVersion, isNull);
  });

  test('an older server is reported and recorded', () async {
    answers.add(() async => version('v0.22.3'));
    final subject = controller();
    var notified = 0;
    subject.addListener(() => notified++);

    await subject.check();

    expect(subject.unsupportedVersion, const ServerVersion(0, 22, 3));
    expect(notified, 1);
    expect(diagnostics.single(DiagnosticsEvents.serverVersionUnsupported), {
      'version': '0.22.3',
    });
  });

  test('the warning goes away once the server is updated', () async {
    answers
      ..add(() async => version('v0.22.3'))
      ..add(() async => version('v2027.1.0'));
    final subject = controller();

    await subject.check();
    await subject.check();

    expect(subject.unsupportedVersion, isNull);
  });

  test('an update to a supported server resumes what was held', () async {
    answers
      ..add(() async => version('v0.22.3'))
      ..add(() async => version('v2027.1.0'))
      ..add(() async => version('v2027.1.0'));
    var restored = 0;
    final subject = controller(onSupportRestored: () => restored++);

    await subject.check();
    expect(restored, 0);
    await subject.check();
    await subject.check();

    expect(restored, 1);
  });

  test('nothing is resumed for a server that was always supported', () async {
    answers.add(() async => version('v2027.1.0'));
    var restored = 0;
    final subject = controller(onSupportRestored: () => restored++);

    await subject.check();

    expect(restored, 0);
  });

  test('logging out resumes nothing', () async {
    answers.add(() async => version('v0.22.3'));
    var restored = 0;
    final subject = controller(onSupportRestored: () => restored++);
    await subject.check();

    subject.clear();

    expect(restored, 0);
  });

  test('a version that cannot be read keeps what was known', () async {
    answers
      ..add(() async => version('v0.22.3'))
      ..add(() async => throw http.ClientException('offline'));
    final subject = controller();

    await subject.check();
    await subject.check();

    expect(subject.unsupportedVersion, const ServerVersion(0, 22, 3));
    expect(
      diagnostics.events,
      contains(DiagnosticsEvents.serverVersionCheckFailed),
    );
  });

  test('checks that overlap share one request', () async {
    final answer = Completer<http.Response>();
    answers.add(() => answer.future);
    final subject = controller();

    final first = subject.check();
    final second = subject.check();
    answer.complete(version('v0.22.3'));
    await Future.wait([first, second]);

    expect(requests, 1);
    expect(subject.unsupportedVersion, const ServerVersion(0, 22, 3));
  });

  test('clear drops the warning and the answer of a check under way', () async {
    final answer = Completer<http.Response>();
    answers
      ..add(() async => version('v0.22.3'))
      ..add(() => answer.future);
    final subject = controller();
    await subject.check();

    final pending = subject.check();
    subject.clear();
    answer.complete(version('v0.22.3'));
    await pending;

    expect(subject.unsupportedVersion, isNull);
  });

  group('ensureSupported', () {
    test('refuses while the server is older', () async {
      answers.add(() async => version('v0.22.3'));

      await expectLater(
        controller().ensureSupported(),
        throwsA(
          isA<AppException>()
              .having(
                (error) => error.code,
                'code',
                AppErrorCode.serverVersionUnsupported,
              )
              .having((error) => error.details, 'details', '0.22.3'),
        ),
      );
    });

    test('passes for a supported server', () async {
      answers.add(() async => version('v2027.1.0'));

      await controller().ensureSupported();
    });

    test('passes when the version cannot be read', () async {
      answers.add(() async => http.Response('', 503));

      await controller().ensureSupported();
    });
  });
}
