import 'package:endurain/core/models/app_exception.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppException', () {
    test('renders the code name alone when no context is present', () {
      const exception = AppException(AppErrorCode.sessionExpired);

      expect(exception.code, AppErrorCode.sessionExpired);
      expect(exception.details, isNull);
      expect(exception.cause, isNull);
      expect(exception.toString(), 'sessionExpired');
    });

    test('appends server details to the description', () {
      const exception = AppException(
        AppErrorCode.loginFailed,
        details: 'Bad credentials',
      );

      expect(exception.toString(), 'loginFailed: Bad credentials');
    });

    test('from keeps an app error and wraps any other', () {
      const known = AppException(AppErrorCode.sessionExpired);
      final other = StateError('boom');

      expect(
        AppException.from(known, fallback: AppErrorCode.loginError),
        same(known),
      );
      final wrapped = AppException.from(
        other,
        fallback: AppErrorCode.loginError,
      );
      expect(wrapped.code, AppErrorCode.loginError);
      expect(wrapped.cause, same(other));
    });

    test('appends the underlying cause to the description', () {
      final cause = StateError('boom');
      final exception = AppException(AppErrorCode.loginError, cause: cause);

      expect(exception.toString(), 'loginError: $cause');
    });

    test('includes both details and cause when present', () {
      const exception = AppException(
        AppErrorCode.tokenExchangeFailed,
        details: 'context',
        cause: FormatException('bad'),
      );

      expect(
        exception.toString(),
        'tokenExchangeFailed: context: ${const FormatException('bad')}',
      );
    });
  });
}
