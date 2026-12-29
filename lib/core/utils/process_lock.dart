import 'dart:async';
import 'dart:isolate';
import 'dart:ui';

/// A lock shared by every isolate of the app's process, by [name].
///
/// The app and the background Health import run on separate Flutter engines
/// in one process, each with its own objects, so a lock held in memory, or a
/// file lock (which belongs to the process), would not keep them apart.
///
/// The holder registers a port under [name], which only one isolate can do at
/// a time. A waiter asks that port to be told when the lock is free. An engine
/// destroyed while it holds the lock never answers, so a waiter takes the lock
/// over once it waited [staleAfter]; an action must finish well within that.
class ProcessLock {
  const ProcessLock(this.name, {required this.staleAfter});

  final String name;
  final Duration staleAfter;

  /// Runs [action] while no other holder of [name] runs one.
  Future<T> run<T>(Future<T> Function() action) async {
    final port = ReceivePort();
    final waiters = <SendPort>[];
    port.listen((message) {
      if (message is SendPort) {
        waiters.add(message);
        return;
      }
      // Sent by the release below, so every request to be told that was made
      // while the lock was held has arrived before it.
      port.close();
      for (final waiter in waiters) {
        waiter.send(null);
      }
    });
    try {
      await _acquire(port.sendPort);
      return await action();
    } finally {
      // Not after a waiter took the lock over.
      if (IsolateNameServer.lookupPortByName(name) == port.sendPort) {
        IsolateNameServer.removePortNameMapping(name);
      }
      port.sendPort.send(null);
    }
  }

  Future<void> _acquire(SendPort port) async {
    while (!IsolateNameServer.registerPortWithName(port, name)) {
      final holder = IsolateNameServer.lookupPortByName(name);
      if (holder == null) continue;
      final released = ReceivePort();
      holder.send(released.sendPort);
      // The holder may have let go between the lookup and the message, which
      // then never gets an answer.
      if (IsolateNameServer.lookupPortByName(name) == holder) {
        await released.first.timeout(
          staleAfter,
          onTimeout: () {
            if (IsolateNameServer.lookupPortByName(name) == holder) {
              IsolateNameServer.removePortNameMapping(name);
            }
          },
        );
      }
      released.close();
    }
  }
}
