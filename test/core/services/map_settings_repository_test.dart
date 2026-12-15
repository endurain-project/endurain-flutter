import 'package:endurain/core/config/app_config.dart';
import 'package:endurain/core/constants/map_constants.dart';
import 'package:endurain/core/models/server_settings.dart';
import 'package:endurain/core/services/map_settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_preferences_store.dart';

void main() {
  const originA = 'https://a.example';
  const originB = 'https://b.example';
  const tileUrl = 'https://tiles.example.test/{z}/{x}/{y}.png';
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakePreferencesStore prefs;
  late MapSettingsRepository repository;

  setUp(() {
    prefs = FakePreferencesStore();
    repository = MapSettingsRepository(preferences: prefs);
  });

  ServerSettings tiles({String? url, String? attribution}) {
    return ServerSettings.fromJson({
      'tileserver_url': ?url,
      'tileserver_attribution': ?attribution,
    });
  }

  Future<void> saveTiles(String origin, {String? url, String? attribution}) {
    return repository.saveFromServerSettings(
      tiles(url: url, attribution: attribution),
      origin: origin,
    );
  }

  group('MapSettingsRepository', () {
    test('uses the default tile server when none is stored', () async {
      expect(
        await repository.getTileServerUrl(),
        MapConstants.defaultTileServerUrl,
      );
      expect(await repository.getTileAttribution(origin: originA), isNull);
    });

    group('saveFromServerSettings', () {
      test('stores the server tile URL and attribution', () async {
        await saveTiles(originA, url: tileUrl, attribution: ' (c) Example ');

        expect(await repository.getTileServerUrl(origin: originA), tileUrl);
        expect(
          await repository.getTileAttribution(origin: originA),
          '(c) Example',
        );
      });

      test('keeps different connection origins isolated', () async {
        await saveTiles(originA, url: tileUrl, attribution: 'Example');

        expect(
          await repository.getTileServerUrl(origin: originB),
          MapConstants.defaultTileServerUrl,
        );
        expect(await repository.getTileAttribution(origin: originB), isNull);
      });

      test(
        'replaces a URL stored for the server with the server one',
        () async {
          // A URL entered by hand in an earlier app version.
          await prefs.write(
            key: 'tile_server_url',
            value: 'https://mine.example.test/{z}/{x}/{y}.png',
          );

          await saveTiles('', url: tileUrl);

          expect(await repository.getTileServerUrl(), tileUrl);
        },
      );

      for (final (name, url) in [
        ('sets no tile URL', null),
        ('sends an empty tile URL', ''),
        ('sends an invalid tile URL', 'not a url'),
        ('sends a URL without placeholders', 'https://tiles.test/tile.png'),
        (
          'sends a placeholder the map cannot fill',
          'https://tiles.test/{z}/{x}/{y}.png?key={apikey}',
        ),
      ]) {
        test('clears the stored source when the server $name', () async {
          await saveTiles(originA, url: tileUrl, attribution: 'Example');

          await saveTiles(originA, url: url, attribution: 'Ignored');

          expect(
            await repository.getTileServerUrl(origin: originA),
            MapConstants.defaultTileServerUrl,
          );
          expect(await repository.getTileAttribution(origin: originA), isNull);
        });
      }

      test('clears the attribution when the server sets none', () async {
        await saveTiles(originA, url: tileUrl, attribution: 'Example');

        await saveTiles(originA, url: tileUrl, attribution: ' ');

        expect(await repository.getTileServerUrl(origin: originA), tileUrl);
        expect(await repository.getTileAttribution(origin: originA), isNull);
      });

      test('accepts the z/x/y placeholders with s, r and d', () async {
        const url = 'https://{s}.tiles.test/{z}/{x}/{y}{r}.png?size={d}';

        await saveTiles(originA, url: url);

        expect(await repository.getTileServerUrl(origin: originA), url);
      });

      test('clears a host the build does not allow', () async {
        final restricted = MapSettingsRepository(
          preferences: prefs,
          config: const AppConfig(
            allowedTileServerHosts: {'tiles.allowed.test'},
          ),
        );

        await restricted.saveFromServerSettings(
          tiles(url: 'https://tiles.blocked.test/{z}/{x}/{y}.png'),
          origin: originA,
        );

        expect(
          await restricted.getTileServerUrl(origin: originA),
          MapConstants.defaultTileServerUrl,
        );
      });
    });

    test(
      'falls back to the default when a stored URL is no longer allowed',
      () async {
        // Stored while any tile host was permitted.
        await saveTiles(
          originA,
          url: 'https://tiles.blocked.test/{z}/{x}/{y}.png',
        );

        // A later build tightens the allowlist so the stored host is rejected;
        // reading must not serve a host that current policy no longer allows.
        final restricted = MapSettingsRepository(
          preferences: prefs,
          config: const AppConfig(
            allowedTileServerHosts: {'tiles.allowed.test'},
          ),
        );

        expect(
          await restricted.getTileServerUrl(origin: originA),
          MapConstants.defaultTileServerUrl,
        );
      },
    );

    test('serves the default for a stored URL without placeholders', () async {
      // Stored by an earlier build that did not check the template.
      await prefs.write(
        key: 'tile_server_url',
        value: 'https://tiles.test/tile.png',
      );

      expect(
        await repository.getTileServerUrl(),
        MapConstants.defaultTileServerUrl,
      );
    });

    test('notifies after storing server settings', () async {
      final changes = TileServerUrlChanges();
      addTearDown(changes.dispose);
      final notifying = MapSettingsRepository(
        preferences: prefs,
        changes: changes,
      );
      var notified = 0;
      changes.addListener(() => notified++);

      await notifying.saveFromServerSettings(
        tiles(url: tileUrl),
        origin: originA,
      );
      await notifying.saveFromServerSettings(tiles(), origin: originA);

      expect(notified, 2);
    });
  });
}
