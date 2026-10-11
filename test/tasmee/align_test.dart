import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/quran_data/text_uthmani.dart';
import 'package:quran_memorization_helper/tasmee/arabic_normalize.dart';
import 'package:quran_memorization_helper/tasmee/word_align.dart';

void main() {
  group('normalize', () {
    test('strips marks and unifies letters', () {
      expect(ArabicNormalize.normalize('ٱلرَّحْمَٰنِ'), 'الرحمن');
      expect(ArabicNormalize.normalize('إِيَّاكَ'), 'اياك');
      expect(ArabicNormalize.normalize('يُؤْمِنُونَ'), 'يومنون');
      expect(ArabicNormalize.normalize('هُدًى'), 'هدي');
      expect(ArabicNormalize.normalize('ٱلصَّلَوٰةَ'), 'الصلوه');
      expect(ArabicNormalize.normalize('ٱلْكِتَـٰبُ'), 'الكتب');
    });

    test('skeletons absorb alef spellings', () {
      expect(ArabicNormalize.same('الرحمان', 'ٱلرَّحْمَٰنِ'), isTrue);
      expect(ArabicNormalize.same('ذالك', 'ذَٰلِكَ'), isTrue);
      expect(ArabicNormalize.same('رب', 'ربك'), isFalse);
      expect(ArabicNormalize.same('العالمين', 'الظالمين'), isFalse);
    });

    test('words drop ayah signs and numbers', () {
      expect(ArabicNormalize.words('بسم الله ۝١ 12'), ['بسم', 'الله']);
    });
  });

  group('align', () {
    final ref = ['الحمد', 'لله', 'رب', 'العالمين'];

    test('a correct recitation', () {
      final ops = WordAlign.align(ref, [
        'ٱلْحَمْدُ',
        'لِلَّهِ',
        'رَبِّ',
        'ٱلْعَٰلَمِينَ',
      ]);
      expect(ops.every((o) => o.result == WordResult.correct), isTrue);
      expect(WordAlign.mistakes(ops), 0);
      expect(WordAlign.accuracy(ops, 4), 1);
    });

    test('a forgotten word', () {
      final ops = WordAlign.align(ref, ['الحمد', 'لله', 'العالمين']);
      expect(ops, contains(const WordOp(WordResult.missing, 2)));
      expect(WordAlign.mistakes(ops), 1);
    });

    test('a wrong word', () {
      final ops = WordAlign.align(ref, ['الحمد', 'لله', 'رب', 'الناس']);
      expect(ops.last, const WordOp(WordResult.substituted, 3, 'الناس'));
    });

    test('an added word', () {
      final ops = WordAlign.align(ref, [
        'الحمد',
        'لله',
        'رب',
        'كل',
        'العالمين',
      ]);
      expect(ops, contains(const WordOp(WordResult.inserted, 3, 'كل')));
      expect(WordAlign.accuracy(ops, 4), 0.75);
    });

    test('nothing recited: every word missing', () {
      final ops = WordAlign.align(ref, const []);
      expect(ops.map((o) => o.result).toSet(), {WordResult.missing});
      expect(ops, hasLength(4));
    });
  });

  test(
    'the mushaf text against itself in plain spelling: same word counts',
    () {
      final simple = File('assets/quran_simple.txt').readAsLinesSync();
      var wrong = 0;
      for (var i = 0; i < 6236; i++) {
        final u = ArabicNormalize.words(ayahs15Line[i]);
        final s = ArabicNormalize.words(simple[i]);
        expect(u.length, s.length, reason: 'ayah $i');
        final ops = WordAlign.align(u, s);
        wrong += WordAlign.mistakes(ops);
      }
      // Uthmani rasm and plain spelling still differ in many words
      // («الصلوة» / «الصلاة»); measured, not yet asserted (M9 in progress,
      // NOTES.md).
      // ignore: avoid_print
      print('Uthmani vs simple: $wrong word differences');
    },
  );
}
