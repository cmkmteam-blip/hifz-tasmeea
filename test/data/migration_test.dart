import 'package:drift/drift.dart' hide isNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/data/database.dart';

import 'generated_migrations/schema.dart';

/// Schema upgrades (drift_schemas/ holds every released schema).
///
/// After a schema change: `dart run drift_dev schema dump
/// lib/data/database.dart drift_schemas/` and `dart run drift_dev schema
/// generate drift_schemas/ test/data/generated_migrations/`.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('every version upgrades to the current schema', () async {
    for (var from = 1; from < AppDatabase.version; from++) {
      final schema = await verifier.schemaAt(from);
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, AppDatabase.version);
      await db.close();
    }
  });

  test('v1 → v2 keeps memorized units', () async {
    final schema = await verifier.schemaAt(1);
    // A v1 database as M3 wrote it.
    schema.rawDatabase.execute(
      "INSERT INTO profiles (id, name, is_teacher_profile, created_at) "
      "VALUES (1, '', 0, 1790000000)",
    );
    schema.rawDatabase.execute(
      "INSERT INTO memorized_units (profile_id, page_number, status, fsrs_state) "
      "VALUES (1, 582, 'memorized', '{\"stability\":2}')",
    );

    final db = AppDatabase(schema.newConnection());
    final unit = await db.select(db.memorizedUnits).getSingle();
    expect(unit.pageNumber, 582);
    expect(unit.status, UnitStatus.memorized);
    expect(unit.fsrsState, '{"stability":2}');
    expect(unit.addedAt, isNull);
    await db.close();
  });

  test('v2 → v3 gives every profile a uid', () async {
    final schema = await verifier.schemaAt(2);
    schema.rawDatabase.execute(
      "INSERT INTO profiles (id, name, is_teacher_profile, created_at) "
      "VALUES (1, '', 0, 1790000000), (2, 'Ali', 0, 1790000000)",
    );
    final db = AppDatabase(schema.newConnection());
    final profiles = await db.select(db.profiles).get();
    expect(profiles, hasLength(2));
    expect(profiles.map((p) => p.uid).toSet(), hasLength(2));
    for (final p in profiles) {
      expect(p.uid, matches(RegExp(r'^[0-9a-f]{32}$')));
      expect(p.archivedAt, isNull);
    }
    expect(await db.select(db.profileValues).get(), isEmpty);
    await db.close();
  });
}
