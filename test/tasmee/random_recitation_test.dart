import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/tasmee/random_recitation.dart';

void main() {
  final present = {1001, 1002, 2255, 114006};

  test('picks only surahs that have audio', () {
    final random = Random(7);
    for (var i = 0; i < 50; i++) {
      final s = RandomRecitation.pickSurah(present, random: random);
      expect([1, 2, 114], contains(s));
    }
  });

  test('avoids the surah just played when another one exists', () {
    final random = Random(3);
    for (var i = 0; i < 50; i++) {
      expect(RandomRecitation.pickSurah(present, random: random, avoid: 2), isNot(2));
    }
  });

  test('a single surah is played again when nothing else has audio', () {
    expect(RandomRecitation.pickSurah({2255}, avoid: 2), 2);
  });

  test('no audio, no surah', () {
    expect(RandomRecitation.pickSurah(const {}), isNull);
  });

  test('ayahs of a surah, in order', () {
    expect(RandomRecitation.ayahsOf(present, 2), [255]);
    expect(RandomRecitation.ayahsOf({2003, 2001, 2002}, 2), [1, 2, 3]);
    expect(RandomRecitation.ayahsOf(present, 3), isEmpty);
  });
}
