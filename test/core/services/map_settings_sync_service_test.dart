import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/auth/server_settings_service.dart';
import 'package:endurain/core/constants/map_constants.dart';
import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/server_settings.dart';
import 'package:endurain/core/services/map_settings_repository.dart';
import 'package:endurain/core/services/map_settings_sync_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../helpers/fake_preferences_store.dart';
import '../../helpers/recording_diagnostics.dart';

void main() {
  const origin = 'https://example.test';
  const tileUrl = 'https://tiles.example.test/{z}/{x}/{y}.png';
  TestWidgetsFlutterBinding.ensureInitialized();

  late MapSettingsRepository repository;
  late RecordingDiagnostics diagnostics;
  late List<Uri> requests;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    repository = MapSettingsRepository(preferences: FakePreferencesStore());
    diagnostics = RecordingDiagnostics();
    requests = [];
  });

  MapSettingsSyncService service({
    String? signedInOrigin = origin,
    required Future<http.Response> Function() answer,
  }) {
    return MapSettingsSyncService(
      serverSettings: ServerSettingsService(
        storage: SecureStorageService(),
        httpClient: MockClient((request) {
          requests.add(request.url);
          return answer();
        }),
      ),
      repository: repository,
      authenticatedOrigin: () async => signedInOrigin,
      diagnostics: diagnostics,
    );
  }

  test('stores the signed-in server tile source', () async {
    await service(
      answer: () async => http.Response(
        '{"tileserver_url":"$tileUrl","tileserver_attribution":"Example"}',
        200,
      ),
    ).sync();

    expect(requests.single.origin, origin);
    expect(await repository.getTileServerUrl(origin: origin), tileUrl);
    expect(await repository.getTileAttribution(origin: origin), 'Example');
  });

  test('clears the stored source when the server sets none', () async {
    await repository.saveFromServerSettings(
      ServerSettings.fromJson({'tileserver_url': tileUrl}),
      origin: origin,
    );

    await service(answer: () async => http.Response('{}', 200)).sync();

    expect(
      await repository.getTileServerUrl(origin: origin),
      MapConstants.defaultTileServerUrl,
    );
  });

  test('does nothing while signed out', () async {
    await service(
      signedInOrigin: null,
      answer: () async => http.Response('{}', 200),
    ).sync();

    expect(requests, isEmpty);
  });

  test('keeps the stored source and records a failed request', () async {
    await repository.saveFromServerSettings(
      ServerSettings.fromJson({'tileserver_url': tileUrl}),
      origin: origin,
    );

    await service(answer: () async => throw http.ClientException('offline'))
        .sync();

    expect(await repository.getTileServerUrl(origin: origin), tileUrl);
    expect(diagnostics.events, [DiagnosticsEvents.mapSettingsSyncFailed]);
  });
}
