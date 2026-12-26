import 'dart:async';

import 'package:endurain/shared/state/saved_setting.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/setting_save_failure.dart';

/// A stored number whose reads and writes finish when the test says so.
class _GatedStorage {
  int stored = 1;
  final List<Completer<void>> reads = [];
  final List<Completer<void>> writes = [];

  Future<int> read() async {
    final value = stored;
    final gate = Completer<void>();
    reads.add(gate);
    await gate.future;
    return value;
  }

  Future<void> write(int value) async {
    final gate = Completer<void>();
    writes.add(gate);
    await gate.future;
    stored = value;
  }
}

void main() {
  late _GatedStorage storage;
  late SavedSetting<int> setting;
  late List<int> shown;

  setUp(() {
    storage = _GatedStorage();
    shown = [];
    setting = SavedSetting(
      initial: 1,
      read: storage.read,
      write: storage.write,
      onChanged: () => shown.add(setting.value),
    );
  });

  test('shows a choice at once and says it was stored', () async {
    final save = setting.save(2);

    expect(setting.value, 2);
    expect(shown, [2]);
    await pumpEventQueue();
    storage.writes.single.complete();

    expect(await save, isTrue);
    expect(storage.stored, 2);
    expect(shown, [2]);
  });

  test('does not store the value already shown', () async {
    expect(await setting.save(1), isFalse);

    expect(storage.writes, isEmpty);
    expect(shown, isEmpty);
  });

  test('goes back to the stored value and throws when a save fails', () async {
    final save = expectLater(setting.save(2), throwsSettingSaveFailed);
    await pumpEventQueue();
    storage.writes.single.completeError(StateError('disk full'));
    await save;

    expect(setting.value, 1);
    expect(shown, [2, 1]);
  });

  test('saves one change at a time, in order', () async {
    final first = setting.save(2);
    final second = setting.save(3);
    await pumpEventQueue();
    expect(storage.writes, hasLength(1));

    storage.writes[0].complete();
    expect(await first, isTrue);
    await pumpEventQueue();
    storage.writes[1].complete();

    expect(await second, isTrue);
    expect(storage.stored, 3);
    expect(setting.value, 3);
  });

  test('only the last of several failed saves throws', () async {
    final first = setting.save(2);
    final second = expectLater(setting.save(3), throwsSettingSaveFailed);
    await pumpEventQueue();
    storage.writes[0].completeError(StateError('disk full'));

    expect(await first, isFalse);
    expect(setting.value, 3);
    await pumpEventQueue();
    storage.writes[1].completeError(StateError('disk full'));
    await second;

    expect(setting.value, 1);
  });

  test('goes back to an earlier change that was stored', () async {
    final first = setting.save(2);
    final second = expectLater(setting.save(3), throwsSettingSaveFailed);
    await pumpEventQueue();
    storage.writes[0].complete();
    await first;
    await pumpEventQueue();
    storage.writes[1].completeError(StateError('disk full'));
    await second;

    expect(setting.value, 2);
    expect(storage.stored, 2);
  });

  test('does not throw when the failed choice is what is stored', () async {
    final first = setting.save(2);
    final second = setting.save(1);
    await pumpEventQueue();
    storage.writes[0].completeError(StateError('disk full'));
    await first;
    await pumpEventQueue();
    storage.writes[1].completeError(StateError('disk full'));

    expect(await second, isFalse);
    expect(setting.value, 1);
  });

  test('loads the stored value', () async {
    storage.stored = 5;
    final load = setting.load();
    await pumpEventQueue();
    storage.reads.single.complete();
    await load;

    expect(setting.value, 5);
  });

  test('keeps its value when the read fails', () async {
    final load = setting.load();
    await pumpEventQueue();
    storage.reads.single.completeError(StateError('unreadable'));
    await load;

    expect(setting.value, 1);
  });

  test('a slow read does not undo a newer choice', () async {
    final load = setting.load();
    await pumpEventQueue();
    final save = setting.save(2);
    await pumpEventQueue();
    storage.writes.single.complete();
    await save;
    storage.reads.single.complete();
    await load;

    expect(setting.value, 2);
  });

  test('a read waits for a save in progress', () async {
    final save = setting.save(2);
    final load = setting.load();
    await pumpEventQueue();
    expect(storage.reads, isEmpty);

    storage.writes.single.complete();
    await save;
    await pumpEventQueue();
    storage.reads.single.complete();
    await load;

    expect(setting.value, 2);
  });
}
