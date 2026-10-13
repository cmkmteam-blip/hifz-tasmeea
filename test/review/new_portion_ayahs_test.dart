import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/models/settings.dart';
import 'package:quran_memorization_helper/quran_data/para_bounds.dart';

void main() {
  const m = Mushaf.Uthmani15Line;

  test('first five lines of page 1: the header, then Al-Fatihah 1 to 6', () {
    // Line 5 starts inside ayah 6, so ayah 6 is marked whole.
    expect(ayahsOnLines(0, 0, 5, m), [0, 1, 2, 3, 4, 5]);
  });

  test('the rest of page 1 runs to the end of Al-Fatihah', () {
    // Page 2 starts with Al-Baqarah 1 at its first word.
    expect(ayahsOnLines(0, 5, 5, m), [5, 6]);
  });

  test('header lines only, or no lines, mark nothing', () {
    expect(ayahsOnLines(1, 0, 2, m), isEmpty);
    expect(ayahsOnLines(0, 0, 0, m), isEmpty);
    expect(ayahsOnLines(-1, 0, 5, m), isEmpty);
  });

  test('a portion is a run of whole ayahs, in order', () {
    final ayahs = ayahsOnLines(2, 0, 5, m);
    expect(ayahs, isNotEmpty);
    for (var i = 1; i < ayahs.length; i++) {
      expect(ayahs[i], ayahs[i - 1] + 1);
    }
  });
}
