import 'dart:async';

import 'package:endurain/features/health/services/health_plugin_setup.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';

void main() {
  test('configures the plugin once', () async {
    final health = _FakeHealth();
    final setup = HealthPluginSetup(health);

    final first = setup.ensureConfigured();
    final second = setup.ensureConfigured();
    health.attempts.single.complete();
    await Future.wait([first, second]);
    await setup.ensureConfigured();

    expect(health.attempts, hasLength(1));
  });

  test('a failure reaches every waiting caller and is tried again', () async {
    final health = _FakeHealth();
    final setup = HealthPluginSetup(health);

    final first = expectLater(setup.ensureConfigured(), throwsStateError);
    final second = expectLater(setup.ensureConfigured(), throwsStateError);
    health.attempts.single.completeError(StateError('no device'));
    await Future.wait([first, second]);

    final retry = setup.ensureConfigured();
    health.attempts.last.complete();
    await retry;

    expect(health.attempts, hasLength(2));
  });
}

class _FakeHealth extends Health {
  /// One per [configure] call, completed by the test.
  final List<Completer<void>> attempts = [];

  @override
  Future<void> configure() {
    final attempt = Completer<void>();
    attempts.add(attempt);
    return attempt.future;
  }
}
