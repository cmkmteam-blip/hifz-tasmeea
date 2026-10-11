import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/models/settings.dart';
import 'package:quran_memorization_helper/quran_data/pages.dart';
import 'package:quran_memorization_helper/screens/more/more_screen.dart';

void main() {
  const m = Mushaf.Uthmani15Line;

  test('practice prefers memorized pages of the chosen juz', () {
    final juz30 = [
      for (var i = 0; i < pageCountForPara(29, m); i++)
        paraStartPage(29, m) + i,
    ];
    final pages = MoreScreen.practicePages(
      [30],
      memorized: [0, 1, juz30[0], juz30[3]],
      mushaf: m,
      random: Random(1),
    );
    expect(pages, [juz30[0], juz30[3]]);
  });

  test('nothing memorized there: any pages of the juz, at most ten', () {
    final pages = MoreScreen.practicePages(
      [1, 2],
      memorized: const [],
      mushaf: m,
      random: Random(1),
    );
    expect(pages.length, 10);
    expect(pages.every((p) => p < paraStartPage(2, m)), isTrue);
    expect(pages, [...pages]..sort());
  });
}
