import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The files each feature may import from other features, lowest feature
/// first: a feature uses only features listed above it, so none of them can
/// depend on each other in a circle.
///
/// Adding a file here should be a deliberate decision, not a side effect of a
/// convenient import. What two features need belongs in `lib/core` or
/// `lib/shared`; a single collaborator is a constructor parameter wired in
/// `lib/app`.
const _allowedImports = <String, Map<String, Set<String>>>{
  // The tile URL saved after sign-in is injected by the composition root.
  'auth': {},
  'sensors': {},
  'activity': {},
  'health_records': {},
  // An imported workout becomes a local activity.
  'health': {
    'activity': {
      'models/activity_type.dart',
      'models/local_activity_record.dart',
      'repositories/local_activity_repository.dart',
      'services/activity_track_metrics_calculator.dart',
      'services/activity_upload_queue.dart',
      'services/track_samples.dart',
      'widgets/activity_stats_formatter_scope.dart',
      'widgets/activity_type_label.dart',
    },
  },
  // The map hosts the recording flow and shows the live sensor readings.
  'map': {
    'activity': {'controllers/activity_recording_controller.dart'},
    'sensors': {
      'models/sensor_connection_status.dart',
      'models/sensor_measurement.dart',
      'services/sensor_service.dart',
    },
  },
  // A watch session becomes a local activity.
  'watch': {
    'activity': {
      'models/active_activity_session.dart',
      'models/activity_recording_state.dart',
      'models/recorded_activity_point.dart',
      'models/recorded_track.dart',
      'repositories/local_activity_repository.dart',
      'services/activity_finalizer.dart',
      'services/recorded_track_reader.dart',
    },
  },
  // The device access screen shows the Health access. The screens of another
  // feature's preferences live in that feature.
  'settings': {
    'health': {
      'controllers/health_access_controller.dart',
      'models/health_sdk_status.dart',
    },
  },
  // The migration moves the data of both to the new profile id.
  'account_migration': {
    'activity': {'repositories/local_activity_repository.dart'},
    'health': {
      'repositories/health_import_repository.dart',
      'repositories/health_sync_settings_repository.dart',
    },
  },
};

/// Architecture guard: features depend on each other only as
/// [_allowedImports] says.
void main() {
  final featureImport = RegExp(
    r'''\b(?:import|export)\s+['"]package:endurain/features/([^/'"]+)/([^'"]+)['"]''',
  );

  test('the table lists every feature', () {
    final features = {
      for (final entity in Directory('lib/features').listSync())
        if (entity is Directory) entity.uri.pathSegments.reversed.skip(1).first,
    };

    expect(_allowedImports.keys.toSet(), features);
  });

  test('a feature uses only features listed above it', () {
    final features = _allowedImports.keys.toList();
    final offenders = [
      for (final (index, feature) in features.indexed)
        for (final target in _allowedImports[feature]!.keys)
          if (!features.take(index).contains(target)) '$feature -> $target',
    ];

    expect(
      offenders,
      isEmpty,
      reason:
          'Allowing this could make features depend on each other in a '
          'circle. Share the code from lib/core or lib/shared, or inject it '
          'from lib/app.',
    );
  });

  for (final MapEntry(key: feature, value: targets)
      in _allowedImports.entries) {
    test('$feature imports what the table allows, and all of it', () {
      final allowed = {
        for (final MapEntry(key: target, value: files) in targets.entries)
          for (final file in files) '$target/$file',
      };
      final used = <String>{};
      final offenders = <String>[];
      for (final entity in Directory(
        'lib/features/$feature',
      ).listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        for (final match in featureImport.allMatches(
          entity.readAsStringSync(),
        )) {
          if (match.group(1) == feature) continue;
          final target = '${match.group(1)}/${match.group(2)}';
          used.add(target);
          if (!allowed.contains(target)) {
            offenders.add('${entity.path} -> $target');
          }
        }
      }

      expect(
        offenders,
        isEmpty,
        reason:
            'Share what both features need from lib/core or lib/shared, or '
            'inject it from lib/app, instead of importing it.',
      );
      expect(
        allowed.difference(used),
        isEmpty,
        reason:
            'Nothing in $feature imports these: remove them from the table.',
      );
    });
  }
}
