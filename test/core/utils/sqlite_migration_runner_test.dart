import 'package:endurain/core/utils/sqlite_migration_runner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  Future<Database> openDb() => databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(version: 1),
  );

  /// A runner whose migrations 1 to 3 only note that they ran.
  SqliteMigrationRunner recordingRunner(List<int> applied) =>
      SqliteMigrationRunner(
        migrations: {
          for (final version in const [1, 2, 3])
            version: (db) async {
              applied.add(version);
            },
        },
      );

  test('applies migrations in ascending order', () async {
    final db = await openDb();
    addTearDown(db.close);
    final applied = <int>[];

    await recordingRunner(applied).run(db, from: 0, to: 3);

    expect(applied, [1, 2, 3]);
  });

  test('runs only the migrations in the (from, to] range', () async {
    final db = await openDb();
    addTearDown(db.close);
    final applied = <int>[];

    await recordingRunner(applied).run(db, from: 1, to: 3);

    expect(applied, [2, 3]);
  });

  test('throws when a migration in range is missing', () async {
    final db = await openDb();
    addTearDown(db.close);
    final runner = SqliteMigrationRunner(
      migrations: {
        1: (db) async {},
        // Version 2 intentionally omitted.
        3: (db) async {},
      },
    );

    await expectLater(
      runner.run(db, from: 0, to: 3),
      throwsA(isA<StateError>()),
    );
  });

  test('runs nothing when there is no version change', () async {
    final db = await openDb();
    addTearDown(db.close);
    final applied = <int>[];

    await recordingRunner(applied).run(db, from: 3, to: 3);

    expect(applied, isEmpty);
  });
}
