import 'package:endurain/features/account_migration/repositories/legacy_profile_alias_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_preferences_store.dart';

void main() {
  group('LegacyProfileAliasRepository', () {
    test('clear forgets every stored alias', () async {
      final repository = LegacyProfileAliasRepository(
        preferences: FakePreferencesStore(),
      );
      await repository.save(
        const LegacyProfileAliases(
          hints: {'https://example.test#42': 'hash'},
          adopted: {'https://example.test#42': 'https://example.test#uuid'},
        ),
      );

      await repository.clear();

      final aliases = await repository.load();
      expect(aliases.hints, isEmpty);
      expect(aliases.adopted, isEmpty);
      expect(aliases.declined, isEmpty);
    });
  });
}
