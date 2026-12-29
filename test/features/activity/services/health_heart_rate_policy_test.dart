import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_preferences_store.dart';
import '../../../helpers/health_heart_rate_factory.dart';

void main() {
  group('HealthHeartRatePolicy', () {
    test('needs a choice first, then follows it', () async {
      final policy = createTestHealthHeartRate(canReadLive: () async => true);

      expect(await policy.needsChoice(), isTrue);
      expect(await policy.isUsed(), isFalse);

      await policy.setEnabled(true);
      expect(await policy.needsChoice(), isFalse);
      expect(await policy.isUsed(), isTrue);

      await policy.setEnabled(false);
      expect(await policy.needsChoice(), isFalse);
      expect(await policy.isUsed(), isFalse);
    });

    test('leaves the heart rate to a connected Bluetooth sensor', () async {
      var connected = true;
      final policy = createTestHealthHeartRate(
        canReadLive: () async => true,
        isSensorConnected: () => connected,
      );

      expect(await policy.needsChoice(), isFalse);
      await policy.setEnabled(true);
      expect(await policy.isUsed(), isFalse);

      connected = false;
      expect(await policy.isUsed(), isTrue);
    });

    test('is neither asked about nor used where it cannot be read', () async {
      for (final canReadLive in <Future<bool> Function()>[
        () async => false,
        () => throw StateError('Health is unavailable'),
      ]) {
        final policy = createTestHealthHeartRate(canReadLive: canReadLive);

        expect(await policy.isAvailable(), isFalse);
        expect(await policy.needsChoice(), isFalse);
        await policy.setEnabled(true);
        expect(await policy.isUsed(), isFalse);
      }
    });

    test('remembers the choice across app launches', () async {
      final preferences = FakePreferencesStore();
      await createTestHealthHeartRate(preferences: preferences)
          .setEnabled(true);

      final reopened = createTestHealthHeartRate(
        preferences: preferences,
        canReadLive: () async => true,
      );

      expect(await reopened.isEnabled(), isTrue);
      expect(await reopened.isUsed(), isTrue);
    });
  });
}
