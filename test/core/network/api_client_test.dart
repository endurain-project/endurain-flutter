import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:endurain/core/auth/auth_service.dart';
import 'package:endurain/core/auth/auth_session_store.dart';
import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/constants/api_constants.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/network/api_client.dart';
import 'package:endurain/core/services/platform/multipart_upload_adapter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  group('ApiClient uploads', () {
    test('uses injected multipart adapter with auth headers', () async {
      final storage = SecureStorageService();
      await _seedSession(storage);
      final uploadAdapter = _FakeMultipartUploadAdapter();
      final client = ApiClient(
        storage: storage,
        authService: AuthService(storage: storage),
        uploadAdapter: uploadAdapter,
      );

      await client.uploadFile('/api/files', '/tmp/activity.fit', 'file');

      expect(uploadAdapter.url.toString(), 'https://example.test/api/files');
      expect(uploadAdapter.filePath, '/tmp/activity.fit');
      expect(uploadAdapter.fieldName, 'file');
      expect(uploadAdapter.headers['Authorization'], 'Bearer access-1');
      expect(uploadAdapter.headers['X-Client-Type'], 'mobile');
    });

    test('sends the idempotency key as a quoted string', () async {
      final storage = SecureStorageService();
      await _seedSession(storage);
      final uploadAdapter = _FakeMultipartUploadAdapter();
      final client = ApiClient(
        storage: storage,
        authService: AuthService(storage: storage),
        uploadAdapter: uploadAdapter,
      );

      await client.uploadFile(
        '/api/files',
        '/tmp/activity.gpx',
        'file',
        idempotencyKey: 'activity-123',
      );

      expect(uploadAdapter.headers['Idempotency-Key'], '"activity-123"');
    });

    test('refreshes an expiring access token before uploading', () async {
      final storage = SecureStorageService();
      await _seedSession(storage, expiresInSeconds: 30);
      final uploadAdapter = _FakeMultipartUploadAdapter();
      final authService = AuthService(
        storage: storage,
        httpClient: MockClient((request) async {
          expect(request.url.path, '/api/v1/auth/refresh');
          return http.Response(
            jsonEncode({
              'access_token': 'access-2',
              'refresh_token': 'refresh-2',
              'session_id': 'session-2',
              'expires_in': 3600,
            }),
            200,
          );
        }),
      );
      final client = ApiClient(
        storage: storage,
        authService: authService,
        uploadAdapter: uploadAdapter,
      );

      await client.uploadFile('/api/files', '/tmp/activity.gpx', 'file');

      expect(uploadAdapter.headers['Authorization'], 'Bearer access-2');
      expect((await _readSession(storage))?.accessToken, 'access-2');
    });

    test('refreshes token and retries once after upload 401', () async {
      final storage = SecureStorageService();
      await _seedSession(storage);
      final uploadAdapter = _FakeMultipartUploadAdapter(
        statusCodes: [401, 201],
      );
      final authService = AuthService(
        storage: storage,
        httpClient: MockClient((request) async {
          expect(request.url.path, '/api/v1/auth/refresh');
          // The refresh token goes in the body, never the Authorization header.
          expect(request.headers['Authorization'], isNull);
          expect(jsonDecode(request.body), {'refresh_token': 'refresh-1'});
          return http.Response(
            jsonEncode({
              'access_token': 'access-2',
              'refresh_token': 'refresh-2',
              'session_id': 'session-2',
              'expires_in': 3600,
            }),
            200,
          );
        }),
      );
      final client = ApiClient(
        storage: storage,
        authService: authService,
        uploadAdapter: uploadAdapter,
      );

      final response = await client.uploadFile(
        '/api/files',
        '/tmp/activity.gpx',
        'file',
      );

      expect(response.statusCode, 201);
      expect(uploadAdapter.authorizationHeaders, [
        'Bearer access-1',
        'Bearer access-2',
      ]);
      expect((await _readSession(storage))?.accessToken, 'access-2');
    });

    test(
      'throws sessionExpired when an upload 401 persists after refresh',
      () async {
        final storage = SecureStorageService();
        await _seedSession(storage);
        final uploadAdapter = _FakeMultipartUploadAdapter(
          statusCodes: [401, 401],
        );
        final authService = AuthService(
          storage: storage,
          httpClient: MockClient(
            (request) async => http.Response(
              jsonEncode({
                'access_token': 'access-2',
                'refresh_token': 'refresh-2',
                'session_id': 'session-2',
                'expires_in': 3600,
              }),
              200,
            ),
          ),
        );
        final client = ApiClient(
          storage: storage,
          authService: authService,
          uploadAdapter: uploadAdapter,
        );

        await expectLater(
          client.uploadFile('/api/files', '/tmp/activity.gpx', 'file'),
          throwsA(
            isA<AppException>().having(
              (exception) => exception.code,
              'code',
              AppErrorCode.sessionExpired,
            ),
          ),
        );
        expect(uploadAdapter.authorizationHeaders, [
          'Bearer access-1',
          'Bearer access-2',
        ]);
      },
    );

    test('throws when uploading without a committed session', () async {
      final storage = SecureStorageService();
      await storage.write(key: 'access_token', value: 'access-1');
      final client = ApiClient(
        storage: storage,
        authService: AuthService(storage: storage),
        uploadAdapter: _FakeMultipartUploadAdapter(),
      );

      await expectLater(
        client.uploadFile('/api/files', '/tmp/activity.gpx', 'file'),
        throwsA(
          isA<AppException>().having(
            (exception) => exception.code,
            'code',
            AppErrorCode.notAuthenticated,
          ),
        ),
      );
    });

    test('throws when uploading without an access token', () async {
      final storage = SecureStorageService();
      await storage.setServerUrl('https://example.test');
      final client = ApiClient(
        storage: storage,
        authService: AuthService(storage: storage),
        uploadAdapter: _FakeMultipartUploadAdapter(),
      );

      await expectLater(
        client.uploadFile('/api/files', '/tmp/activity.gpx', 'file'),
        throwsA(
          isA<AppException>().having(
            (exception) => exception.code,
            'code',
            AppErrorCode.notAuthenticated,
          ),
        ),
      );
    });

    test('throws sessionExpired when upload refresh after 401 fails', () async {
      final storage = SecureStorageService();
      await _seedSession(storage);
      final authService = AuthService(
        storage: storage,
        httpClient: MockClient((request) async {
          expect(request.url.path, '/api/v1/auth/refresh');
          return http.Response('{"detail":"Expired"}', 401);
        }),
      );
      final client = ApiClient(
        storage: storage,
        authService: authService,
        uploadAdapter: _FakeMultipartUploadAdapter(statusCodes: [401]),
      );

      await expectLater(
        client.uploadFile('/api/files', '/tmp/activity.gpx', 'file'),
        throwsA(
          isA<AppException>().having(
            (exception) => exception.code,
            'code',
            AppErrorCode.sessionExpired,
          ),
        ),
      );
    });

    test('rejects a record bound to another origin before upload', () async {
      final storage = SecureStorageService();
      await _seedSession(storage, origin: 'https://b.example');
      final uploadAdapter = _FakeMultipartUploadAdapter();
      final client = ApiClient(
        storage: storage,
        authService: AuthService(storage: storage),
        uploadAdapter: uploadAdapter,
      );

      await expectLater(
        client.uploadFile(
          '/api/files',
          '/tmp/activity.gpx',
          'file',
          expectedOrigin: 'https://a.example',
        ),
        throwsA(
          isA<AppException>().having(
            (exception) => exception.code,
            'code',
            AppErrorCode.notAuthenticated,
          ),
        ),
      );
      expect(uploadAdapter.uploadCalls, 0);
    });

    test('rejects another login profile on the same origin', () async {
      final storage = SecureStorageService();
      await _seedSession(storage, origin: 'https://same.example');
      final session = await AuthSessionStore(storage: storage).readSession();
      final uploadAdapter = _FakeMultipartUploadAdapter();
      final client = ApiClient(
        storage: storage,
        authService: AuthService(storage: storage),
        uploadAdapter: uploadAdapter,
      );

      await expectLater(
        client.uploadFile(
          '/api/files',
          '/tmp/activity.gpx',
          'file',
          expectedOrigin: 'https://same.example',
          expectedProfileId: '${session!.profileId}-other',
        ),
        throwsA(
          isA<AppException>().having(
            (exception) => exception.code,
            'code',
            AppErrorCode.notAuthenticated,
          ),
        ),
      );
      expect(uploadAdapter.uploadCalls, 0);
    });

    test('throws transientAuthUnavailable when a proactive refresh fails '
        'transiently', () async {
      final storage = SecureStorageService();
      await _seedSession(storage, expiresInSeconds: 30);
      final uploadAdapter = _FakeMultipartUploadAdapter();
      final authService = AuthService(
        storage: storage,
        httpClient: MockClient((request) async {
          expect(request.url.path, '/api/v1/auth/refresh');
          // 5xx keeps the session (transient), unlike a 401/403 rejection.
          return http.Response('{"detail":"unavailable"}', 503);
        }),
      );
      final client = ApiClient(
        storage: storage,
        authService: authService,
        uploadAdapter: uploadAdapter,
      );

      await expectLater(
        client.uploadFile('/api/files', '/tmp/activity.gpx', 'file'),
        throwsA(
          isA<AppException>().having(
            (exception) => exception.code,
            'code',
            AppErrorCode.transientAuthUnavailable,
          ),
        ),
      );
      // No valid token was obtained, so the upload is never attempted and the
      // session is retained for a later retry.
      expect(uploadAdapter.uploadCalls, 0);
      expect((await _readSession(storage))?.accessToken, 'access-1');
    });

    test('says the server is upgrading when that refuses a refresh', () async {
      final storage = SecureStorageService();
      await _seedSession(storage, expiresInSeconds: 30);
      final uploadAdapter = _FakeMultipartUploadAdapter();
      final authService = AuthService(
        storage: storage,
        httpClient: MockClient(
          (_) async => http.Response(
            '{"type":"urn:endurain:error:upgrade-in-progress"}',
            503,
          ),
        ),
      );
      final client = ApiClient(
        storage: storage,
        authService: authService,
        uploadAdapter: uploadAdapter,
      );

      await expectLater(
        client.uploadFile('/api/files', '/tmp/activity.gpx', 'file'),
        throwsA(
          isA<AppException>().having(
            (exception) => exception.code,
            'code',
            AppErrorCode.serverUpgradeInProgress,
          ),
        ),
      );
      expect(uploadAdapter.uploadCalls, 0);
      expect((await _readSession(storage))?.accessToken, 'access-1');
      expect(await authService.isAuthenticated(), isTrue);
    });

    test('throws transientAuthUnavailable when the post-401 refresh fails '
        'transiently', () async {
      final storage = SecureStorageService();
      await _seedSession(storage);
      final uploadAdapter = _FakeMultipartUploadAdapter(statusCodes: [401]);
      final authService = AuthService(
        storage: storage,
        httpClient: MockClient((request) async {
          expect(request.url.path, '/api/v1/auth/refresh');
          return http.Response('{"detail":"unavailable"}', 503);
        }),
      );
      final client = ApiClient(
        storage: storage,
        authService: authService,
        uploadAdapter: uploadAdapter,
      );

      await expectLater(
        client.uploadFile('/api/files', '/tmp/activity.gpx', 'file'),
        throwsA(
          isA<AppException>().having(
            (exception) => exception.code,
            'code',
            AppErrorCode.transientAuthUnavailable,
          ),
        ),
      );
      // Only the initial attempt happened; no retry without a fresh token.
      expect(uploadAdapter.uploadCalls, 1);
      expect((await _readSession(storage))?.accessToken, 'access-1');
    });

    test('aborts an upload that gets no answer in time', () async {
      final storage = SecureStorageService();
      await _seedSession(storage);
      final uploadAdapter = _FakeMultipartUploadAdapter(hangs: true);
      final client = ApiClient(
        storage: storage,
        authService: AuthService(storage: storage),
        uploadAdapter: uploadAdapter,
        uploadIdleTimeout: const Duration(milliseconds: 1),
      );

      await expectLater(
        client.uploadFile('/api/files', '/tmp/activity.gpx', 'file'),
        throwsA(
          isA<AppException>().having(
            (exception) => exception.code,
            'code',
            AppErrorCode.requestTimeout,
          ),
        ),
      );
      await expectLater(uploadAdapter.abortTriggers.single, completes);
    });

    test('aborts an upload whose answer stops after its headers', () async {
      final storage = SecureStorageService();
      await _seedSession(storage);
      final uploadAdapter = _FakeMultipartUploadAdapter(
        body: () => StreamController<List<int>>().stream,
      );
      final client = ApiClient(
        storage: storage,
        authService: AuthService(storage: storage),
        uploadAdapter: uploadAdapter,
        uploadIdleTimeout: const Duration(milliseconds: 1),
      );

      await expectLater(
        client.uploadFile('/api/files', '/tmp/activity.gpx', 'file'),
        throwsA(
          isA<AppException>().having(
            (exception) => exception.code,
            'code',
            AppErrorCode.requestTimeout,
          ),
        ),
      );
      await expectLater(uploadAdapter.abortTriggers.single, completes);
    });

    test('refuses an upload answer over the response size limit', () async {
      final storage = SecureStorageService();
      await _seedSession(storage);
      final client = ApiClient(
        storage: storage,
        authService: AuthService(storage: storage),
        uploadAdapter: _FakeMultipartUploadAdapter(
          contentLength: ApiConstants.maxResponseBytes + 1,
        ),
      );

      await expectLater(
        client.uploadFile('/api/files', '/tmp/activity.gpx', 'file'),
        throwsA(
          isA<AppException>().having(
            (exception) => exception.code,
            'code',
            AppErrorCode.unexpectedResponseFormat,
          ),
        ),
      );
    });

    test('returns the answer with its body read', () async {
      final storage = SecureStorageService();
      await _seedSession(storage);
      final client = ApiClient(
        storage: storage,
        authService: AuthService(storage: storage),
        uploadAdapter: _FakeMultipartUploadAdapter(
          body: () => Stream.value(utf8.encode('{"id":"job-1"}')),
        ),
      );

      final response = await client.uploadFile(
        '/api/files',
        '/tmp/activity.gpx',
        'file',
      );

      expect(response.body, '{"id":"job-1"}');
    });

    test(
      'keeps an upload alive past the timeout while it progresses',
      () async {
        final storage = SecureStorageService();
        await _seedSession(storage);
        final uploadAdapter = _FakeMultipartUploadAdapter(
          progressTicks: 10,
          progressInterval: const Duration(milliseconds: 20),
        );
        final client = ApiClient(
          storage: storage,
          authService: AuthService(storage: storage),
          uploadAdapter: uploadAdapter,
          uploadIdleTimeout: const Duration(milliseconds: 100),
        );

        final response = await client.uploadFile(
          '/api/files',
          '/tmp/activity.gpx',
          'file',
        );

        expect(response.statusCode, 200);
      },
    );

    test('reports an unreachable server as a typed error', () async {
      final storage = SecureStorageService();
      await _seedSession(storage);
      const offline = SocketException('Network is unreachable');
      final client = ApiClient(
        storage: storage,
        authService: AuthService(storage: storage),
        uploadAdapter: _FakeMultipartUploadAdapter(failure: offline),
      );

      await expectLater(
        client.uploadFile('/api/files', '/tmp/activity.gpx', 'file'),
        throwsA(
          isA<AppException>()
              .having(
                (exception) => exception.code,
                'code',
                AppErrorCode.networkUnavailable,
              )
              .having((exception) => exception.cause, 'cause', same(offline)),
        ),
      );
    });

    test(
      'gives the upload retried after a 401 its own abort trigger',
      () async {
        final storage = SecureStorageService();
        await _seedSession(storage);
        final uploadAdapter = _FakeMultipartUploadAdapter(
          statusCodes: [401, 201],
        );
        final authService = AuthService(
          storage: storage,
          httpClient: MockClient(
            (_) async => http.Response(
              jsonEncode({
                'access_token': 'access-2',
                'refresh_token': 'refresh-2',
                'session_id': 'session-2',
                'expires_in': 3600,
              }),
              200,
            ),
          ),
        );
        final client = ApiClient(
          storage: storage,
          authService: authService,
          uploadAdapter: uploadAdapter,
        );

        await client.uploadFile('/api/files', '/tmp/activity.gpx', 'file');

        final triggers = uploadAdapter.abortTriggers;
        expect(triggers, hasLength(2));
        expect(triggers[0], isNotNull);
        expect(triggers[1], isNotNull);
        expect(triggers[0], isNot(same(triggers[1])));
      },
    );
  });
}

/// Answers with the given status codes in turn, never when [hangs], or
/// throws [failure]; records each upload's abort trigger.
class _FakeMultipartUploadAdapter implements MultipartUploadAdapter {
  _FakeMultipartUploadAdapter({
    List<int>? statusCodes,
    this.hangs = false,
    this.failure,
    this.progressTicks = 0,
    this.progressInterval = Duration.zero,
    this.body,
    this.contentLength,
  }) : _statusCodes = statusCodes ?? [200];

  final List<int> _statusCodes;
  final bool hangs;
  final Exception? failure;

  /// How many progress reports a slow upload makes before it answers, one
  /// every [progressInterval].
  final int progressTicks;
  final Duration progressInterval;

  /// The body of each answer; empty when null.
  final Stream<List<int>> Function()? body;

  /// The `Content-Length` each answer declares.
  final int? contentLength;
  late Uri url;
  late Map<String, String> headers;
  late String filePath;
  late String fieldName;
  final List<String?> authorizationHeaders = [];
  final List<Future<void>?> abortTriggers = [];
  int uploadCalls = 0;

  @override
  Future<http.StreamedResponse> uploadFile({
    required Uri url,
    required Map<String, String> headers,
    required String filePath,
    required String fieldName,
    Future<void>? abortTrigger,
    void Function()? onProgress,
  }) async {
    uploadCalls++;
    this.url = url;
    this.headers = headers;
    this.filePath = filePath;
    this.fieldName = fieldName;
    abortTriggers.add(abortTrigger);
    if (hangs) {
      return Completer<http.StreamedResponse>().future;
    }
    if (failure case final failure?) {
      throw failure;
    }
    for (var tick = 0; tick < progressTicks; tick++) {
      await Future<void>.delayed(progressInterval);
      onProgress?.call();
    }
    authorizationHeaders.add(headers['Authorization']);
    final statusCode = _statusCodes.length > authorizationHeaders.length - 1
        ? _statusCodes[authorizationHeaders.length - 1]
        : _statusCodes.last;
    return http.StreamedResponse(
      body?.call() ?? const Stream<List<int>>.empty(),
      statusCode,
      contentLength: contentLength,
    );
  }
}

Future<void> _seedSession(
  SecureStorageService storage, {
  String origin = 'https://example.test',
  String accountId = '42',
  int expiresInSeconds = 3600,
}) {
  return AuthSessionStore(storage: storage).saveSession(
    origin: origin,
    accessToken: 'access-1',
    refreshToken: 'refresh-1',
    sessionId: 'session-1',
    accountId: accountId,
    expiresInSeconds: expiresInSeconds,
  );
}

Future<AuthSession?> _readSession(SecureStorageService storage) {
  return AuthSessionStore(storage: storage).readSession();
}
