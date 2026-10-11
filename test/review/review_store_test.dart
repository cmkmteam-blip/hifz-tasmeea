import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/data/database.dart';
import 'package:quran_memorization_helper/data/hifz_store.dart';
import 'package:quran_memorization_helper/data/legacy_import.dart';
import 'package:quran_memorization_helper/models/settings.dart';
import 'package:quran_memorization_helper/mutashabihat/groups.dart';
import 'package:quran_memorization_helper/quran_data/para_bounds.dart';
import 'package:quran_memorization_helper/review/review_store.dart';
import 'package:quran_memorization_helper/review/scheduler.dart';
import 'package:quran_memorization_helper/review/session_builder.dart';

final _day1 = DateTime(2026, 10, 11, 8);
final _day2 = DateTime(2026, 10, 12, 8);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = HifzStore.instance;
  final store = ReviewStore.instance;
  final settings = Settings.instance;

  setUp(() async {
    await db.openInMemory();
    store.reset();
    settings.initFromJson({
      'mushaf': Mushaf.Uthmani15Line.index,
      'dailyMinutes': 10, // 4 pages a day at 2.5 min
    });
    settings.memorizedPages = [0, 1, 2, 3, 4, 5];
    await settings.save();
    await store.load(now: _day1);
  });
  tearDown(() async {
    settings.timer?.cancel();
    await db.close();
  });

  TodaySession today(DateTime now) => store.today(
    now: now,
    memorized: settings.memorizedPages,
    dailyMinutes: settings.dailyMinutes,
  );

  test('the plan is fixed for the day and survives a restart', () async {
    final s = today(_day1);
    expect([for (final i in s.items) (i as PageItem).page], [0, 1, 2, 3]);
    await store.ratePage(0, ReviewRating.good, mistakes: 0, now: _day1);

    store.reset();
    await store.load(now: _day1);
    final again = today(_day1);
    expect(again.items, s.items);
    expect(again.doneCount, 1);
    expect(again.remaining.first, const PageItem(1, PageReason.rotation));
  });

  test('rating: mistakes cap it; card, log and unit are saved', () async {
    today(_day1);
    final saved = await store.ratePage(
      1,
      ReviewRating.easy,
      mistakes: 2,
      now: _day1,
      durationMs: 150000,
    );
    expect(saved, ReviewRating.hard);
    final log = (await db.reviewLogs()).single;
    expect(log.rating, ReviewRating.hard.value);
    expect(log.mistakesCount, 2);
    expect(log.mode, ReviewMode.read);
    expect(log.unitPage, 2);
    final unit = (await db.memorizedUnits()).firstWhere(
      (u) => u.pageNumber == 2,
    );
    final card = ReviewCard.fromJson(unit.fsrsState)!;
    expect(unit.dueAt, card.due);
    expect(unit.lastReviewAt, _day1);
    expect(store.pageState(1)!.isRated, isTrue);
  });

  test('finishing the day counts for the streak', () async {
    for (final i in today(_day1).items) {
      await store.ratePage(
        (i as PageItem).page,
        ReviewRating.good,
        mistakes: 0,
        now: _day1,
      );
    }
    expect(today(_day1).isComplete, isTrue);
    expect(store.streak(_day1), 1);
    expect(store.streak(_day2), 1);
    expect(await db.readValue(ReviewStore.completedKey), ['2026-10-11']);
  });

  test('next day: rated pages wait, the rotation moves on', () async {
    for (final i in today(_day1).items) {
      await store.ratePage(
        (i as PageItem).page,
        ReviewRating.good,
        mistakes: 0,
        now: _day1,
      );
    }
    final next = today(_day2);
    expect([for (final i in next.items) (i as PageItem).page], [4, 5]);
    expect(store.retention(_day2, settings.memorizedPages)!, greaterThan(0.9));
  });

  test('changing the memorized set rebuilds, keeping what is done', () async {
    today(_day1);
    await store.ratePage(0, ReviewRating.good, mistakes: 0, now: _day1);
    settings.memorizedPages = [0, 4, 5];
    final s = today(_day1);
    expect(s.doneCount, 1);
    expect([for (final i in s.items) (i as PageItem).page], [0, 4, 5]);
  });

  test('ayahs with repeated mistakes become drills', () async {
    // Two words wrong in 2:255 (absolute ayah 261), one in 1:2.
    await db.syncMarkedWords([
      (ayahIdx: 261, word: 1),
      (ayahIdx: 261, word: 4),
      (ayahIdx: 1, word: 0),
    ], _day1);
    await store.load(now: _day1);
    final drills = today(_day1).items.whereType<WeakAyahItem>().toList();
    expect(drills, [const WeakAyahItem(2, 255)]);

    await store.rateWeakAyah(2, 255, ReviewRating.good, now: _day1);
    final row = (await db.weakAyahs()).single;
    expect(row.fsrsState, isNotNull);
    expect((await db.reviewLogs()).single.mode, ReviewMode.weakAyah);

    // Both words unmarked: no longer weak.
    await db.syncMarkedWords([(ayahIdx: 1, word: 0)], _day2);
    await store.load(now: _day2);
    expect(await db.weakAyahs(), isEmpty);
  });

  test('new memorization: finished pages join the review for a week', () async {
    settings
      ..learningNew = true
      ..newPosition = 10
      ..newLine = 12
      ..newLinesPerDay = 5;
    final finished = await store.completeNewLines(_day1);
    expect(finished, [10]);
    expect(settings.newPosition, 11);
    expect(settings.newLine, 2);
    expect(settings.memorizedPages, contains(10));
    expect(store.newDoneToday(_day1), isTrue);
    expect(store.newDoneToday(_day2), isFalse);
    final unit = (await db.memorizedUnits()).firstWhere(
      (u) => u.pageNumber == 11,
    );
    expect(unit.addedAt, _day1);

    final tomorrow = today(_day2);
    expect(tomorrow.items.first, const PageItem(10, PageReason.recent));
  });

  test('the M2 streak carries over', () async {
    await db.writeValue(interimPlanKey, {
      'completed': ['2026-10-09', '2026-10-10'],
    });
    await store.load(now: _day1);
    expect(store.streak(_day1), 2);
  });

  test(
    'similar verses: drills join the day, wrong answers are mistakes',
    () async {
      MutashabihatIndex.cachedForTest = MutashabihatIndex.fromJson(
        jsonDecode(File('assets/mutashabiha_data.json').readAsStringSync())
            as Map<String, dynamic>,
      );
      addTearDown(() => MutashabihatIndex.cachedForTest = null);
      final m = settings.mushaf;
      final g =
          MutashabihatIndex.cached!.byId(
            MutashabihatIndex.cached!.groupsOfAyah(9).single,
          )!;
      // Know the pages of two members: the group becomes yours.
      settings.memorizedPages = [
        for (final s in g.members.take(2)) getPageForAyah(s.first, m),
      ];
      expect(
        store.mutGroups(settings.memorizedPages).map((x) => x.id),
        contains(g.id),
      );
      final day = today(_day1);
      expect(
        day.items.whereType<MutGroupItem>().map((x) => x.group),
        contains(g.id),
      );

      await store.rateMutGroup(
        g.id,
        ReviewRating.again,
        now: _day1,
        wrongAyah: 1162,
      );
      expect(today(_day1).isComplete, isFalse);
      expect(store.mutCard(g.id)!.isRated, isTrue);
      final mistakes = await db.db.select(db.db.mistakes).get();
      expect(mistakes.single.type, MistakeType.mutashabih);
      expect(mistakes.single.wordIndex, isNull);
      // Whole-ayah mistakes are not word marks.
      expect(await db.markedWords(), isEmpty);
      await db.syncMarkedWords(const [], _day1);
      expect(
        (await db.db.select(db.db.mistakes).get()).single.resolvedAt,
        isNull,
      );
      expect((await db.reviewLogs()).single.mode, ReviewMode.mutashabihat);
    },
  );
}
