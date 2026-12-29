import 'package:endurain/core/localization/app_locales.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/utils/error_localizations.dart';
import 'package:endurain/features/activity/models/activity_upload_state.dart';
import 'package:endurain/features/activity/widgets/activity_upload_status_panel.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('ActivityUploadStatusPanel', () {
    testWidgets('shows uploading state without actions', (tester) async {
      await tester.pumpWidget(
        const _TestApp(
          child: ActivityUploadStatusPanel(
            status: ActivityUploadStatus.uploading,
            error: null,
            onRetry: null,
            onDone: null,
            onDelete: null,
          ),
        ),
      );

      expect(find.text(AppLocalizationsEn().activityUploading), findsOneWidget);
      expect(find.text(AppLocalizationsEn().activityRetryUpload), findsNothing);
      expect(find.text(AppLocalizationsEn().activityDone), findsNothing);
      expect(find.text(AppLocalizationsEn().activityDeleteLocal), findsNothing);
    });

    testWidgets('announces each step of the upload, with why it failed', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final l10n = AppLocalizationsEn();
      Future<SemanticsNode> show(
        ActivityUploadStatus status,
        String text, [
        AppException? error,
      ]) async {
        await tester.pumpWidget(
          _TestApp(
            child: ActivityUploadStatusPanel(
              status: status,
              error: error,
              onRetry: () {},
              onDone: () {},
              onDelete: () {},
            ),
          ),
        );
        return tester.getSemantics(find.text(text));
      }

      // Shown only until the upload starts on its own.
      expect(
        await show(ActivityUploadStatus.idle, l10n.activityUploadReady),
        matchesSemantics(label: l10n.activityUploadReady),
      );
      for (final (status, text) in [
        (ActivityUploadStatus.uploading, l10n.activityUploading),
        (ActivityUploadStatus.uploaded, l10n.activityUploaded),
        (
          ActivityUploadStatus.awaitingSignIn,
          l10n.activityUploadAwaitingSignIn,
        ),
      ]) {
        expect(
          await show(status, text),
          matchesSemantics(label: text, isLiveRegion: true),
        );
      }
      const error = AppException(AppErrorCode.activityUploadFailed);
      for (final (status, text) in [
        (ActivityUploadStatus.failed, l10n.activityUploadFailed),
        (ActivityUploadStatus.cleanupFailed, l10n.activityUploadCleanupFailed),
      ]) {
        expect(
          await show(status, text, error),
          matchesSemantics(
            label: '$text\n${localizedErrorMessage(error, l10n)}',
            isLiveRegion: true,
          ),
        );
      }
      handle.dispose();
    });

    testWidgets('shows uploaded state with non-destructive done action', (
      tester,
    ) async {
      var done = false;
      var viewedHistory = false;
      var deleted = false;

      await tester.pumpWidget(
        _TestApp(
          child: ActivityUploadStatusPanel(
            status: ActivityUploadStatus.uploaded,
            error: null,
            onRetry: null,
            onDone: () => done = true,
            onDelete: () => deleted = true,
            onViewHistory: () => viewedHistory = true,
          ),
        ),
      );

      expect(find.text(AppLocalizationsEn().activityUploaded), findsOneWidget);
      expect(find.text(AppLocalizationsEn().activityDone), findsOneWidget);
      expect(
        find.text(AppLocalizationsEn().activityViewHistory),
        findsOneWidget,
      );
      expect(
        find.text(AppLocalizationsEn().activityDeleteLocal),
        findsOneWidget,
      );

      await tester.tap(find.text(AppLocalizationsEn().activityDone));
      await tester.tap(find.text(AppLocalizationsEn().activityViewHistory));
      await tester.tap(find.text(AppLocalizationsEn().activityDeleteLocal));

      expect(done, isTrue);
      expect(viewedHistory, isTrue);
      expect(deleted, isTrue);
    });

    testWidgets('shows failed state with retry and delete actions', (
      tester,
    ) async {
      var retried = false;
      var deleted = false;

      await tester.pumpWidget(
        _TestApp(
          child: ActivityUploadStatusPanel(
            status: ActivityUploadStatus.failed,
            error: const AppException(AppErrorCode.activityUploadNotConfigured),
            onRetry: () => retried = true,
            onDone: null,
            onDelete: () => deleted = true,
          ),
        ),
      );

      expect(
        find.text(AppLocalizationsEn().activityUploadFailed),
        findsOneWidget,
      );
      expect(
        find.text(AppLocalizationsEn().errorActivityUploadNotConfigured),
        findsOneWidget,
      );

      // A failed upload stays queued for retry, so it can be dismissed too.
      expect(find.text(AppLocalizationsEn().activityDone), findsOneWidget);

      await tester.tap(find.text(AppLocalizationsEn().activityRetryUpload));
      await tester.tap(find.text(AppLocalizationsEn().activityDeleteLocal));

      expect(retried, isTrue);
      expect(deleted, isTrue);
    });

    for (final status in [
      ActivityUploadStatus.awaitingSignIn,
      ActivityUploadStatus.idle,
    ]) {
      testWidgets('lets a saved activity be dismissed when ${status.name}', (
        tester,
      ) async {
        var done = false;
        var viewedHistory = false;
        var deleted = false;

        await tester.pumpWidget(
          _TestApp(
            child: ActivityUploadStatusPanel(
              status: status,
              error: null,
              onRetry: () {},
              onDone: () => done = true,
              onDelete: () => deleted = true,
              onViewHistory: () => viewedHistory = true,
            ),
          ),
        );

        final l10n = AppLocalizationsEn();
        expect(
          find.text(
            status == ActivityUploadStatus.awaitingSignIn
                ? l10n.activityUploadAwaitingSignIn
                : l10n.activityUploadReady,
          ),
          findsOneWidget,
        );
        expect(find.text(l10n.activityRetryUpload), findsNothing);

        await tester.tap(find.text(l10n.activityDone));
        await tester.tap(find.text(l10n.activityViewHistory));
        await tester.tap(find.text(l10n.activityDeleteLocal));

        expect(done, isTrue);
        expect(viewedHistory, isTrue);
        expect(deleted, isTrue);
      });
    }

    testWidgets('shows cleanup failure without retry action', (tester) async {
      var deleted = false;

      await tester.pumpWidget(
        _TestApp(
          child: ActivityUploadStatusPanel(
            status: ActivityUploadStatus.cleanupFailed,
            error: const AppException(AppErrorCode.activityLocalDeleteFailed),
            onRetry: () {},
            onDone: null,
            onDelete: () => deleted = true,
          ),
        ),
      );

      expect(
        find.text(AppLocalizationsEn().activityUploadCleanupFailed),
        findsOneWidget,
      );
      expect(
        find.text(AppLocalizationsEn().errorActivityLocalDeleteFailed),
        findsOneWidget,
      );
      expect(find.text(AppLocalizationsEn().activityRetryUpload), findsNothing);
      expect(find.text(AppLocalizationsEn().activityDone), findsOneWidget);

      await tester.tap(find.text(AppLocalizationsEn().activityDeleteLocal));

      expect(deleted, isTrue);
    });
  });
}

class _TestApp extends StatelessWidget {
  const _TestApp({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );
  }
}
