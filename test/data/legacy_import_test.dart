import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/data/database.dart';
import 'package:quran_memorization_helper/data/hifz_store.dart';
import 'package:quran_memorization_helper/data/legacy_import.dart';
import 'package:quran_memorization_helper/models/settings.dart';

Map<String, dynamic> fixture(String name) =>
    jsonDecode(File('test/fixtures/legacy/$name.json').readAsStringSync())
        as Map<String, dynamic>;

final _now = DateTime(2026, 10, 11, 8, 30);

void main() {
  final store = HifzStore.instance;
  setUp(() => store.openInMemory());
  tearDown(() => store.close());

  group('importLegacy', () {
    test('settings become rows, memorized pages become units', () async {
      await importLegacy(
        store,
        LegacyData(settings: fixture('settings')),
        now: _now,
      );
      final s = await store.readSettings();
      expect(s['dailyMinutes'], 25);
      expect(s['readingTheme'], 'sepia');
      expect(s['currentReadingPage'], 42);
      expect(s.containsKey('memorizedPages'), isFalse);
      expect(await store.memorizedPages(), [0, 1, 2, 580, 581]);
      // Stored as page numbers from 1.
      final units = await store.db.select(store.db.memorizedUnits).get();
      expect(units.map((u) => u.pageNumber), containsAll([1, 581, 582]));
      expect(units.every((u) => u.status == UnitStatus.memorized), isTrue);
    });

    test('marked words become self mistakes; bad words fall back', () async {
      await importLegacy(
        store,
        LegacyData(settings: fixture('settings'), ayatsDb: fixture('ayatsdb')),
        now: _now,
      );
      expect(await store.markedWords(), [
        (ayahIdx: 0, word: 1),
        (ayahIdx: 0, word: 2),
        // 2:1 has one word; the upstream rule maps an invalid index to 0.
        (ayahIdx: 7, word: 0),
        // Duplicates are de-duplicated.
        (ayahIdx: 290, word: 0),
        (ayahIdx: 290, word: 3),
      ]);
      final rows = await store.db.select(store.db.mistakes).get();
      final first = rows.firstWhere((m) => m.wordIndex == 1);
      expect((first.surah, first.ayah), (1, 1));
      expect(first.type, MistakeType.marked);
      expect(first.source, MistakeSource.self);
      expect(first.createdAt, _now);
      final baqara = rows.firstWhere((m) => m.surah == 2);
      expect(baqara.ayah, 1);
      // Bookmarks de-duplicated, 0-based in the app.
      expect(await store.bookmarks(), [3, 10]);
    });

    test('interim logs become review logs; plan state is kept', () async {
      await importLegacy(
        store,
        LegacyData(reviewPlan: fixture('review_plan')),
        now: _now,
      );
      final logs = await store.reviewLogs();
      expect(logs.length, 4, reason: 'the broken entry is skipped');
      expect(logs.first.unitPage, 581);
      expect(logs.first.mode, ReviewMode.interim);
      expect(logs.first.rating, isNull);
      expect(logs.first.reviewedAt, DateTime(2026, 10, 9, 7, 10));
      final plan = (await store.readValue(interimPlanKey)) as Map;
      expect(plan['cursor'], 3);
      expect(plan['completed'], ['2026-10-08', '2026-10-09']);
      expect((plan['plan'] as Map)['done'], [580, 581]);
      // Internal keys stay out of the user's settings.
      expect((await store.readSettings()).containsKey(interimPlanKey), false);
    });

    test('upstream settings without a mushaf keep IndoPak 16', () {
      expect(legacyMushaf({'themeMode': 0}), Mushaf.Indopak16Line);
      expect(legacyMushaf({}), defaultMushaf);
      expect(legacyMushaf({'mushaf': 1}), Mushaf.Uthmani15Line);
    });
  });

  group('LegacyImport.runOnce', () {
    late Directory dir;
    String at(String name) => '${dir.path}${Platform.pathSeparator}$name';

    setUp(() {
      dir = Directory.systemTemp.createTempSync('hifz_legacy_');
      for (final name in ['settings', 'ayatsdb', 'review_plan']) {
        File('test/fixtures/legacy/$name.json').copySync(at('$name.json'));
      }
    });
    tearDown(() {
      try {
        dir.deleteSync(recursive: true);
      } catch (_) {}
    });

    test('imports once and moves the files aside', () async {
      final import = LegacyImport(store, dir);
      expect(await import.runOnce(now: _now), isTrue);
      expect(File(at('settings.json')).existsSync(), isFalse);
      expect(File(at('legacy/settings.json')).existsSync(), isTrue);
      expect(File(at('legacy/ayatsdb.json')).existsSync(), isTrue);
      expect((await store.markedWords()).length, 5);

      // A second launch with the files back does nothing.
      File(at('legacy/ayatsdb.json')).copySync(at('ayatsdb.json'));
      expect(await import.runOnce(now: _now), isFalse);
      expect((await store.markedWords()).length, 5);
    });

    test('reads the safety copy when the main file is missing', () async {
      File(at('ayatsdb.json')).renameSync(at('ayatsdb_bck.json'));
      await LegacyImport(store, dir).runOnce(now: _now);
      expect((await store.markedWords()).length, 5);
      expect(File(at('legacy/ayatsdb_bck.json')).existsSync(), isTrue);
    });

    test('a damaged file is skipped, the rest imported', () async {
      File(at('ayatsdb.json')).writeAsStringSync('{not json');
      await LegacyImport(store, dir).runOnce(now: _now);
      expect(await store.markedWords(), isEmpty);
      expect(await store.memorizedPages(), [0, 1, 2, 580, 581]);
    });

    test('a fresh install imports nothing and is marked done', () async {
      final empty = Directory.systemTemp.createTempSync('hifz_empty_');
      expect(await LegacyImport(store, empty).runOnce(now: _now), isFalse);
      expect(await store.readValue(LegacyImport.doneKey), isNotNull);
      expect(
        Directory('${empty.path}${Platform.pathSeparator}legacy').existsSync(),
        isFalse,
      );
      empty.deleteSync(recursive: true);
    });
  });
}
