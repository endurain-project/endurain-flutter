import 'package:endurain/core/models/server_version.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ServerVersion.tryParse', () {
    test('reads the version the server reports, with or without a v', () {
      expect(ServerVersion.tryParse('v0.21.0'), const ServerVersion(0, 21, 0));
      expect(ServerVersion.tryParse('0.22.3'), const ServerVersion(0, 22, 3));
    });

    test('ignores a pre-release suffix', () {
      expect(
        ServerVersion.tryParse('v0.22.0-beta1'),
        const ServerVersion(0, 22, 0),
      );
    });

    test('returns null for text that is not a version', () {
      expect(ServerVersion.tryParse(null), isNull);
      expect(ServerVersion.tryParse(''), isNull);
      expect(ServerVersion.tryParse('dev'), isNull);
      expect(ServerVersion.tryParse('v0.22'), isNull);
      expect(ServerVersion.tryParse(22), isNull);
      // Too large for an int.
      expect(ServerVersion.tryParse('999999999999999999999999.22.0'), isNull);
    });
  });

  group('ServerVersion.isSupported', () {
    test('accepts the minimum and anything newer', () {
      expect(ServerVersion.minimumSupported.isSupported, isTrue);
      expect(ServerVersion.minimumSupported, const ServerVersion(2027, 1, 0));
      expect(ServerVersion.tryParse('v2027.1.0-beta1')!.isSupported, isTrue);
      expect(const ServerVersion(2027, 1, 1).isSupported, isTrue);
      expect(const ServerVersion(2027, 2, 0).isSupported, isTrue);
      expect(const ServerVersion(2028, 1, 0).isSupported, isTrue);
    });

    test('refuses an older server', () {
      expect(const ServerVersion(0, 22, 9).isSupported, isFalse);
      expect(const ServerVersion(2027, 0, 9).isSupported, isFalse);
    });
  });

  test('prints as major.minor.patch', () {
    expect(const ServerVersion(0, 21, 0).toString(), '0.21.0');
  });
}
