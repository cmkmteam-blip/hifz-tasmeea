import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/tasmee/ayah_check.dart';
import 'package:quran_memorization_helper/tasmee/word_align.dart';

const _ayah = 'الحمد‌لله‌رب‌العالمين';

void main() {
  test('a perfect recitation, with diacritics, is all correct', () {
    final c = checkAyah(
      ayahText: _ayah,
      transcript: 'ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَالَمِينَ',
    );
    expect(c.reference, ['الحمد', 'لله', 'رب', 'العالمين']);
    expect(c.count(WordResult.correct), 4);
    expect(c.mistakes, 0);
    expect(c.accuracy, 1);
  });

  test('a skipped word is missing', () {
    final c = checkAyah(ayahText: _ayah, transcript: 'ٱلْحَمْدُ لِلَّهِ ٱلْعَالَمِينَ');
    expect(c.count(WordResult.missing), 1);
    expect(c.ops.where((o) => o.result == WordResult.missing).single.ref, 2);
    expect(c.accuracy, 0.75);
  });

  test('a wrong word is substituted and keeps what was heard', () {
    final c = checkAyah(
      ayahText: _ayah,
      transcript: 'الحمد لله رب الظالمين',
    );
    final sub = c.ops.where((o) => o.result == WordResult.substituted).single;
    expect(sub.ref, 3);
    expect(sub.heard, 'الظالمين');
  });

  test('an extra word is inserted', () {
    final c = checkAyah(
      ayahText: _ayah,
      transcript: 'الحمد لله رب العالمين الرحيم',
    );
    expect(c.count(WordResult.inserted), 1);
    // An inserted word counts against accuracy (WordAlign.accuracy).
    expect(c.accuracy, 0.75);
  });

  test('nothing heard is everything missing', () {
    final c = checkAyah(ayahText: _ayah, transcript: '   ');
    expect(c.count(WordResult.missing), 4);
    expect(c.accuracy, 0);
  });
}
