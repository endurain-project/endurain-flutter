import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_range.dart';
import 'package:endurain/features/health/repositories/health_metric_settings_repository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_preferences_store.dart';

void main() {
  const profile = 'profile-a';
  const otherProfile = 'profile-b';
  const defaultKinds = {
    HealthMetricKind.steps,
    HealthMetricKind.sleep,
    HealthMetricKind.weight,
  };

  late HealthMetricSettingsRepository settings;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    settings = HealthMetricSettingsRepository(
      preferences: FakePreferencesStore(),
      storage: SecureStorageService(),
    );
  });

  test('starts with water off, 30 days and nothing automatic', () async {
    expect(await settings.isSetUp(profile), isFalse);
    expect(await settings.kinds(profile), defaultKinds);
    expect(await settings.range(profile), HealthMetricRange.last30Days);
    expect(await settings.isAutoImportEnabled(profile), isFalse);
  });

  test('keeps the choices of each profile, and clears them all', () async {
    await settings.setSetUp(profile);
    await settings.setKinds(profile, {HealthMetricKind.water});
    await settings.setRange(profile, HealthMetricRange.all);
    await settings.setAutoImportEnabled(profile, true);

    expect(await settings.isSetUp(profile), isTrue);
    expect(await settings.kinds(profile), {HealthMetricKind.water});
    expect(await settings.range(profile), HealthMetricRange.all);
    expect(await settings.isAutoImportEnabled(profile), isTrue);
    expect(await settings.isSetUp(otherProfile), isFalse);
    expect(await settings.kinds(otherProfile), defaultKinds);

    await settings.clearAll();

    expect(await settings.isSetUp(profile), isFalse);
    expect(await settings.kinds(profile), defaultKinds);
    expect(await settings.range(profile), HealthMetricRange.last30Days);
    expect(await settings.isAutoImportEnabled(profile), isFalse);
  });

  test('everything switched off stays off', () async {
    await settings.setKinds(profile, {});

    expect(await settings.kinds(profile), isEmpty);
  });
}
