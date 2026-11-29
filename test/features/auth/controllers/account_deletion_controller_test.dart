import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/auth/controllers/account_deletion_controller.dart';
import 'package:endurain/features/auth/models/account_deletion_requirements.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_account_deletion_service.dart';

void main() {
  group('AccountDeletionController', () {
    test('loads what the deletion needs', () async {
      final controller = _controller(
        service: FakeAccountDeletionService(
          requirements: const AccountDeletionRequirements(
            hasLocalPassword: true,
            mfaEnabled: true,
          ),
        ),
      );
      addTearDown(controller.dispose);

      await controller.load();

      expect(controller.isLoading, isFalse);
      expect(controller.requirements?.hasLocalPassword, isTrue);
      expect(controller.requirements?.mfaEnabled, isTrue);
    });

    test('rethrows a failed load and stops loading', () async {
      final controller = _controller(
        service: FakeAccountDeletionService(
          loadError: const AppException(AppErrorCode.accountDeletionLoadFailed),
        ),
      );
      addTearDown(controller.dispose);

      await expectLater(controller.load(), throwsA(isA<AppException>()));
      expect(controller.isLoading, isFalse);
      expect(controller.requirements, isNull);
    });

    test('deletes the account, then the local data', () async {
      final service = FakeAccountDeletionService();
      final calls = <String>[];
      service.onDelete = () => calls.add('server');
      final controller = _controller(
        service: service,
        signOutAndDeleteLocalData: () async {
          calls.add('local');
          return false;
        },
      );
      addTearDown(controller.dispose);

      final localDataError = await controller.deleteAccount(
        password: 'secret',
        mfaCode: '123456',
      );

      expect(localDataError, isNull);
      expect(calls, ['server', 'local']);
      expect(service.deletions, [('secret', '123456')]);
      expect(controller.isDeleting, isFalse);
    });

    test('refuses before reaching the server while recording', () async {
      final service = FakeAccountDeletionService();
      var localDeletions = 0;
      final controller = _controller(
        service: service,
        isRecordingInProgress: () => true,
        signOutAndDeleteLocalData: () async {
          localDeletions++;
          return true;
        },
      );
      addTearDown(controller.dispose);

      await expectLater(
        controller.deleteAccount(password: 'secret'),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.localDataDeleteRecordingInProgress,
          ),
        ),
      );
      expect(service.deletions, isEmpty);
      expect(localDeletions, 0);
    });

    test('keeps the local data when the server refuses', () async {
      var localDeletions = 0;
      final controller = _controller(
        service: FakeAccountDeletionService(
          deleteError: const AppException(
            AppErrorCode.accountDeletionStepUpFailed,
          ),
        ),
        signOutAndDeleteLocalData: () async {
          localDeletions++;
          return true;
        },
      );
      addTearDown(controller.dispose);

      await expectLater(
        controller.deleteAccount(password: 'wrong'),
        throwsA(
          isA<AppException>().having(
            (e) => e.code,
            'code',
            AppErrorCode.accountDeletionStepUpFailed,
          ),
        ),
      );
      expect(localDeletions, 0);
      expect(controller.isDeleting, isFalse);
    });

    test('returns the local-data error once the account is deleted', () async {
      const localError = AppException(AppErrorCode.localDataDeleteFailed);
      final controller = _controller(
        service: FakeAccountDeletionService(),
        signOutAndDeleteLocalData: () async => throw localError,
      );
      addTearDown(controller.dispose);

      expect(await controller.deleteAccount(password: 'secret'), localError);
    });
  });
}

AccountDeletionController _controller({
  required FakeAccountDeletionService service,
  bool Function()? isRecordingInProgress,
  Future<bool> Function()? signOutAndDeleteLocalData,
}) {
  return AccountDeletionController(
    service: service,
    isRecordingInProgress: isRecordingInProgress ?? () => false,
    signOutAndDeleteLocalData: signOutAndDeleteLocalData ?? () async => true,
  );
}
