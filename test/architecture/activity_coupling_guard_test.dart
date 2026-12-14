import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Architecture guard: the features built on the activity feature reach into
/// it only through the files listed here.
///
/// The map used to import eleven activity files (dialogs, countdown services,
/// formatters, ...) to host the recording flow; health, watch and
/// account_migration had grown their own lists unchecked. Helpers shared with
/// activity belong in lib/core or lib/shared instead (as `RetryBackoff` and
/// `LazyListSection` do). Adding to a list should be a deliberate decision,
/// not a side effect of a convenient import.
void main() {
  const allowedActivityImports = <String, Set<String>>{
    'map': {'controllers/activity_recording_controller.dart'},
    'health': {
      'models/activity_type.dart',
      'models/local_activity_record.dart',
      'repositories/local_activity_repository.dart',
      'services/activity_track_metrics_calculator.dart',
      'services/activity_upload_queue.dart',
      'services/gpx_route_parser.dart',
      'services/gpx_track_samples.dart',
      'widgets/activity_stats_formatter_scope.dart',
      'widgets/activity_type_label.dart',
    },
    'watch': {
      'models/active_activity_session.dart',
      'models/activity_recording_state.dart',
      'models/recorded_activity_point.dart',
      'models/recorded_track.dart',
      'repositories/local_activity_repository.dart',
      'services/activity_finalizer.dart',
      'services/recorded_track_reader.dart',
    },
    'account_migration': {'repositories/local_activity_repository.dart'},
  };

  final activityImport = RegExp(
    r"import 'package:endurain/features/activity/([a-z_/]+\.dart)'",
  );

  for (final MapEntry(key: feature, value: allowed)
      in allowedActivityImports.entries) {
    test('$feature imports only the allowed activity files', () {
      final dir = Directory('lib/features/$feature');
      expect(dir.existsSync(), isTrue, reason: 'Run from the package root.');

      final offenders = <String>[];
      for (final entity in dir.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) {
          continue;
        }
        for (final match in activityImport.allMatches(
          entity.readAsStringSync(),
        )) {
          final target = match.group(1)!;
          if (!allowed.contains(target)) {
            offenders.add('${entity.path} -> activity/$target');
          }
        }
      }

      expect(
        offenders,
        isEmpty,
        reason:
            'Share what both need from lib/core or lib/shared, or compose the '
            'UI inside the activity feature, instead of importing it into '
            '$feature. Offending imports: ${offenders.join(', ')}',
      );
    });
  }
}
