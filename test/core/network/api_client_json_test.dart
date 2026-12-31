import 'dart:async';
import 'dart:convert';

import 'package:endurain/core/auth/auth_service.dart';
import 'package:endurain/core/auth/auth_session_store.dart';
import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:endurain/core/network/api_client.dart';
import 'package:endurain/core/network/base_http_client.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../helpers/signed_in_api_client.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  group('ApiClient authenticated JSON verbs', () {
    test('getJsonObject attaches bearer + client headers and decodes the '
        'object', () async {
      final storage = SecureStorageService();
      await _seedSession(storage);
      final requests = <http.Request>[];
      final client = ApiClient(
        storage: storage,
        authService: AuthService(storage: storage),
        baseClient: BaseHttpClient(
          httpClient: MockClient((request) async {
            requests.add(request);
            return http.Response('{"id":7,"name":"ride"}', 200);
          }),
        ),
      );

      final data = await client.getJsonObject(
        '/api/v1/activities/7',
        failureCode: AppErrorCode.activityUploadFailed,
      );

      expect(data['id'], 7);
      expect(data['name'], 'ride');
      expect(requests, hasLength(1));
      expect(requests.single.method, 'GET');
      expect(
        requests.single.url.toString(),
        'https://example.test/api/v1/activities/7',
      );
      expect(requests.single.headers['Authorization'], 'Bearer access-1');
      expect(requests.single.headers['X-Client-Type'], 'mobile');
    });

    test('getJson decodes a JSON list', () async {
      final storage = SecureStorageService();
      await _seedSession(storage);
      final client = ApiClient(
        storage: storage,
        authService: AuthService(storage: storage),
        baseClient: BaseHttpClient(
          httpClient: MockClient((request) async {
            return http.Response('[1,2,3]', 200);
          }),
        ),
      );

      final data = await client.getJson(
        '/api/v1/activities',
        failureCode: AppErrorCode.activityUploadFailed,
      );

      expect(data, [1, 2, 3]);
    });

    test(
      'postJsonObject sends an encoded body with a JSON content type',
      () async {
        final storage = SecureStorageService();
        await _seedSession(storage);
        final requests = <http.Request>[];
        final client = ApiClient(
          storage: storage,
          authService: AuthService(storage: storage),
          baseClient: BaseHttpClient(
            httpClient: MockClient((request) async {
              requests.add(request);
              return http.Response('{"created":true}', 200);
            }),
          ),
        );

        final data = await client.postJsonObject(
          '/api/v1/activities',
          body: {'name': 'morning run'},
          failureCode: AppErrorCode.activityUploadFailed,
        );

        expect(data['created'], true);
        expect(requests.single.method, 'POST');
        expect(
          requests.single.headers['Content-Type'],
          startsWith('application/json'),
        );
        expect(jsonDecode(requests.single.body), {'name': 'morning run'});
      },
    );

    test(
      'patchJsonObject sends the body with its If-Match precondition',
      () async {
        final storage = SecureStorageService();
        await _seedSession(storage);
        final requests = <http.Request>[];
        final client = ApiClient(
          storage: storage,
          authService: AuthService(storage: storage),
          baseClient: BaseHttpClient(
            httpClient: MockClient((request) async {
              requests.add(request);
              return http.Response('{"activity_type":"walk"}', 200);
            }),
          ),
        );

        final data = await client.patchJsonObject(
          '/api/v1/activities/7',
          body: {'activity_type': 'walk'},
          ifMatch: '"3"',
          failureCode: AppErrorCode.activityUploadFailed,
          expectedOrigin: 'https://example.test',
        );

        expect(data['activity_type'], 'walk');
        expect(requests.single.method, 'PATCH');
        expect(requests.single.headers['If-Match'], '"3"');
        expect(requests.single.headers['Authorization'], 'Bearer access-1');
        expect(
          requests.single.headers['Content-Type'],
          startsWith('application/json'),
        );
        expect(jsonDecode(requests.single.body), {'activity_type': 'walk'});
      },
    );

    test(
      'patchJsonObject resends the body after refreshing on a 401',
      () async {
        final storage = SecureStorageService();
        await _seedSession(storage);
        final bodies = <String>[];
        final client = ApiClient(
          storage: storage,
          authService: AuthService(
            storage: storage,
            httpClient: MockClient((request) async {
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
          ),
          baseClient: BaseHttpClient(
            httpClient: MockClient((request) async {
              bodies.add(request.body);
              return bodies.length == 1
                  ? http.Response('{"detail":"expired"}', 401)
                  : http.Response('{"id":7}', 200);
            }),
          ),
        );

        await client.patchJsonObject(
          '/api/v1/activities/7',
          body: {'activity_type': 'hike'},
          ifMatch: '"3"',
          failureCode: AppErrorCode.activityUploadFailed,
        );

        expect(bodies, [
          '{"activity_type":"hike"}',
          '{"activity_type":"hike"}',
        ]);
      },
    );

    test('postJsonObject names the request and its precondition', () async {
      final requests = <http.Request>[];
      final client = await signedInApiClient((request) async {
        requests.add(request);
        return http.Response('{}', 201);
      });

      await client.postJsonObject(
        '/api/v1/health/steps',
        body: {'steps': 1},
        idempotencyKey: 'key-1',
        ifMatch: '"2"',
        failureCode: AppErrorCode.healthRecordsSaveFailed,
      );
      await client.postJsonObject(
        '/api/v1/health/steps',
        failureCode: AppErrorCode.healthRecordsSaveFailed,
      );

      expect(requests.first.headers['Idempotency-Key'], '"key-1"');
      expect(requests.first.headers['If-Match'], '"2"');
      expect(requests.last.headers, isNot(contains('Idempotency-Key')));
      expect(requests.last.headers, isNot(contains('If-Match')));
    });

    test('putJsonObject sends the body with its precondition', () async {
      final requests = <http.Request>[];
      final client = await signedInApiClient((request) async {
        requests.add(request);
        return http.Response('{"version":2}', 200);
      });

      final data = await client.putJsonObject(
        '/api/v1/health/data-sources/priorities/steps',
        body: {'data_source_ids': <String>[]},
        ifMatch: '"1"',
        failureCode: AppErrorCode.healthRecordsSaveFailed,
      );

      expect(data['version'], 2);
      expect(requests.single.method, 'PUT');
      expect(requests.single.headers['If-Match'], '"1"');
      expect(jsonDecode(requests.single.body), {'data_source_ids': <String>[]});
    });

    test('delete takes an answer without a body', () async {
      final requests = <http.Request>[];
      final client = await signedInApiClient((request) async {
        requests.add(request);
        return http.Response('', 204);
      });

      await client.delete(
        '/api/v1/health/steps/7',
        ifMatch: '"1"',
        failureCode: AppErrorCode.healthRecordsSaveFailed,
      );

      expect(requests.single.method, 'DELETE');
      expect(requests.single.headers['If-Match'], '"1"');
      expect(requests.single.body, isEmpty);
    });

    test('delete reports the status of a refusal', () async {
      final client = await signedInApiClient(
        (_) async => http.Response('{"detail":"stale"}', 412),
      );

      await expectLater(
        client.delete(
          '/api/v1/health/steps/7',
          ifMatch: '"1"',
          failureCode: AppErrorCode.healthRecordsSaveFailed,
        ),
        throwsA(
          isA<AppException>()
              .having(
                (e) => e.code,
                'code',
                AppErrorCode.healthRecordsSaveFailed,
              )
              .having((e) => e.statusCode, 'statusCode', 412),
        ),
      );
    });

    test('patchJsonObject reports the status of a refused edit', () async {
      final storage = SecureStorageService();
      await _seedSession(storage);
      final client = ApiClient(
        storage: storage,
        authService: AuthService(storage: storage),
        baseClient: BaseHttpClient(
          httpClient: MockClient((request) async {
            return http.Response('{"detail":"stale"}', 412);
          }),
        ),
      );

      await expectLater(
        client.patchJsonObject(
          '/api/v1/activities/7',
          body: {'activity_type': 'walk'},
          ifMatch: '"3"',
          failureCode: AppErrorCode.activityUploadFailed,
        ),
        throwsA(
          isA<AppException>()
              .having((e) => e.code, 'code', AppErrorCode.activityUploadFailed)
              .having((e) => e.statusCode, 'statusCode', 412),
        ),
      );
    });

    test('refreshes the token and retries once after a 401', () async {
      final storage = SecureStorageService();
      await _seedSession(storage);
      final authHeaders = <String?>[];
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
        baseClient: BaseHttpClient(
          httpClient: MockClient((request) async {
            authHeaders.add(request.headers['Authorization']);
            if (authHeaders.length == 1) {
              return http.Response('{"detail":"expired"}', 401);
            }
            return http.Response('{"id":7}', 200);
          }),
        ),
      );

      final data = await client.getJsonObject(
        '/api/v1/activities/7',
        failureCode: AppErrorCode.activityUploadFailed,
      );

      expect(data['id'], 7);
      expect(authHeaders, ['Bearer access-1', 'Bearer access-2']);
      expect((await _readSession(storage))?.accessToken, 'access-2');
    });

    test('retries with the token another request already refreshed instead '
        'of rotating the refresh token again', () async {
      final storage = SecureStorageService();
      await _seedSession(storage);
      var refreshes = 0;
      final authService = AuthService(
        storage: storage,
        httpClient: MockClient((request) async {
          refreshes++;
          return http.Response(
            jsonEncode({
              'access_token': 'access-${refreshes + 1}',
              'refresh_token': 'refresh-${refreshes + 1}',
              'session_id': 'session-${refreshes + 1}',
              'expires_in': 3600,
            }),
            200,
          );
        }),
      );
      // The second request's 401 arrives only after the first request has
      // refreshed the session and retried.
      final releaseSecond401 = Completer<void>();
      final staleRequests = <String>[];
      final client = ApiClient(
        storage: storage,
        authService: authService,
        baseClient: BaseHttpClient(
          httpClient: MockClient((request) async {
            if (request.headers['Authorization'] == 'Bearer access-1') {
              staleRequests.add(request.url.path);
              if (staleRequests.length == 2) await releaseSecond401.future;
              return http.Response('{"detail":"expired"}', 401);
            }
            return http.Response('{"id":7}', 200);
          }),
        ),
      );

      final first = client.getJsonObject(
        '/api/v1/activities/7',
        failureCode: AppErrorCode.activityUploadFailed,
      );
      final second = client.getJsonObject(
        '/api/v1/activities/8',
        failureCode: AppErrorCode.activityUploadFailed,
      );
      await first;
      releaseSecond401.complete();
      await second;

      expect(staleRequests, hasLength(2));
      expect(refreshes, 1);
      expect((await _readSession(storage))?.refreshToken, 'refresh-2');
    });

    test('throws sessionExpired when a 401 persists after refresh', () async {
      final storage = SecureStorageService();
      await _seedSession(storage);
      final authService = AuthService(
        storage: storage,
        httpClient: MockClient((request) async {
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
        baseClient: BaseHttpClient(
          httpClient: MockClient((request) async {
            return http.Response('{"detail":"expired"}', 401);
          }),
        ),
      );

      await expectLater(
        client.getJsonObject(
          '/api/v1/activities/7',
          failureCode: AppErrorCode.activityUploadFailed,
        ),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.sessionExpired,
          ),
        ),
      );
    });

    test('throws transientAuthUnavailable when the post-401 refresh fails '
        'transiently', () async {
      final storage = SecureStorageService();
      await _seedSession(storage);
      final authService = AuthService(
        storage: storage,
        httpClient: MockClient((request) async {
          // 5xx keeps the session (transient) rather than clearing it.
          return http.Response('{"detail":"unavailable"}', 503);
        }),
      );
      final client = ApiClient(
        storage: storage,
        authService: authService,
        baseClient: BaseHttpClient(
          httpClient: MockClient((request) async {
            return http.Response('{"detail":"expired"}', 401);
          }),
        ),
      );

      await expectLater(
        client.getJsonObject(
          '/api/v1/activities/7',
          failureCode: AppErrorCode.activityUploadFailed,
        ),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.transientAuthUnavailable,
          ),
        ),
      );
      expect((await _readSession(storage))?.accessToken, 'access-1');
    });

    test('throws notAuthenticated without a committed session', () async {
      final storage = SecureStorageService();
      final client = ApiClient(
        storage: storage,
        authService: AuthService(storage: storage),
        baseClient: BaseHttpClient(
          httpClient: MockClient((request) async {
            fail('No request should be made without a session.');
          }),
        ),
      );

      await expectLater(
        client.getJsonObject(
          '/api/v1/activities/7',
          failureCode: AppErrorCode.activityUploadFailed,
        ),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.notAuthenticated,
          ),
        ),
      );
    });

    test('surfaces the failure code on a non-200 response', () async {
      final storage = SecureStorageService();
      await _seedSession(storage);
      final client = ApiClient(
        storage: storage,
        authService: AuthService(storage: storage),
        baseClient: BaseHttpClient(
          httpClient: MockClient((request) async {
            return http.Response('{"detail":"nope"}', 500);
          }),
        ),
      );

      await expectLater(
        client.getJsonObject(
          '/api/v1/activities/7',
          failureCode: AppErrorCode.fetchServerSettingsFailed,
        ),
        throwsA(
          isA<AppException>()
              .having(
                (e) => e.code,
                'code',
                AppErrorCode.fetchServerSettingsFailed,
              )
              .having((e) => e.details, 'details', 'nope'),
        ),
      );
    });

    test('rejects a request scoped to another login profile before the '
        'network call', () async {
      final storage = SecureStorageService();
      await _seedSession(storage, accountId: '42');
      final client = ApiClient(
        storage: storage,
        authService: AuthService(storage: storage),
        baseClient: BaseHttpClient(
          httpClient: MockClient((request) async {
            fail('A profile mismatch must be rejected before any request.');
          }),
        ),
      );

      await expectLater(
        client.getJsonObject(
          '/api/v1/activities/7',
          failureCode: AppErrorCode.activityUploadFailed,
          expectedProfileId: '99',
        ),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.notAuthenticated,
          ),
        ),
      );
    });
  });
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
