import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/data/database.dart';
import 'package:quran_memorization_helper/data/hifz_store.dart';

final _t0 = DateTime(2026, 10, 1, 9);
final _t1 = DateTime(2026, 10, 2, 9);

void main() {
  final store = HifzStore.instance;
  setUp(() => store.openInMemory());
  tearDown(() => store.close());

  test('a default profile exists', () async {
    final profiles = await store.db.select(store.db.profiles).get();
    expect(profiles.length, 1);
    expect(store.profileId, profiles.single.id);
    expect(profiles.single.isTeacherProfile, isFalse);
  });

  test('surah/ayah conversion round-trips', () {
    expect(surahAyahOf(0), (surah: 1, ayah: 1));
    expect(surahAyahOf(7), (surah: 2, ayah: 1));
    expect(surahAyahOf(6235), (surah: 114, ayah: 6));
    for (final i in [0, 6, 7, 293, 4000, 6235]) {
      final sa = surahAyahOf(i);
      expect(absoluteAyahOf(sa.surah, sa.ayah), i);
    }
  });

  test('pages taken out keep their row as removed', () async {
    await store.setMemorizedPages([0, 1, 2]);
    await (store.db.update(store.db.memorizedUnits)..where(
      (u) => u.pageNumber.equals(2),
    )).write(const MemorizedUnitsCompanion(fsrsState: Value('{"s":1}')));
    await store.setMemorizedPages([0, 2]);
    expect(await store.memorizedPages(), [0, 2]);
    var units = await store.db.select(store.db.memorizedUnits).get();
    final page2 = units.firstWhere((u) => u.pageNumber == 2);
    expect(page2.status, UnitStatus.removed);
    expect(page2.fsrsState, '{"s":1}');

    // Added back: same row, state kept.
    await store.setMemorizedPages([0, 1, 2]);
    units = await store.db.select(store.db.memorizedUnits).get();
    expect(units.length, 3);
    expect(
      units.firstWhere((u) => u.pageNumber == 2).status,
      UnitStatus.memorized,
    );
  });

  test('unmarking resolves the mistake instead of deleting it', () async {
    await store.syncMarkedWords([
      (ayahIdx: 0, word: 1),
      (ayahIdx: 9, word: 0),
    ], _t0);
    await store.syncMarkedWords([(ayahIdx: 9, word: 0)], _t1);
    expect(await store.markedWords(), [(ayahIdx: 9, word: 0)]);
    final rows = await store.db.select(store.db.mistakes).get();
    expect(rows.length, 2);
    final resolved = rows.firstWhere((m) => m.wordIndex == 1);
    expect(resolved.resolvedAt, _t1);
    // Marking it again is a new mistake.
    await store.syncMarkedWords([
      (ayahIdx: 0, word: 1),
      (ayahIdx: 9, word: 0),
    ], _t1);
    expect((await store.db.select(store.db.mistakes).get()).length, 3);
  });

  test('self sync leaves teacher and ASR mistakes alone', () async {
    await store.db
        .into(store.db.mistakes)
        .insert(
          MistakesCompanion.insert(
            profileId: store.profileId,
            surah: 1,
            ayah: 2,
            type: MistakeType.forgot,
            source: MistakeSource.teacher,
            createdAt: _t0,
          ),
        );
    await store.syncMarkedWords(const [], _t1);
    final rows = await store.db.select(store.db.mistakes).get();
    expect(rows.single.resolvedAt, isNull);
  });

  test('bookmarks', () async {
    await store.setBookmarks([5, 1], _t0);
    await store.setBookmarks([5, 9], _t1);
    expect(await store.bookmarks(), [5, 9]);
    final rows = await store.db.select(store.db.bookmarks).get();
    expect(rows.firstWhere((b) => b.pageNumber == 6).createdAt, _t0);
  });

  test('review logs update the unit', () async {
    await store.setMemorizedPages([4]);
    await store.addReviewLog(
      page: 4,
      at: _t1,
      mode: ReviewMode.interim,
      durationMs: 120000,
    );
    final log = (await store.reviewLogs()).single;
    expect(log.unitPage, 5);
    expect(log.durationMs, 120000);
    final unit = await store.db.select(store.db.memorizedUnits).getSingle();
    expect(unit.lastReviewAt, _t1);
  });

  test('settings: JSON values; internal keys hidden', () async {
    await store.writeSettings({
      'a': 1,
      'b': 'x',
      'c': [1, 2],
      'd': null,
    });
    await store.writeValue('_secret', true);
    await store.writeSettings({'a': 2});
    expect(await store.readSettings(), {
      'a': 2,
      'b': 'x',
      'c': [1, 2],
      'd': null,
    });
    expect(await store.readValue('_secret'), true);
  });

  test('closed store: reads are empty, writes are skipped', () async {
    await store.close();
    expect(await store.readSettings(), isEmpty);
    expect(await store.memorizedPages(), isEmpty);
    await store.writeSettings({'a': 1});
    await store.syncMarkedWords([(ayahIdx: 0, word: 0)], _t0);
  });

  test('typed mistakes: types, counts since a time', () async {
    await store.addMistake(1, 2, MistakeType.hesitation, _t0);
    await store.addMistake(1, 3, MistakeType.forgot, _t1);
    await store.addMistake(300, 0, MistakeType.forgot, _t1);
    final types = await store.markedWordTypes();
    expect(types[(1, 2)], MistakeType.hesitation);
    expect(types[(1, 3)], MistakeType.forgot);
    // Typed rows are what sync sees: nothing new is added.
    await store.syncMarkedWords([
      (ayahIdx: 1, word: 2),
      (ayahIdx: 1, word: 3),
      (ayahIdx: 300, word: 0),
    ], _t1);
    expect((await store.db.select(store.db.mistakes).get()).length, 3);
    expect(await store.mistakeCountsSince(_t1, firstAyah: 0, lastAyah: 6), {
      MistakeType.forgot: 1,
    });
  });

  test('auto-resolve after three clean reviews of the page', () async {
    await store.addMistake(1, 2, MistakeType.forgot, _t0);
    Future<int> review(int day, int rating) async {
      final at = _t0.add(Duration(days: day));
      await store.addReviewLog(page: 0, at: at, mode: 'hide', rating: rating);
      return store.autoResolve(0, firstAyah: 0, lastAyah: 6, now: at);
    }

    expect(await review(1, 3), 0);
    expect(await review(2, 2), 0, reason: 'Hard is not clean');
    expect(await review(3, 4), 0);
    expect(await review(4, 3), 1);
    expect(await store.markedWords(), isEmpty);
  });
}
