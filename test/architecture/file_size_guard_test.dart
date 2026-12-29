import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Most lines a source file may have, so that it stays small enough to review.
const int _maxLines = 500;

/// Source roots checked, with the file extension each one holds. Generated
/// localizations (lib/l10n) are excluded.
const Map<String, String> _roots = {
  'lib': '.dart',
  'android/app/src/main/kotlin': '.kt',
  'android/app/src/watchLinkNone/kotlin': '.kt',
  'android/app/src/watchLinkPlay/kotlin': '.kt',
  'android/wear/src/main/kotlin': '.kt',
  'android/watch_shared/common/kotlin': '.kt',
  'android/watch_shared/watch/kotlin': '.kt',
  'ios/Runner': '.swift',
  'ios/EndurainWatch': '.swift',
  'ios/EndurainLiveActivity': '.swift',
  'ios/Shared': '.swift',
};

void main() {
  Iterable<File> sources() sync* {
    for (final MapEntry(key: root, value: extension) in _roots.entries) {
      for (final entity in Directory(root).listSync(recursive: true)) {
        if (entity is File &&
            entity.path.endsWith(extension) &&
            !entity.path.startsWith('lib/l10n/')) {
          yield entity;
        }
      }
    }
  }

  test('source files stay within the line limit', () {
    final offenders = <String>[];
    for (final file in sources()) {
      final lines = file.readAsLinesSync().length;
      if (lines > _maxLines) {
        offenders.add('${file.path}: $lines lines');
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'Split these files into smaller, focused units of at most '
          '$_maxLines lines.\n'
          '${offenders.join('\n')}',
    );
  });
}
