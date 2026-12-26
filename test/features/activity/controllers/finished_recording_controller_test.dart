import 'dart:async';

import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/activity/controllers/finished_recording_controller.dart';
import 'package:endurain/features/activity/models/activity_recording_state.dart';
import 'package:endurain/features/activity/models/activity_upload_state.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/finished_recording_fakes.dart';
import '../../../helpers/recording_controller_factory.dart';

void main() {
  late SavedRecordRepository repository;
  late GatedUploadService uploads;

  FinishedRecordingController build({
    bool signedIn = true,
    Future<void> Function()? onStored,
  }) {
    final controller = FinishedRecordingController(
      uploadService: uploads,
      repository: repository,
      finalizer: createTestFinalizer(repository),
      isUploadAuthorized: () async => signedIn,
      onStored: onStored,
    );
    addTearDown(controller.dispose);
    return controller;
  }

  /// Saves the recording the repository already holds.
  Future<void> save(FinishedRecordingController controller) async {
    final error = await controller.save(
      state: ActivityRecordingState(status: ActivityRecordingStatus.completed),
      id: savedRecord.id,
      pages: const Stream.empty(),
      connectionOrigin: null,
      connectionProfileId: null,
    );
    expect(error, isNull);
  }

  setUp(() {
    repository = SavedRecordRepository();
    uploads = GatedUploadService();
  });

  group('FinishedRecordingController', () {
    test('keeps a recording that was already saved', () async {
      final controller = build();

      await save(controller);

      expect(controller.record, same(savedRecord));
      expect(controller.uploadStatus, ActivityUploadStatus.idle);
    });

    test('hands a saved recording on to its upload', () async {
      var stored = 0;
      final controller = build(onStored: () async => stored++);
      await save(controller);
      final shown = <ActivityUploadStatus>[];
      controller.addListener(() => shown.add(controller.uploadStatus));

      await controller.handOver();
      expect(stored, 1);
      expect(controller.uploadStatus, ActivityUploadStatus.uploading);
      final repeated = controller.upload();
      final uploaded = savedRecord.copyWith(
        uploadStatus: LocalActivityUploadStatus.uploaded,
      );
      uploads.result.complete(uploaded);
      await repeated;

      expect(uploads.attempts, 1);
      expect(controller.record, same(uploaded));
      expect(shown, [
        ActivityUploadStatus.uploading,
        ActivityUploadStatus.uploaded,
      ]);
    });

    test(
      'waits for the sign-in instead of uploading while signed out',
      () async {
        final controller = build(signedIn: false);
        await save(controller);

        await controller.handOver();

        expect(controller.uploadStatus, ActivityUploadStatus.awaitingSignIn);
        expect(uploads.attempts, 0);
      },
    );

    test('uploads nothing before a recording is saved', () async {
      final controller = build();

      await controller.upload();

      expect(uploads.attempts, 0);
      expect(controller.uploadStatus, ActivityUploadStatus.idle);
    });

    test('an unexpected upload error is shown and can be retried', () async {
      final controller = build();
      await save(controller);
      final failing = controller.upload();
      uploads.result.completeError(StateError('no answer'));
      await failing;
      expect(controller.uploadStatus, ActivityUploadStatus.failed);
      expect(controller.uploadError?.code, AppErrorCode.activityUploadFailed);

      uploads.result = Completer()..complete(savedRecord);
      await controller.upload();

      expect(controller.uploadStatus, ActivityUploadStatus.uploaded);
      expect(controller.uploadError, isNull);
    });

    test('deletes the saved recording', () async {
      final controller = build();
      await save(controller);

      expect(await controller.delete(), isTrue);

      expect(repository.deleted, [savedRecord.id]);
    });

    test('has nothing to delete before a recording is saved', () async {
      final controller = build();

      expect(await controller.delete(), isTrue);

      expect(repository.deleted, isEmpty);
    });

    test('keeps the recording when it cannot be deleted', () async {
      const error = AppException(AppErrorCode.activityLocalDeleteFailed);
      repository.deleteError = error;
      final controller = build();
      await save(controller);

      expect(await controller.delete(), isFalse);

      expect(controller.record, same(savedRecord));
      expect(controller.uploadStatus, ActivityUploadStatus.cleanupFailed);
      expect(controller.uploadError, same(error));
    });

    test('clearing lets go of the recording but keeps it stored', () async {
      final controller = build(signedIn: false);
      await save(controller);
      await controller.handOver();

      controller.clear();

      expect(controller.record, isNull);
      expect(controller.uploadStatus, ActivityUploadStatus.idle);
      expect(repository.deleted, isEmpty);
    });
  });
}
