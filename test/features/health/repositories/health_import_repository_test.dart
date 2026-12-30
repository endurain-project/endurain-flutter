import 'package:endurain/features/health/repositories/health_import_database.dart';
import 'package:endurain/features/health/repositories/health_import_repository.dart';
import 'package:endurain/features/health/repositories/sqflite_health_import_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  const profileId = 'profile-x';
  setUpAll(sqfliteFfiInit);

  HealthImportRepository makeRepo() => HealthImportRepository(
    store: SqfliteHealthImportStore(
      database: healthImportDatabase(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      ),
    ),
  );

  group('HealthImportRepository', () {
    test('isImported delegates to store', () async {
      final repo = makeRepo();
      await repo.markImported(
        profileId: profileId,
        sourceId: 'uuid-x',
        localActivityId: 'local-y',
      );
      expect(
        await repo.isImported(profileId: profileId, sourceId: 'uuid-x'),
        isTrue,
      );
      expect(
        await repo.isImported(profileId: profileId, sourceId: 'uuid-z'),
        isFalse,
      );
    });

    test('lastSyncAt / setLastSyncAt delegate to store', () async {
      final repo = makeRepo();
      expect(await repo.lastSyncAt(profileId), isNull);
      final ts = DateTime.utc(2025, 6, 3, 8, 0);
      await repo.setLastSyncAt(profileId, ts);
      expect(await repo.lastSyncAt(profileId), ts);
    });

    test('deleteAll delegates to store', () async {
      final repo = makeRepo();
      await repo.markImported(
        profileId: profileId,
        sourceId: 'uuid-x',
        localActivityId: 'local-y',
      );

      await repo.deleteAll();

      expect(await repo.listProfileIds(), isEmpty);
    });
  });
}
