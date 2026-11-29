import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../helpers/every_lib_file.dart' as every_lib_file;

/// Architecture guard: every file under `lib/` is loaded by a test, so the
/// coverage gate counts it, at 0% when nothing runs it.
///
/// `flutter test --coverage` reports only the files a test loads, so a file
/// no test imports would otherwise escape the 80% / 60% thresholds.
void main() {
  const helperPath = 'test/helpers/every_lib_file.dart';

  test('the export-all helper loads the app', () {
    // A reference keeps the import used, which loads every exported file.
    expect(every_lib_file.AppStartup.configFromEnvironment, isNotNull);
  });

  test('the export-all helper lists every lib/ file', () {
    final exported =
        RegExp(r"^export 'package:endurain/(.+)';$", multiLine: true)
            .allMatches(File(helperPath).readAsStringSync())
            .map((match) => 'lib/${match.group(1)}')
            .toSet();
    final missing = [
      for (final entity in Directory('lib').listSync(recursive: true))
        if (entity is File &&
            entity.path.endsWith('.dart') &&
            !exported.contains(entity.path))
          entity.path,
    ]..sort();

    expect(
      missing,
      isEmpty,
      reason:
          'Add these lines to $helperPath, in sorted order, so the coverage '
          'gate counts the files:\n'
          '${missing.map((path) => "export 'package:endurain/${path.substring(4)}';").join('\n')}',
    );
  });
}
