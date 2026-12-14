import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Architecture guard: dependencies point inward.
///
/// `core/` and `shared/` are foundations that features build on, so they must
/// not import `features/` or `app/`. `app/` is the composition root (DI,
/// router, shell widgets) and is the only layer allowed to know every feature,
/// so features must not import it either: they take collaborators through
/// constructors and read shared state from `shared/`.
void main() {
  final import = RegExp(r"import 'package:endurain/(features|app)/");
  final appImport = RegExp(r"import 'package:endurain/app/");

  List<File> dartFilesUnder(String dir) => [
    for (final entity in Directory(dir).listSync(recursive: true))
      if (entity is File && entity.path.endsWith('.dart')) entity,
  ];

  for (final layer in ['lib/core', 'lib/shared']) {
    test('$layer does not import features/ or app/', () {
      final offenders = [
        for (final file in dartFilesUnder(layer))
          if (import.hasMatch(file.readAsStringSync())) file.path,
      ];

      expect(
        offenders,
        isEmpty,
        reason:
            '$layer must stay free of feature and composition-root code. '
            'Move the wiring into lib/app or the code into its feature. '
            'Offending files: ${offenders.join(', ')}',
      );
    });
  }

  test('lib/features does not import app/', () {
    final offenders = [
      for (final file in dartFilesUnder('lib/features'))
        if (appImport.hasMatch(file.readAsStringSync())) file.path,
    ];

    expect(
      offenders,
      isEmpty,
      reason:
          'Features must not depend on the composition root. Take the '
          'collaborator through a constructor, or move shared widget state '
          'into lib/shared. Offending files: ${offenders.join(', ')}',
    );
  });
}
