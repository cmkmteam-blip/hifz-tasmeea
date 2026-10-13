import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/tasmee/ayah_check.dart';
import 'package:quran_memorization_helper/tasmee/word_align.dart';

void main() {
  group('loops: repeated passes of the range', () {
    test('two extra passes collapse to one', () {
      final (kept, skipped) = collapseRepeats(
        ['أ', 'ب'],
        ['أ', 'ب', 'أ', 'ب', 'أ', 'ب', 'ج'],
      );
      expect(kept, ['أ', 'ب', 'ج']);
      expect(skipped, 2);
    });

    test('a single pass is left alone', () {
      final heard = ['أ', 'ب', 'ج'];
      final (kept, skipped) = collapseRepeats(['أ', 'ب'], heard);
      expect(kept, heard);
      expect(skipped, 0);
    });

    test('a partial second pass is not a loop', () {
      final (kept, skipped) = collapseRepeats(['أ', 'ب'], ['أ', 'ب', 'أ']);
      expect(kept, ['أ', 'ب', 'أ']);
      expect(skipped, 0);
    });

    test('checkRange: a looped recitation is not counted as mistakes', () {
      final check = checkRange(
        ayahs: [(ayah: 1, text: 'الحمد لله رب العالمين')],
        transcript: 'الحمد لله رب العالمين الحمد لله رب العالمين',
      );
      expect(check.repeats, 1);
      expect(check.mistakes, 0);
      expect(check.accuracy, 1);
    });
  });

  group('doubts: a near miss is not a mistake until confirmed', () {
    test('one letter away is a near miss; different words are not', () {
      expect(isNearMiss('يعلم', 'يعلن'), isTrue);
      expect(isNearMiss('الرحمن', 'الرحمان'), isTrue);
      expect(isNearMiss('من', 'في'), isFalse, reason: 'short words');
      expect(isNearMiss('الله', 'الحمد'), isFalse);
    });

    test('a near miss counts as correct until the student confirms it', () {
      final check = checkRange(
        ayahs: [(ayah: 1, text: 'يعلم الله ما في السماوات')],
        transcript: 'يعلن الله ما في السماوات',
      );
      expect(check.doubts, {0});
      expect(check.statuses.first, WordResult.correct);
      expect(check.mistakes, 0);
      expect(check.accuracy, 1);

      expect(check.statusesWith(confirmed: {0}).first, WordResult.substituted);
      expect(check.accuracyWith(confirmed: {0}), lessThan(1));
      expect(check.perAyahWith(confirmed: {0})[1]![WordResult.substituted], 1);
    });

    test('a real substitution is never a doubt', () {
      final check = checkRange(
        ayahs: [(ayah: 1, text: 'الحمد لله رب العالمين')],
        transcript: 'الحمد لله رب الناس',
      );
      expect(check.doubts, isEmpty);
      expect(check.statuses.last, WordResult.substituted);
    });
  });
}
