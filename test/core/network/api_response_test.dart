import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/network/api_response.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

void main() {
  group('ApiResponse', () {
    test('decodes JSON objects', () {
      final response = http.Response('{"name":"endurain"}', 200);

      final data = ApiResponse.decodeJsonObject(response);

      expect(data, {'name': 'endurain'});
    });

    test('throws typed exception for unexpected JSON shape', () {
      final response = http.Response('["endurain"]', 200);

      expect(
        () => ApiResponse.decodeJsonObject(response),
        throwsA(
          isA<AppException>().having(
            (exception) => exception.code,
            'code',
            AppErrorCode.unexpectedResponseFormat,
          ),
        ),
      );
    });

    test('extracts server error details from supported keys', () {
      final response = http.Response('{"detail":"Invalid login"}', 400);

      final error = ApiResponse.failure(response, AppErrorCode.loginFailed);

      expect(error.code, AppErrorCode.loginFailed);
      expect(error.details, 'Invalid login');
      expect(error.statusCode, 400);
    });

    for (final status in [408, 429, 503]) {
      test('a $status failure carries its Retry-After', () {
        final response = http.Response(
          '',
          status,
          headers: {'retry-after': '30'},
        );

        final error = ApiResponse.failure(response, AppErrorCode.loginFailed);

        expect(error.retryAfter, const Duration(seconds: 30));
      });
    }

    test('a failure that is not a pacing refusal ignores Retry-After', () {
      final response = http.Response('', 400, headers: {'retry-after': '30'});

      final error = ApiResponse.failure(response, AppErrorCode.loginFailed);

      expect(error.retryAfter, isNull);
    });

    test('a malformed Retry-After is ignored', () {
      final response = http.Response('', 429, headers: {'retry-after': 'soon'});

      final error = ApiResponse.failure(response, AppErrorCode.loginFailed);

      expect(error.retryAfter, isNull);
    });

    test('uses plain body as error detail when response is not JSON', () {
      final response = http.Response(
        'Server unavailable',
        503,
        headers: {'content-type': 'text/plain'},
      );

      final error = ApiResponse.failure(
        response,
        AppErrorCode.fetchServerSettingsFailed,
      );

      expect(error.details, 'Server unavailable');
    });

    test('decodeOk decodes any 2xx answer, such as a 202 Accepted', () {
      final response = http.Response('{"id":"job-1"}', 202);

      final data = ApiResponse.decodeOk(
        response,
        AppErrorCode.loginFailed,
        ApiResponse.decodeJsonObject,
      );

      expect(data, {'id': 'job-1'});
    });

    test('decodeOk throws the failure code outside 2xx', () {
      final response = http.Response('{"detail":"Moved"}', 302);

      expect(
        () => ApiResponse.decodeOk(
          response,
          AppErrorCode.loginFailed,
          ApiResponse.decodeJsonObject,
        ),
        throwsA(
          isA<AppException>()
              .having((e) => e.code, 'code', AppErrorCode.loginFailed)
              .having((e) => e.statusCode, 'statusCode', 302),
        ),
      );
    });

    test('keeps the problem type of an RFC 9457 refusal', () {
      final response = http.Response(
        '{"type":"urn:endurain:error:step-up-failed","title":"Forbidden",'
        '"status":403,"detail":"Verification failed"}',
        403,
      );

      final error = ApiResponse.failure(response, AppErrorCode.loginFailed);

      expect(error.problemType, 'urn:endurain:error:step-up-failed');
      expect(error.details, 'Verification failed');
    });

    test('reports a server upgrade whatever the request was', () {
      final error = ApiResponse.failure(
        http.Response(
          '{"type":"urn:endurain:error:upgrade-in-progress","status":503}',
          503,
        ),
        AppErrorCode.loginFailed,
      );

      expect(error.code, AppErrorCode.serverUpgradeInProgress);
      expect(error.statusCode, 503);
      expect(error.isTransient, isTrue);
    });

    test('has no problem type for a body that is not a problem document', () {
      expect(
        ApiResponse.failure(
          http.Response('Server unavailable', 503),
          AppErrorCode.loginFailed,
        ).problemType,
        isNull,
      );
      expect(
        ApiResponse.failure(
          http.Response('{"type":42}', 400),
          AppErrorCode.loginFailed,
        ).problemType,
        isNull,
      );
    });

    group('errorDetail — bounding and sanitisation', () {
      test('returns null for an empty body', () {
        final response = http.Response('', 500);
        expect(ApiResponse.errorDetail(response), isNull);
      });

      test('returns short JSON detail as-is', () {
        final response = http.Response('{"detail":"bad request"}', 400);
        expect(ApiResponse.errorDetail(response), 'bad request');
      });

      test('truncates a JSON detail field longer than 200 characters', () {
        final long = 'A' * 250;
        final response = http.Response('{"detail":"$long"}', 400);
        final detail = ApiResponse.errorDetail(response);
        expect(detail, isNotNull);
        // Truncated to 200 chars + ellipsis character
        expect(detail!.length, 201);
        expect(detail.endsWith('\u2026'), isTrue);
      });

      test('truncates a plain-text body longer than 200 characters', () {
        final response = http.Response(
          'x' * 300,
          502,
          headers: {'content-type': 'text/plain; charset=utf-8'},
        );
        final detail = ApiResponse.errorDetail(response);
        expect(detail, isNotNull);
        expect(detail!.length, 201);
        expect(detail.endsWith('\u2026'), isTrue);
      });

      test('returns null for an HTML error page from a proxy', () {
        final response = http.Response(
          '<html><body><h1>502 Bad Gateway</h1></body></html>',
          502,
          headers: {'content-type': 'text/html'},
        );
        expect(ApiResponse.errorDetail(response), isNull);
      });

      test('returns null for a non-JSON body without a content type', () {
        final response = http.Response('<html>Bad Gateway</html>', 502);
        expect(ApiResponse.errorDetail(response), isNull);
      });

      test('returns null when JSON body is a non-map (array, etc.)', () {
        final response = http.Response('[1,2,3]', 400);
        expect(ApiResponse.errorDetail(response), isNull);
      });

      test('returns null when JSON map has no recognised error key', () {
        final response = http.Response('{"status":"unknown"}', 400);
        expect(ApiResponse.errorDetail(response), isNull);
      });

      test('prefers "detail" key over "message" and "error"', () {
        final response = http.Response(
          '{"detail":"from detail","message":"from message","error":"from error"}',
          400,
        );
        expect(ApiResponse.errorDetail(response), 'from detail');
      });

      test('falls back to RFC 9457 "title" when "detail" is absent', () {
        final response = http.Response(
          '{"type":"about:blank","title":"Not Found","status":404}',
          404,
        );
        expect(ApiResponse.errorDetail(response), 'Not Found');
      });

      test('falls back to "title" when "detail" is blank', () {
        final response = http.Response(
          '{"detail":"  ","title":"Not Found","status":404}',
          404,
        );
        expect(ApiResponse.errorDetail(response), 'Not Found');
      });

      test('falls back to "message" when "detail" is absent', () {
        final response = http.Response(
          '{"message":"from message","error":"from error"}',
          400,
        );
        expect(ApiResponse.errorDetail(response), 'from message');
      });
    });
  });
}
