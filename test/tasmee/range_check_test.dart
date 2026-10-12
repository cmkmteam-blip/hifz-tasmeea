import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/tasmee/ayah_check.dart';
import 'package:quran_memorization_helper/tasmee/word_align.dart';

final _ayahs = [
  (ayah: 5, text: 'إِذْ قَالَ يُوسُفُ لِأَبِيهِ'),
  (ayah: 6, text: 'قَالَ يَا بُنَيَّ لَا تَقْصُصْ'),
];

void main() {
  test('a whole range is one word stream with each word tagged by ayah', () {
    final c = checkRange(ayahs: _ayahs, transcript: '');
    expect(c.words.length, 4 + 5);
    expect(c.words.first.ayah, 5);
    expect(c.words.last.ayah, 6);
    expect(c.ayahs, [5, 6]);
  });

  test('a perfect range recitation is fully correct, per ayah', () {
    final heard = 'إذ قال يوسف لأبيه قال يا بني لا تقصص';
    final c = checkRange(ayahs: _ayahs, transcript: heard);
    expect(c.accuracy, 1);
    final per = c.perAyah();
    expect(per[5]![WordResult.correct], 4);
    expect(per[6]![WordResult.correct], 5);
  });

  test('a mistake is counted in the ayah where it happened', () {
    // "يوسف" replaced by a wrong word in ayah 5; ayah 6 untouched.
    final heard = 'إذ قال خالد لأبيه قال يا بني لا تقصص';
    final c = checkRange(ayahs: _ayahs, transcript: heard);
    final per = c.perAyah();
    expect(per[5]![WordResult.substituted], 1);
    expect(per[6]![WordResult.substituted], 0);
    expect(per[6]![WordResult.correct], 5);
  });

  test('stopping early leaves the rest of the range missing', () {
    final c = checkRange(ayahs: _ayahs, transcript: 'إذ قال يوسف لأبيه');
    expect(c.perAyah()[6]![WordResult.missing], 5);
  });

  test('a live mistake is announced only once the next words are correct', () {
    // Word 2 ("قال") is wrong, and words 3-5 follow correctly.
    final heard = 'إذ خالد يوسف لأبيه قال يا بني';
    final c = checkRange(ayahs: _ayahs, transcript: heard);
    final m = nextLiveMistake(c, announced: <int>{});
    expect(m, isNotNull);
    expect(m!.index, 1);
    expect(m.ayah, 5);
    expect(nextLiveMistake(c, announced: {1}), isNull);
  });

  test('the newest words are never announced (not yet heard)', () {
    // The mistake is the last word; nothing after it can confirm it.
    final heard = 'إذ قال يوسف لأبيه قال يا بني لا خالد';
    final c = checkRange(ayahs: _ayahs, transcript: heard);
    expect(nextLiveMistake(c, announced: <int>{}), isNull);
  });

  test("a dropped word is counted as missing", () {
    final c = checkRange(ayahs: _ayahs, transcript: 'إذ يوسف لأبيه قال يا بني لا تقصص');
    expect(c.ops.where((o) => o.result == WordResult.missing).length, 1);
  });
}
