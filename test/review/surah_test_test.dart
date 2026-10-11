import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/data/hifz_store.dart';
import 'package:quran_memorization_helper/review/review_store.dart';
import 'package:quran_memorization_helper/review/surah_test.dart';

void main() {
  test('pick: distinct ayahs of the surah, in order, at most its length', () {
    final a = SurahTest.pick(111, 10, random: Random(1)); // Al-Ikhlas, 4
    expect(a, hasLength(4));
    expect(a, [for (var i = 1; i <= 4; i++) absoluteAyahOf(112, i)]);
    final b = SurahTest.pick(1, 10, random: Random(2)); // Al-Baqarah
    expect(b, hasLength(10));
    expect(b.toSet(), hasLength(10));
    expect(b, [...b]..sort());
    expect(b.every((x) => surahAyahOf(x).surah == 2), isTrue);
  });

  test('answers: mistakes become weak, mastered counted', () {
    final answers = {
      5: SurahTestAnswer.mastered,
      3: SurahTestAnswer.mistake,
      9: SurahTestAnswer.hint,
      1: SurahTestAnswer.mistake,
    };
    expect(SurahTest.weak(answers), [1, 3]);
    expect(SurahTest.mastered(answers), 1);
  });

  test('missed ayahs are weak at once and stay after reload', () async {
    final store = HifzStore.instance;
    await store.openInMemory();
    final reviews = ReviewStore.instance..reset();
    final now = DateTime(2026, 10, 12, 9);
    await reviews.addWeakAyahs([absoluteAyahOf(2, 255)], now: now);
    await reviews.load(now: now);
    final weak = await store.weakAyahs();
    expect(weak.single.surah, 2);
    expect(weak.single.ayah, 255);
    expect((await store.allMistakes()).single.wordIndex, isNull);
    reviews.reset();
    await store.close();
  });
}
