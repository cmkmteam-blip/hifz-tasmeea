import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/data/database.dart';
import 'package:quran_memorization_helper/data/local_backup.dart';

void main() {
  late Directory dir;
  late File dbFile;
  late LocalBackup backups;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('hifz_backup_');
    dbFile = File('${dir.path}${Platform.pathSeparator}hifz.sqlite');
    backups = LocalBackup(
      Directory('${dir.path}${Platform.pathSeparator}backups'),
      keep: 3,
    );
  });
  tearDown(() {
    try {
      dir.deleteSync(recursive: true);
    } catch (_) {}
  });

  Future<AppDatabase> openDb() async {
    final db = AppDatabase(NativeDatabase(dbFile));
    await db.customSelect('SELECT 1').get();
    return db;
  }

  test('one copy per day, newest kept', () async {
    final db = await openDb();
    await db
        .into(db.profiles)
        .insert(ProfilesCompanion.insert(createdAt: DateTime(2026)));
    for (var d = 1; d <= 5; d++) {
      await backups.rollIfNeeded(db, DateTime(2026, 10, d, 9));
      // A second launch the same day writes nothing new.
      await backups.rollIfNeeded(db, DateTime(2026, 10, d, 21));
    }
    await db.close();
    final names = [for (final f in backups.list()) f.uri.pathSegments.last];
    expect(names, [
      'hifz-2026-10-05.sqlite',
      'hifz-2026-10-04.sqlite',
      'hifz-2026-10-03.sqlite',
    ]);
    expect(backups.list().every(LocalBackup.isHealthy), isTrue);
  });

  test('a damaged database is replaced by the newest good backup', () async {
    final db = await openDb();
    await db
        .into(db.profiles)
        .insert(
          ProfilesCompanion.insert(
            createdAt: DateTime(2026),
            name: const Value('A'),
          ),
        );
    await backups.rollIfNeeded(db, DateTime(2026, 10, 1));
    await db.close();

    dbFile.writeAsBytesSync(List.filled(4096, 7));
    expect(LocalBackup.isHealthy(dbFile), isFalse);
    expect(await backups.recoverIfDamaged(dbFile), isTrue);

    final restored = await openDb();
    final rows = await restored.select(restored.profiles).get();
    expect(rows.single.name, 'A');
    await restored.close();
    // The damaged file is kept beside it, not deleted.
    expect(
      dir.listSync().any((e) => e.path.contains('hifz.sqlite.damaged-')),
      isTrue,
    );
  });

  test('a healthy or missing database is left alone', () async {
    expect(await backups.recoverIfDamaged(dbFile), isFalse);
    final db = await openDb();
    await db.close();
    expect(await backups.recoverIfDamaged(dbFile), isFalse);
  });
}
