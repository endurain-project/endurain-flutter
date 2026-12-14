import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Architecture guard: Swift logs keep error text private.
///
/// An error's description can carry file paths or identifiers, so it is
/// logged at the default (private) level, as `AppLogger` documents; only
/// non-sensitive codes (a stage name, an error domain) are `.public`.
void main() {
  const roots = [
    'ios/Runner',
    'ios/Shared',
    'ios/EndurainWatch',
    'ios/EndurainLiveActivity',
  ];
  final publicErrorText = RegExp(
    r'\\\([\w.]*(localizedDescription|[Mm]essage|[Ee]rror)\s*,\s*'
    r'privacy:\s*\.public\)',
  );

  test('Swift logs no error text as public', () {
    final offenders = <String>[];
    for (final root in roots) {
      for (final entity in Directory(root).listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.swift')) {
          continue;
        }
        final lines = entity.readAsLinesSync();
        for (var index = 0; index < lines.length; index++) {
          if (publicErrorText.hasMatch(lines[index])) {
            offenders.add('${entity.path}:${index + 1}');
          }
        }
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'Log error text with privacy: .private (or the default): '
          '${offenders.join(', ')}',
    );
  });
}
