import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/utils/error_localizations.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/l10n/app_localizations_pt.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = AppLocalizationsEn();

  group('localizedErrorMessage', () {
    test('localizes app exceptions without details', () {
      expect(
        localizedErrorMessage(
          const AppException(AppErrorCode.sessionExpired),
          l10n,
        ),
        l10n.errorSessionExpired,
      );
    });

    test('says the server could not be reached', () {
      expect(
        localizedErrorMessage(
          const AppException(
            AppErrorCode.networkUnavailable,
            cause: 'Connection refused',
          ),
          l10n,
        ),
        l10n.errorNetworkUnavailable,
      );
    });

    test('says a setting could not be saved', () {
      expect(
        localizedErrorMessage(
          const AppException(
            AppErrorCode.settingSaveFailed,
            cause: 'No space left on device',
          ),
          l10n,
        ),
        l10n.errorSettingSaveFailed,
      );
    });

    test('says the server is being upgraded', () {
      expect(
        localizedErrorMessage(
          const AppException(
            AppErrorCode.serverUpgradeInProgress,
            details: 'The server is upgrading its stored data',
          ),
          l10n,
        ),
        l10n.errorServerUpgradeInProgress,
      );
    });

    test('names the server version the app needs', () {
      for (final details in [null, '0.22.3']) {
        expect(
          localizedErrorMessage(
            AppException(
              AppErrorCode.serverVersionUnsupported,
              details: details,
            ),
            l10n,
          ),
          l10n.errorServerVersionUnsupported('2027.1.0'),
        );
      }
    });

    test('says "too many attempts" for a rate-limited sign-in step', () {
      for (final code in [
        AppErrorCode.loginFailed,
        AppErrorCode.mfaVerificationFailed,
        AppErrorCode.passwordChangeFailed,
        AppErrorCode.signUpFailed,
        AppErrorCode.signUpResendFailed,
        AppErrorCode.tokenExchangeFailed,
      ]) {
        expect(
          localizedErrorMessage(
            AppException(code, details: 'Demasiados pedidos', statusCode: 429),
            l10n,
          ),
          l10n.errorTooManyRequests,
        );
      }
      // Other statuses keep the server's reason.
      expect(
        localizedErrorMessage(
          const AppException(
            AppErrorCode.loginFailed,
            details: 'Locked',
            statusCode: 423,
          ),
          l10n,
        ),
        l10n.errorLoginFailedWithDetails('Locked'),
      );
    });

    test(
      'a refused password sign-in also covers an account not yet active',
      () {
        expect(
          localizedErrorMessage(
            const AppException(
              AppErrorCode.loginFailed,
              details: 'Incorrect username or password',
              statusCode: 401,
            ),
            l10n,
          ),
          l10n.errorLoginInvalidCredentials,
        );
      },
    );

    test('localizes sign-up refusals by status', () {
      String message(int status, {String? details}) => localizedErrorMessage(
        AppException(
          AppErrorCode.signUpFailed,
          details: details,
          statusCode: status,
        ),
        l10n,
      );
      expect(message(403, details: 'Off'), l10n.errorSignUpDisabled);
      expect(message(409, details: 'Taken'), l10n.errorSignUpUsernameTaken);
      expect(
        message(422, details: 'Password is too short'),
        l10n.errorSignUpFailedWithDetails('Password is too short'),
      );
      expect(message(500), l10n.errorSignUpFailed);
      // A failed resend comes after the account exists, so it never says
      // the account could not be created.
      expect(
        localizedErrorMessage(
          const AppException(AppErrorCode.signUpResendFailed, statusCode: 500),
          l10n,
        ),
        l10n.errorSignUpResendFailed,
      );
      expect(
        localizedErrorMessage(
          const AppException(AppErrorCode.signUpResendFailed, statusCode: 403),
          l10n,
        ),
        l10n.errorSignUpDisabled,
      );
      expect(
        localizedErrorMessage(
          const AppException(AppErrorCode.signUpStepUnsupported),
          l10n,
        ),
        l10n.errorSignUpStepUnsupported,
      );
    });

    test('localizes the upload refusals the server documents', () {
      String message(String details) => localizedErrorMessage(
        AppException(AppErrorCode.activityUploadFailed, details: details),
        l10n,
      );
      expect(
        message('mfa_enrolment_required'),
        l10n.errorActivityMfaEnrolmentRequired,
      );
      expect(message('file_too_large'), l10n.errorActivityFileTooLarge);
      expect(
        message('unsupported_file_type'),
        l10n.errorActivityUnsupportedFileType,
      );
    });

    test('localizes app exceptions with server details', () {
      expect(
        localizedErrorMessage(
          const AppException(
            AppErrorCode.loginFailed,
            details: 'Bad credentials',
          ),
          l10n,
        ),
        l10n.errorLoginFailedWithDetails('Bad credentials'),
      );
    });

    test('localizes ingestion job error codes of a failed upload', () {
      final expected = <String, String>{
        'unsupported_format': l10n.errorActivityIngestionUnsupportedFormat,
        'invalid_file': l10n.errorActivityIngestionInvalidFile,
        'no_activities_found': l10n.errorActivityIngestionNoActivitiesFound,
        'processing_failed': l10n.errorActivityIngestionProcessingFailed,
        'provider_unavailable': l10n.errorActivityIngestionProviderUnavailable,
      };

      for (final entry in expected.entries) {
        expect(
          localizedErrorMessage(
            AppException(AppErrorCode.activityUploadFailed, details: entry.key),
            l10n,
          ),
          entry.value,
        );
      }
      expect(expected.values.toSet(), hasLength(expected.length));
    });

    test('shows an unknown upload failure detail as before', () {
      expect(
        localizedErrorMessage(
          const AppException(
            AppErrorCode.activityUploadFailed,
            details: 'HTTP 422',
          ),
          l10n,
        ),
        l10n.errorActivityUploadFailedWithDetails('HTTP 422'),
      );
    });

    test('localizes ingestion job error codes in other languages', () {
      final pt = AppLocalizationsPt();

      expect(
        localizedErrorMessage(
          const AppException(
            AppErrorCode.activityUploadFailed,
            details: 'unsupported_format',
          ),
          pt,
        ),
        'O formato do ficheiro não é suportado',
      );
    });

    test('strips plain Exception prefix from fallback errors', () {
      expect(
        localizedErrorMessage(Exception('Network failed'), l10n),
        'Network failed',
      );
    });

    test('returns the raw string for non-Exception errors', () {
      expect(localizedErrorMessage('plain error', l10n), 'plain error');
    });

    for (final AppLocalizations locale in <AppLocalizations>[
      AppLocalizationsEn(),
      AppLocalizationsPt(),
    ]) {
      test(
        'maps every error code to a non-empty message (${locale.localeName})',
        () {
          for (final code in AppErrorCode.values) {
            final withoutDetails = localizedErrorMessage(
              AppException(code),
              locale,
            );
            expect(
              withoutDetails,
              isNotEmpty,
              reason: '$code without details (${locale.localeName})',
            );

            final withDetails = localizedErrorMessage(
              AppException(code, details: 'boundary-detail'),
              locale,
            );
            expect(
              withDetails,
              isNotEmpty,
              reason: '$code with details (${locale.localeName})',
            );
          }
        },
      );
    }
  });
}
