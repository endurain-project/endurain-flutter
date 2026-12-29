import 'package:endurain/app/local_data_deletion.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LocalDataDeletion', () {
    late List<String> calls;
    late bool recording;
    late Future<bool> Function() signOut;
    late Set<String> failingSteps;

    setUp(() {
      calls = <String>[];
      recording = false;
      signOut = () async {
        calls.add('signOut');
        return true;
      };
      failingSteps = <String>{};
    });

    Future<void> Function() step(String name) => () async {
      calls.add(name);
      if (failingSteps.contains(name)) {
        throw StateError('$name failed');
      }
    };

    LocalDataDeletion deletion() => LocalDataDeletion(
      isRecordingInProgress: () => recording,
      signOut: () => signOut(),
      discardWatchSessions: step('discardWatchSessions'),
      deleteHealthData: step('deleteHealthData'),
      deleteActivities: step('deleteActivities'),
      deleteUploadFiles: step('deleteUploadFiles'),
      deleteSharedFiles: step('deleteSharedFiles'),
      deleteMapTiles: step('deleteMapTiles'),
      clearWatchLedger: step('clearWatchLedger'),
      clearLegacyProfileAliases: step('clearLegacyProfileAliases'),
      clearDiagnostics: step('clearDiagnostics'),
    );

    test('signs out first, then deletes every store in order', () async {
      final signedOutOfServer = await deletion().signOutAndDelete();

      expect(signedOutOfServer, isTrue);
      expect(calls, [
        'signOut',
        'discardWatchSessions',
        'deleteHealthData',
        'deleteActivities',
        'deleteUploadFiles',
        'deleteSharedFiles',
        'deleteMapTiles',
        'clearWatchLedger',
        'clearLegacyProfileAliases',
        'clearDiagnostics',
      ]);
    });

    test('returns whether the server-side sign-out succeeded', () async {
      signOut = () async => false;

      expect(await deletion().signOutAndDelete(), isFalse);
    });

    test('refuses before signing out while a recording is in progress', () {
      recording = true;

      expect(
        deletion().signOutAndDelete(),
        throwsA(
          isA<AppException>().having(
            (error) => error.code,
            'code',
            AppErrorCode.localDataDeleteRecordingInProgress,
          ),
        ),
      );
      expect(calls, isEmpty);
    });

    test('a failed step still runs the others, then reports it', () async {
      failingSteps = {'deleteActivities'};

      await expectLater(
        deletion().signOutAndDelete(),
        throwsA(
          isA<AppException>()
              .having(
                (error) => error.code,
                'code',
                AppErrorCode.localDataDeleteFailed,
              )
              .having((error) => error.cause, 'cause', isStateError),
        ),
      );
      expect(calls.last, 'clearDiagnostics');
    });

    test('a failed sign-out still deletes the data and is rethrown', () async {
      const failure = AppException(AppErrorCode.secureStorageDeleteFailed);
      signOut = () async => throw failure;

      await expectLater(deletion().signOutAndDelete(), throwsA(same(failure)));
      expect(calls.last, 'clearDiagnostics');
    });
  });
}
