import 'dart:async';
import 'dart:isolate';
import 'dart:ui';

import 'package:endurain/core/utils/process_lock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const lock = ProcessLock('process_lock_test', staleAfter: _staleAfter);

  tearDown(() => IsolateNameServer.removePortNameMapping(lock.name));

  test('runs one action at a time', () async {
    var running = 0;
    var mostRunning = 0;
    Future<int> action(int value) async {
      running++;
      if (running > mostRunning) mostRunning = running;
      await Future<void>.delayed(const Duration(milliseconds: 5));
      running--;
      return value;
    }

    final results = await Future.wait([
      for (var i = 0; i < 5; i++) lock.run(() => action(i)),
    ]);

    expect(results, [0, 1, 2, 3, 4]);
    expect(mostRunning, 1);
  });

  test('keeps out another isolate', () async {
    final messages = ReceivePort();
    addTearDown(messages.close);
    final isolate = await Isolate.spawn(_holdUntilTold, messages.sendPort);
    addTearDown(isolate.kill);
    final fromOther = StreamIterator<Object?>(messages);
    await fromOther.moveNext();
    final release = fromOther.current! as SendPort;

    var ran = false;
    final waiting = lock.run(() async => ran = true);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(ran, isFalse);

    release.send(null);
    await waiting;
    expect(ran, isTrue);
  });

  test('locks of another name do not wait', () async {
    final release = Completer<void>();
    final held = lock.run(() => release.future);

    const other = ProcessLock('process_lock_test_2', staleAfter: _staleAfter);
    expect(await other.run(() async => 'ran'), 'ran');

    release.complete();
    await held;
  });

  test('is free again after an action that failed', () async {
    await expectLater(
      lock.run<void>(() async => throw StateError('failed')),
      throwsStateError,
    );

    expect(await lock.run(() async => 'ran'), 'ran');
  });

  test('is taken over from an engine that was destroyed', () async {
    final gone = ReceivePort();
    IsolateNameServer.registerPortWithName(gone.sendPort, lock.name);
    gone.close();

    const impatient = ProcessLock(
      'process_lock_test',
      staleAfter: Duration(milliseconds: 20),
    );
    expect(await impatient.run(() async => 'ran'), 'ran');
    expect(IsolateNameServer.lookupPortByName(lock.name), isNull);
  });
}

/// Long enough that a test waiting it out times out.
const Duration _staleAfter = Duration(minutes: 5);

/// Holds the lock in its own isolate until a message arrives on the port it
/// sends to [ready].
Future<void> _holdUntilTold(SendPort ready) async {
  const lock = ProcessLock('process_lock_test', staleAfter: _staleAfter);
  await lock.run(() async {
    final release = ReceivePort();
    ready.send(release.sendPort);
    await release.first;
  });
}
