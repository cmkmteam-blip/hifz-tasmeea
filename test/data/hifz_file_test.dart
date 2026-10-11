import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/data/database.dart';
import 'package:quran_memorization_helper/data/hifz_file.dart';
import 'package:quran_memorization_helper/data/hifz_store.dart';

final _now = DateTime(2026, 10, 11, 8, 30);

/// Some of everything for the current profile.
Future<void> _seed(HifzStore store) async {
  await store.writeSettings({'dailyMinutes': 30, 'language': 'en'});
  await store.writeValue('_interimPlan', {'cursor': 2});
  await store.writeValue('_legacyImported', 'yes');
  await store.setMemorizedPages([0, 1, 49]);
  await (store.db.update(store.db.memorizedUnits)
    ..where((u) => u.pageNumber.equals(50))).write(
    MemorizedUnitsCompanion(
      fsrsState: const Value('{"stability":3.2}'),
      dueAt: Value(DateTime(2026, 10, 14)),
    ),
  );
  await store.addReviewLog(
    page: 49,
    at: DateTime(2026, 10, 10, 7),
    mode: 'hide',
    rating: 3,
    durationMs: 150000,
    mistakesCount: 1,
  );
  await store.syncMarkedWords([
    (ayahIdx: 0, word: 2),
    (ayahIdx: 300, word: 0),
  ], _now);
  await store.syncMarkedWords([(ayahIdx: 300, word: 0)], _now);
  await store.setBookmarks([7], _now);
  final p = store.profileId;
  await store.db
      .into(store.db.weakAyahs)
      .insert(WeakAyahsCompanion.insert(profileId: p, surah: 2, ayah: 255));
  await store.db
      .into(store.db.mutashabihatProgress)
      .insert(
        MutashabihatProgressCompanion.insert(
          profileId: p,
          groupId: 12,
          dueAt: Value(DateTime(2026, 11, 1)),
        ),
      );
}

Future<Map<String, Object>> _snapshot(AppDatabase db) async => {
  'units': [
    for (final r in await db.select(db.memorizedUnits).get())
      r.toJson()..remove('profileId'),
  ],
  'logs': [
    for (final r in await db.select(db.reviewLogs).get())
      r.toJson()
        ..remove('profileId')
        ..remove('id'),
  ],
  'mistakes': [
    for (final r in await db.select(db.mistakes).get())
      r.toJson()
        ..remove('profileId')
        ..remove('id'),
  ],
  'weak': [
    for (final r in await db.select(db.weakAyahs).get())
      r.toJson()..remove('profileId'),
  ],
  'muts': [
    for (final r in await db.select(db.mutashabihatProgress).get())
      r.toJson()..remove('profileId'),
  ],
  'bookmarks': [
    for (final r in await db.select(db.bookmarks).get())
      r.toJson()..remove('profileId'),
  ],
};

void main() {
  final store = HifzStore.instance;
  setUp(() => store.openInMemory());
  tearDown(() => store.close());

  test('export → file → import restores the same data', () async {
    await _seed(store);
    final before = await _snapshot(store.db);
    final json = await HifzFile.export(store, now: _now);
    expect(json['format'], 'hifz');
    expect(json['schemaVersion'], AppDatabase.version);
    expect(json['scope'], HifzFile.scopeAll);
    // The migration flag describes this phone, not the data.
    expect((json['settings'] as Map).containsKey('_legacyImported'), false);
    final bytes = HifzFile.encode(json);
    expect(bytes.take(2), [0x1f, 0x8b], reason: 'gzip');

    // A new phone.
    await store.openInMemory();
    await store.writeSettings({'dailyMinutes': 5, 'extra': true});
    await store.setMemorizedPages([300]);
    final contents = HifzFile.decode(bytes) as HifzContents;
    await HifzFile.import(store, contents);

    expect(await _snapshot(store.db), before);
    final s = await store.readSettings();
    expect(s['dailyMinutes'], 30);
    expect(s['language'], 'en');
    expect(s.containsKey('extra'), isFalse, reason: 'replaced, not merged');
    expect(await store.readValue('_interimPlan'), {'cursor': 2});
    expect(await store.memorizedPages(), [0, 1, 49]);
    expect(await store.markedWords(), [(ayahIdx: 300, word: 0)]);
  });

  test('dates are readable text in the file', () async {
    await _seed(store);
    final json = await HifzFile.export(store, now: _now);
    final p = (json['profiles'] as List).single as Map;
    final log = (p['reviewLogs'] as List).single as Map;
    expect(log['reviewedAt'], startsWith('2026-10-10T07:00:00'));
    expect(log.containsKey('profileId'), isFalse);
  });

  test('a profile file is added as a new profile', () async {
    await _seed(store);
    final json = await HifzFile.export(
      store,
      profileId: store.profileId,
      now: _now,
    );
    expect(json['scope'], HifzFile.scopeProfile);
    expect(json.containsKey('settings'), isFalse);
    final contents = HifzFile.decode(HifzFile.encode(json)) as HifzContents;
    expect(contents.isProfile, isTrue);

    final ids = await HifzFile.import(store, contents);
    expect(ids.single, isNot(store.profileId));
    final units =
        await (store.db.select(store.db.memorizedUnits)
          ..where((u) => u.profileId.equals(ids.single))).get();
    expect(units.length, 3);
    // The current profile is untouched.
    expect(await store.memorizedPages(), [0, 1, 49]);
    expect((await store.db.select(store.db.profiles).get()).length, 2);
  });

  test('upstream JSON backups are recognised', () {
    final bytes =
        File('test/fixtures/legacy/upstream_backup.json').readAsBytesSync();
    expect(HifzFile.decode(bytes), isA<LegacyContents>());
    final bare = File('test/fixtures/legacy/ayatsdb.json').readAsBytesSync();
    expect(HifzFile.decode(bare), isA<LegacyContents>());
  });

  test('newer and unknown files are refused', () {
    List<int> file(Map<String, dynamic> j) => HifzFile.encode(j);
    expect(
      () => HifzFile.decode(
        file({'format': 'hifz', 'schemaVersion': AppDatabase.version + 1}),
      ),
      throwsA(
        isA<HifzFileException>().having(
          (e) => e.error,
          'error',
          HifzFileError.tooNew,
        ),
      ),
    );
    for (final bad in [
      utf8.encode('hello'),
      file({'format': 'other'}),
      file({'format': 'hifz', 'schemaVersion': 'x'}),
      gzip.encode(utf8.encode('[1, 2]')),
    ]) {
      expect(
        () => HifzFile.decode(bad),
        throwsA(
          isA<HifzFileException>().having(
            (e) => e.error,
            'error',
            HifzFileError.unknownFormat,
          ),
        ),
      );
    }
  });

  test('file name', () {
    expect(HifzFile.fileName(DateTime(2026, 3, 4)), 'hifz-2026-03-04.hifz');
  });
}
