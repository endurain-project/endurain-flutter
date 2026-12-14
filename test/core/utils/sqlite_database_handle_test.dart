import 'dart:io';

import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/utils/sqlite_database_handle.dart';
import 'package:endurain/core/utils/sqlite_migration_runner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('SqliteDatabaseHandle', () {
    late int migrationRuns;
    late SqliteMigrationRunner runner;

    setUp(() {
      migrationRuns = 0;
      runner = SqliteMigrationRunner(
        migrations: {
          1: (db) async {
            migrationRuns++;
            await db.execute('CREATE TABLE t (id INTEGER)');
          },
        },
        recordVersion: (db, version) async {},
      );
    });

    SqliteDatabaseHandle handle() => SqliteDatabaseHandle(
      fileName: 'test.db',
      schemaVersion: 1,
      migrationRunner: runner,
      databaseFactory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );

    test('concurrent first calls share one opened database', () async {
      final h = handle();
      addTearDown(h.close);

      final results = await Future.wait([h.open(), h.open(), h.open()]);

      expect(identical(results[0], results[1]), isTrue);
      expect(identical(results[0], results[2]), isTrue);
      expect(migrationRuns, 1);
    });

    test('close then open reopens the database', () async {
      final h = handle();
      final first = await h.open();
      await h.close();

      final second = await h.open();
      addTearDown(h.close);

      expect(identical(first, second), isFalse);
      expect(migrationRuns, 2);
    });

    test('close without open is a no-op', () async {
      await handle().close();
    });

    test(
      'a database from a newer app version is refused, not lowered',
      () async {
        final dir = await Directory.systemTemp.createTemp('sqlite_handle_test');
        addTearDown(() => dir.delete(recursive: true));
        final path = '${dir.path}/test.db';
        SqliteDatabaseHandle at(int version) => SqliteDatabaseHandle(
          fileName: 'test.db',
          schemaVersion: version,
          migrationRunner: SqliteMigrationRunner(
            migrations: {
              1: (db) => db.execute('CREATE TABLE t (id INTEGER)'),
              2: (db) => db.execute('ALTER TABLE t ADD COLUMN name TEXT'),
            },
            recordVersion: (db, version) async {},
          ),
          databaseFactory: databaseFactoryFfi,
          databasePath: path,
        );
        final newer = at(2);
        await newer.open();
        await newer.close();

        final older = at(1);
        await expectLater(
          older.open(),
          throwsA(
            isA<AppException>().having(
              (error) => error.code,
              'code',
              AppErrorCode.localDataFromNewerAppVersion,
            ),
          ),
        );
        await older.close();

        // The newer app still opens it without migrating again.
        final reopened = at(2);
        addTearDown(reopened.close);
        expect(await (await reopened.open()).getVersion(), 2);
      },
    );
  });
}
