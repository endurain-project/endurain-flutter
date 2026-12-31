import 'dart:async';
import 'dart:io';

import 'package:endurain/core/constants/api_constants.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/network/base_http_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('BaseHttpClient', () {
    group('default headers', () {
      test('includes client-type header on every GET', () async {
        String? capturedHeader;
        final client = BaseHttpClient(
          httpClient: MockClient((request) async {
            capturedHeader = request.headers[ApiConstants.clientTypeHeader];
            return http.Response('{}', 200);
          }),
        );

        await client.getJsonObject(
          Uri.parse('https://example.test/endpoint'),
          failureCode: AppErrorCode.fetchServerSettingsFailed,
        );

        expect(capturedHeader, ApiConstants.clientTypeValue);
      });

      test('includes client-type header on every POST', () async {
        String? capturedHeader;
        final client = BaseHttpClient(
          httpClient: MockClient((request) async {
            capturedHeader = request.headers[ApiConstants.clientTypeHeader];
            return http.Response('{}', 200);
          }),
        );

        await client.postJsonObject(
          Uri.parse('https://example.test/endpoint'),
          failureCode: AppErrorCode.loginFailed,
        );

        expect(capturedHeader, ApiConstants.clientTypeValue);
      });

      test('merges caller-supplied extra headers', () async {
        final captured = <String, String>{};
        final client = BaseHttpClient(
          httpClient: MockClient((request) async {
            captured.addAll(request.headers);
            return http.Response('{}', 200);
          }),
        );

        await client.getJsonObject(
          Uri.parse('https://example.test/endpoint'),
          extraHeaders: {'X-Custom': 'value'},
          failureCode: AppErrorCode.fetchServerSettingsFailed,
        );

        expect(
          captured[ApiConstants.clientTypeHeader],
          ApiConstants.clientTypeValue,
        );
        expect(captured['X-Custom'], 'value');
      });
    });

    group('getJsonObject', () {
      test('returns decoded JSON map on 200', () async {
        final client = BaseHttpClient(
          httpClient: MockClient(
            (_) async => http.Response('{"key":"value"}', 200),
          ),
        );

        final result = await client.getJsonObject(
          Uri.parse('https://example.test/endpoint'),
          failureCode: AppErrorCode.fetchServerSettingsFailed,
        );

        expect(result, {'key': 'value'});
      });

      test('throws with failureCode on non-200 response', () async {
        final client = BaseHttpClient(
          httpClient: MockClient(
            (_) async => http.Response('{"detail":"Not found"}', 404),
          ),
        );

        await expectLater(
          client.getJsonObject(
            Uri.parse('https://example.test/endpoint'),
            failureCode: AppErrorCode.fetchServerSettingsFailed,
          ),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              AppErrorCode.fetchServerSettingsFailed,
            ),
          ),
        );
      });
    });

    group('getJson', () {
      test('returns JSON list on 200', () async {
        final client = BaseHttpClient(
          httpClient: MockClient((_) async => http.Response('[1,2,3]', 200)),
        );

        final result = await client.getJson(
          Uri.parse('https://example.test/list'),
          failureCode: AppErrorCode.fetchProvidersFailed,
        );

        expect(result, [1, 2, 3]);
      });

      test('throws with failureCode on non-200 response', () async {
        final client = BaseHttpClient(
          httpClient: MockClient((_) async => http.Response('', 500)),
        );

        await expectLater(
          client.getJson(
            Uri.parse('https://example.test/list'),
            failureCode: AppErrorCode.fetchProvidersFailed,
          ),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              AppErrorCode.fetchProvidersFailed,
            ),
          ),
        );
      });
    });

    group('postJsonObject', () {
      test('sends JSON body with Content-Type header', () async {
        String? capturedBody;
        String? capturedContentType;
        final client = BaseHttpClient(
          httpClient: MockClient((request) async {
            capturedBody = request.body;
            capturedContentType =
                request.headers[ApiConstants.contentTypeHeader];
            return http.Response('{"ok":true}', 200);
          }),
        );

        await client.postJsonObject(
          Uri.parse('https://example.test/endpoint'),
          jsonBody: {'user': 'alice'},
          failureCode: AppErrorCode.loginFailed,
        );

        expect(capturedBody, '{"user":"alice"}');
        expect(capturedContentType, ApiConstants.contentTypeJson);
      });

      test('sends rawBody without auto Content-Type override', () async {
        String? capturedBody;
        String? capturedContentType;
        final client = BaseHttpClient(
          httpClient: MockClient((request) async {
            capturedBody = request.body;
            capturedContentType =
                request.headers[ApiConstants.contentTypeHeader];
            return http.Response('{"session_id":"s1"}', 200);
          }),
        );

        await client.postJsonObject(
          Uri.parse('https://example.test/login'),
          extraHeaders: {
            ApiConstants.contentTypeHeader:
                ApiConstants.contentTypeFormUrlEncoded,
          },
          rawBody: 'username=alice&password=secret',
          failureCode: AppErrorCode.loginFailed,
        );

        expect(capturedBody, 'username=alice&password=secret');
        expect(capturedContentType, ApiConstants.contentTypeFormUrlEncoded);
      });

      test('throws with failureCode on non-200 response', () async {
        final client = BaseHttpClient(
          httpClient: MockClient(
            (_) async => http.Response('{"detail":"Unauthorized"}', 401),
          ),
        );

        await expectLater(
          client.postJsonObject(
            Uri.parse('https://example.test/endpoint'),
            failureCode: AppErrorCode.loginFailed,
          ),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              AppErrorCode.loginFailed,
            ),
          ),
        );
      });
    });

    group('low-level get/post', () {
      test('returns raw response for caller inspection', () async {
        final client = BaseHttpClient(
          httpClient: MockClient((_) async => http.Response('OK', 204)),
        );

        final response = await client.get(
          Uri.parse('https://example.test/ping'),
        );

        expect(response.statusCode, 204);
        expect(response.body, 'OK');
      });
    });

    group('timeout', () {
      test(
        'throws requestTimeout when GET exceeds the configured duration',
        () async {
          final client = BaseHttpClient(
            httpClient: MockClient((_) async {
              await Future<void>.delayed(const Duration(seconds: 10));
              return http.Response('{}', 200);
            }),
            timeout: const Duration(milliseconds: 1),
          );

          await expectLater(
            client.get(Uri.parse('https://example.test/slow')),
            throwsA(
              isA<AppException>().having(
                (e) => e.code,
                'code',
                AppErrorCode.requestTimeout,
              ),
            ),
          );
        },
      );

      test(
        'throws requestTimeout when POST exceeds the configured duration',
        () async {
          final client = BaseHttpClient(
            httpClient: MockClient((_) async {
              await Future<void>.delayed(const Duration(seconds: 10));
              return http.Response('{}', 200);
            }),
            timeout: const Duration(milliseconds: 1),
          );

          await expectLater(
            client.post(Uri.parse('https://example.test/slow')),
            throwsA(
              isA<AppException>().having(
                (e) => e.code,
                'code',
                AppErrorCode.requestTimeout,
              ),
            ),
          );
        },
      );

      test('aborts a request that gets no answer in time', () async {
        final inner = _AbortRecordingClient();
        final client = BaseHttpClient(
          httpClient: inner,
          timeout: const Duration(milliseconds: 1),
        );

        await expectLater(
          client.post(Uri.parse('https://example.test/slow'), body: 'x'),
          _throwsCode(AppErrorCode.requestTimeout),
        );

        expect(inner.sawAbortable, isTrue);
        expect(inner.aborted, isTrue);
      });

      test('aborts a request whose body stops arriving', () async {
        final inner = _AbortRecordingClient(answerHeaders: true);
        final client = BaseHttpClient(
          httpClient: inner,
          timeout: const Duration(milliseconds: 1),
        );

        await expectLater(
          client.get(Uri.parse('https://example.test/slow')),
          _throwsCode(AppErrorCode.requestTimeout),
        );

        expect(inner.sawAbortable, isTrue);
        expect(inner.aborted, isTrue);
      });
    });

    group('transport failures', () {
      for (final error in <Exception>[
        const SocketException('Connection refused'),
        http.ClientException('Connection reset by peer'),
      ]) {
        test('reports ${error.runtimeType} as an unreachable server', () async {
          final client = BaseHttpClient(
            httpClient: MockClient((_) async => throw error),
          );

          await expectLater(
            client.get(Uri.parse('https://example.test/endpoint')),
            throwsA(
              isA<AppException>()
                  .having(
                    (e) => e.code,
                    'code',
                    AppErrorCode.networkUnavailable,
                  )
                  .having((e) => e.cause, 'cause', same(error))
                  .having((e) => e.isTransient, 'isTransient', isTrue),
            ),
          );
        });
      }

      test('reports a TLS failure as a failed secure connection', () async {
        const error = HandshakeException('Bad certificate');
        final client = BaseHttpClient(
          httpClient: MockClient((_) async => throw error),
        );

        await expectLater(
          client.get(Uri.parse('https://example.test/endpoint')),
          throwsA(
            isA<AppException>()
                .having(
                  (e) => e.code,
                  'code',
                  AppErrorCode.secureConnectionFailed,
                )
                .having((e) => e.cause, 'cause', same(error))
                .having((e) => e.isTransient, 'isTransient', isTrue),
          ),
        );
      });

      test('reports an abort it did not cause as an unreachable server', () {
        final aborted = http.RequestAbortedException();
        final client = BaseHttpClient(
          httpClient: MockClient((_) async => throw aborted),
        );

        expect(
          client.get(Uri.parse('https://example.test/endpoint')),
          throwsA(
            isA<AppException>()
                .having((e) => e.code, 'code', AppErrorCode.networkUnavailable)
                .having((e) => e.cause, 'cause', same(aborted)),
          ),
        );
      });

      test('passes any other error through unchanged', () {
        final client = BaseHttpClient(
          httpClient: MockClient((_) async => throw StateError('bug')),
        );

        expect(
          client.get(Uri.parse('https://example.test/endpoint')),
          throwsA(isA<StateError>()),
        );
      });
    });

    group('request body', () {
      test('sends a byte list as the body', () async {
        List<int>? captured;
        final client = BaseHttpClient(
          httpClient: MockClient((request) async {
            captured = request.bodyBytes;
            return http.Response('', 204);
          }),
        );

        await client.post(
          Uri.parse('https://example.test/bytes'),
          body: [1, 2],
        );

        expect(captured, [1, 2]);
      });

      test('sends a map as form fields', () async {
        Map<String, String>? captured;
        final client = BaseHttpClient(
          httpClient: MockClient((request) async {
            captured = request.bodyFields;
            return http.Response('', 204);
          }),
        );

        await client.post(
          Uri.parse('https://example.test/form'),
          body: {'grant_type': 'refresh_token'},
        );

        expect(captured, {'grant_type': 'refresh_token'});
      });
    });

    test('rejects an unsupported method', () {
      final client = BaseHttpClient(
        httpClient: MockClient((_) async => http.Response('', 200)),
      );

      expect(
        () => client.send('TRACE', Uri.parse('https://example.test/x')),
        _throwsCode(AppErrorCode.unsupportedHttpMethod),
      );
    });
    group('response size', () {
      test('refuses a body larger than the cap and stops reading', () async {
        var chunksPulled = 0;
        const chunk = 64 * 1024;
        final client = BaseHttpClient(
          httpClient: MockClient.streaming((request, _) async {
            Stream<List<int>> body() async* {
              while (true) {
                chunksPulled++;
                yield List<int>.filled(chunk, 0x20);
              }
            }

            return http.StreamedResponse(body(), 200);
          }),
        );

        await expectLater(
          client.get(Uri.parse('https://example.test/endpoint')),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              AppErrorCode.unexpectedResponseFormat,
            ),
          ),
        );
        // Reading stopped just past the cap instead of buffering forever.
        expect(
          chunksPulled,
          lessThanOrEqualTo(ApiConstants.maxResponseBytes ~/ chunk + 2),
        );
      });

      test('refuses a declared Content-Length over the cap unread and cancels '
          'the body', () async {
        // Never sends a byte: waiting for the body would time the test out.
        var cancelled = false;
        final body = StreamController<List<int>>(
          onCancel: () => cancelled = true,
        );
        addTearDown(body.close);
        final client = BaseHttpClient(
          httpClient: MockClient.streaming((request, _) async {
            return http.StreamedResponse(
              body.stream,
              200,
              contentLength: ApiConstants.maxResponseBytes + 1,
            );
          }),
        );

        await expectLater(
          client.get(Uri.parse('https://example.test/endpoint')),
          throwsA(isA<AppException>()),
        );
        // Cancelled, so the connection is let go rather than held unread.
        expect(cancelled, isTrue);
      });

      test('reads a body at the cap', () async {
        final client = BaseHttpClient(
          httpClient: MockClient((request) async {
            return http.Response.bytes(
              List<int>.filled(ApiConstants.maxResponseBytes, 0x20),
              200,
            );
          }),
        );

        final response = await client.get(
          Uri.parse('https://example.test/endpoint'),
        );

        expect(response.bodyBytes, hasLength(ApiConstants.maxResponseBytes));
      });
    });
  });
}

Matcher _throwsCode(AppErrorCode code) =>
    throwsA(isA<AppException>().having((e) => e.code, 'code', code));

/// Never answers on its own: it records whether the request can be aborted
/// and, once its abort trigger fires, fails the way `IOClient` does, before
/// the headers or (with [answerHeaders]) in the response body.
class _AbortRecordingClient extends http.BaseClient {
  _AbortRecordingClient({this.answerHeaders = false});

  final bool answerHeaders;
  bool? sawAbortable;
  bool aborted = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    sawAbortable = request is http.Abortable;
    final trigger = request is http.Abortable ? request.abortTrigger : null;
    if (trigger == null) {
      return Completer<http.StreamedResponse>().future;
    }
    if (!answerHeaders) {
      await trigger;
      aborted = true;
      throw http.RequestAbortedException(request.url);
    }
    final body = StreamController<List<int>>();
    unawaited(
      trigger.then((_) {
        aborted = true;
        body.addError(http.RequestAbortedException(request.url));
        return body.close();
      }),
    );
    return http.StreamedResponse(body.stream, 200);
  }
}
