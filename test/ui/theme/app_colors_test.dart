import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/ui/theme/app_colors.dart';

void main() {
  // PLAN 4.8: text contrast >= 4.5:1.
  const textOk = 4.5;

  for (final (name, c) in [
    ('paper', AppColors.paper),
    ('night', AppColors.night),
    ('sepia', AppColors.sepia),
  ]) {
    group(name, () {
      for (final bg in [c.background, c.surface, c.surfaceAlt]) {
        test('ink and inkMuted are readable on $bg', () {
          expect(contrastRatio(c.ink, bg), greaterThanOrEqualTo(textOk));
          expect(contrastRatio(c.inkMuted, bg), greaterThanOrEqualTo(textOk));
        });
      }
      test('primary works as text and as a button fill', () {
        expect(
          contrastRatio(c.primary, c.surface),
          greaterThanOrEqualTo(textOk),
        );
        expect(
          contrastRatio(c.onPrimary, c.primary),
          greaterThanOrEqualTo(textOk),
        );
      });
      test('word-state colors used as text are readable on surface', () {
        for (final s in [c.correct, c.mistake, c.mutashabih, c.hint]) {
          expect(contrastRatio(s, c.surface), greaterThanOrEqualTo(textOk));
        }
      });
    });
  }

  test('night: every semantic color reaches 4.5:1 (PLAN 3.2)', () {
    const c = AppColors.night;
    for (final s in [
      c.correct,
      c.mistake,
      c.hesitation,
      c.mutashabih,
      c.hint,
      c.accent,
    ]) {
      expect(contrastRatio(s, c.surface), greaterThanOrEqualTo(textOk));
    }
  });
}
