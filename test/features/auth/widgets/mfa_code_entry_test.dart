import 'package:endurain/features/auth/widgets/mfa_step.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a code rejected after the screen closed is ignored', () {
    // The login screen sets the error once the server answers, which can be
    // after it was popped and disposed the entry.
    final entry = MfaCodeEntry()..dispose();

    expect(() => entry.error = 'Invalid code', returnsNormally);
  });

  test('switching the code kind clears the error and notifies', () {
    final entry = MfaCodeEntry();
    addTearDown(entry.dispose);
    var notified = 0;
    entry
      ..error = 'Invalid code'
      ..addListener(() => notified++)
      ..toggleKind();

    expect(entry.error, isNull);
    expect(notified, 1);
  });
}
