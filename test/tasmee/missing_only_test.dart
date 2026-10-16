import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/tasmee/ayah_check.dart';
import 'package:quran_memorization_helper/tasmee/word_align.dart';

void main() {
  const ayahs = [(ayah: 1, text: 'قل هو الله احد')];

  test('a wrong word is not a mistake in missing-only mode', () {
    final c = checkRange(
      ayahs: ayahs,
      transcript: 'قل هو الله واحد',
      missingOnly: true,
    );
    expect(c.mistakes, 0);
    expect(c.statuses.every((s) => s == WordResult.correct), isTrue);
  });

  test('an extra word is not a mistake in missing-only mode', () {
    final c = checkRange(
      ayahs: ayahs,
      transcript: 'قل هو الله يا احد',
      missingOnly: true,
    );
    expect(c.mistakes, 0);
  });

  test('a left-out word is still a mistake in missing-only mode', () {
    final c = checkRange(
      ayahs: ayahs,
      transcript: 'قل هو احد',
      missingOnly: true,
    );
    expect(c.mistakes, 1);
    expect(c.statuses[2], WordResult.missing);
  });

  test('default mode still counts a wrong word', () {
    final c = checkRange(ayahs: ayahs, transcript: 'قل هو الله يا احد');
    expect(c.mistakes, greaterThan(0));
  });
}
