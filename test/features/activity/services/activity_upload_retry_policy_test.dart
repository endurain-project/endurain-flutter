import 'dart:async';
import 'dart:io';

import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/activity/services/activity_upload_retry_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ActivityUploadFailures.isTransient', () {
    test('retries an unreachable server', () {
      expect(
        ActivityUploadFailures.isTransient(
          const AppException(
            AppErrorCode.networkUnavailable,
            cause: SocketException('Connection refused'),
          ),
        ),
        isTrue,
      );
    });

    test('retries a failed secure connection', () {
      expect(
        ActivityUploadFailures.isTransient(
          const AppException(
            AppErrorCode.secureConnectionFailed,
            cause: HandshakeException('Bad certificate'),
          ),
        ),
        isTrue,
      );
    });

    test('retries once the server has finished upgrading', () {
      expect(
        ActivityUploadFailures.isTransient(
          const AppException(AppErrorCode.serverUpgradeInProgress),
        ),
        isTrue,
      );
    });

    test('still retries an upload failure caused by an I/O error', () {
      expect(
        ActivityUploadFailures.isTransient(
          const AppException(
            AppErrorCode.activityUploadFailed,
            cause: SocketException('Connection refused'),
          ),
        ),
        isTrue,
      );
    });

    for (final status in [408, 429, 500, 503]) {
      test('retries a $status whatever text the server sent', () {
        expect(
          ActivityUploadFailures.isTransient(
            AppException(
              AppErrorCode.activityUploadFailed,
              statusCode: status,
              details: 'Server says no',
            ),
          ),
          isTrue,
        );
      });
    }

    for (final status in [400, 403, 404, 422]) {
      test('does not retry a $status', () {
        expect(
          ActivityUploadFailures.isTransient(
            AppException(
              AppErrorCode.activityUploadFailed,
              statusCode: status,
              details: 'HTTP 503',
            ),
          ),
          isFalse,
        );
      });
    }
  });

  group('ActivityUploadFailures.isServerWide', () {
    const serverWide = [
      AppException(AppErrorCode.networkUnavailable),
      AppException(AppErrorCode.secureConnectionFailed),
      AppException(AppErrorCode.requestTimeout),
      AppException(AppErrorCode.serverUpgradeInProgress),
      AppException(AppErrorCode.transientAuthUnavailable),
      // A Wi-Fi login page answered.
      AppException(AppErrorCode.unexpectedResponseFormat, isTransient: true),
      AppException(AppErrorCode.activityUploadFailed, statusCode: 408),
      AppException(AppErrorCode.activityUploadFailed, statusCode: 429),
      AppException(AppErrorCode.activityUploadFailed, statusCode: 502),
      AppException(AppErrorCode.activityUploadFailed, statusCode: 503),
      AppException(AppErrorCode.activityUploadFailed, statusCode: 504),
    ];
    for (final error in serverWide) {
      test('${error.code.name} ${error.statusCode ?? ''} is', () {
        expect(ActivityUploadFailures.isServerWide(error), isTrue);
      });
    }

    final ofOneUpload = {
      'a 500': const AppException(
        AppErrorCode.activityUploadFailed,
        statusCode: 500,
      ),
      'a file the server refuses': const AppException(
        AppErrorCode.activityUploadFailed,
        statusCode: 422,
      ),
      'a file the server is still processing': AppException(
        AppErrorCode.activityUploadFailed,
        cause: TimeoutException('Ingestion job did not finish'),
      ),
      'an earlier request with the same key': const AppException(
        AppErrorCode.activityUploadFailed,
        statusCode: 409,
        isTransient: true,
        retryAfter: Duration(seconds: 1),
      ),
      'a bug': StateError('bug'),
    };
    for (final MapEntry(key: name, value: error) in ofOneUpload.entries) {
      test('$name is not', () {
        expect(ActivityUploadFailures.isServerWide(error), isFalse);
      });
    }
  });
}
