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
  });
}
