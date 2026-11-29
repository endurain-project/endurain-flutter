import 'package:endurain/app/local_data_deletion.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const profile = ConnectionProfile(
    id: 'https://example.test#user',
    origin: 'https://example.test',
    kind: ConnectionKind.selfHosted,
  );

  group('LocalDataDeletion', () {
    late List<String> calls;
    late bool recording;
    late ConnectionProfile? activeProfile;
    late Future<bool> Function() signOut;
    late Set<String> failingSteps;

    setUp(() {
      calls = <String>[];
      recording = false;
      activeProfile = profile;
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
      readActiveProfile: () async {
        calls.add('readProfile');
        return activeProfile;
      },
      signOut: () => signOut(),
      discardWatchSessions: step('discardWatchSessions'),
      deleteHealthData: (profileId) async {
        calls.add('deleteHealthData:$profileId');
      },
      deleteActivities: step('deleteActivities'),
      clearWatchLedger: step('clearWatchLedger'),
      clearLegacyProfileAliases: step('clearLegacyProfileAliases'),
      clearUsername: step('clearUsername'),
      clearDiagnostics: step('clearDiagnostics'),
    );

    test('signs out first, then deletes every store in order', () async {
      final signedOutOfServer = await deletion().signOutAndDelete();

      expect(signedOutOfServer, isTrue);
      expect(calls, [
        'readProfile',
        'signOut',
        'discardWatchSessions',
        'deleteHealthData:${profile.id}',
        'deleteActivities',
        'clearWatchLedger',
        'clearLegacyProfileAliases',
        'clearUsername',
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

    test('an unreadable session still deletes the data', () async {
      activeProfile = null;

      await deletion().signOutAndDelete();

      expect(calls, contains('deleteHealthData:null'));
      expect(calls.last, 'clearDiagnostics');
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
