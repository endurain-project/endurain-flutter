import 'package:endurain/core/models/activity_file_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ActivityFileFormat', () {
    test('carries the extension and the MIME type of each format', () {
      expect(ActivityFileFormat.gpx.extension, '.gpx');
      expect(ActivityFileFormat.gpx.mimeType, 'application/gpx+xml');
      expect(ActivityFileFormat.tcx.extension, '.tcx');
      expect(ActivityFileFormat.tcx.mimeType, 'application/vnd.garmin.tcx+xml');
    });

    test('ofFileName matches the extension', () {
      expect(ActivityFileFormat.ofFileName('a_1.gpx'), ActivityFileFormat.gpx);
      expect(ActivityFileFormat.ofFileName('a_1.tcx'), ActivityFileFormat.tcx);
    });

    test('ofFileName returns null for any other name', () {
      expect(ActivityFileFormat.ofFileName('a_1.fit'), isNull);
      expect(ActivityFileFormat.ofFileName('a_1.gpx.tmp'), isNull);
      expect(ActivityFileFormat.ofFileName('gpx'), isNull);
      expect(ActivityFileFormat.ofFileName(''), isNull);
    });
  });
}
