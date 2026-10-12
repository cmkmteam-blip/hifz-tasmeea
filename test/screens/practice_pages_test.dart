import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/models/settings.dart';
import 'package:quran_memorization_helper/quran_data/para_bounds.dart';
import 'package:quran_memorization_helper/quran_data/surahs.dart';
import 'package:quran_memorization_helper/screens/practice/practice_picker_screen.dart';

void main() {
  const m = Mushaf.Uthmani15Line;

  test('practice prefers the memorized pages among the chosen ones', () {
    final pages = PracticePickerScreen.practicePages(
      [10, 11, 12, 13],
      memorized: [11, 13, 99],
      random: Random(1),
    );
    expect(pages, [11, 13]);
  });

  test('nothing memorized there: any of the pages, at most ten, in order', () {
    final all = [for (var p = 20; p < 40; p++) p];
    final pages = PracticePickerScreen.practicePages(
      all,
      memorized: const [],
      random: Random(1),
    );
    expect(pages.length, 10);
    expect(pages.every(all.contains), isTrue);
    expect(pages, [...pages]..sort());
  });

  test('a surah range maps to its pages, in order and without repeats', () {
    // Surah Yusuf (index 11), ayahs 5 to 16.
    final ayahs = [
      for (var a = 5; a <= 16; a++) toAbsoluteAyahOffset(11, a - 1),
    ];
    final pages = PracticePickerScreen.pagesForAyahs(ayahs, m);
    expect(pages, isNotEmpty);
    expect(pages.toSet().length, pages.length);
    expect(pages, [...pages]..sort());
    expect(pages.first, getPageForAyah(ayahs.first, m));
  });
}
