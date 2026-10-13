import 'package:flutter_test/flutter_test.dart';
import 'package:quran_memorization_helper/tasmee/listen_plan.dart';

void main() {
  test('each ayah repeats in place, then the whole range again', () {
    final p = listenPlan(ayahs: [1, 2], repeatEach: 2, repeatRange: 2);
    expect(p.length, 2 * 2 * 2);
    expect(
      [for (final s in p) (s.ayah, s.round, s.repeat)],
      [
        (1, 1, 1), (1, 1, 2), (2, 1, 1), (2, 1, 2),
        (1, 2, 1), (1, 2, 2), (2, 2, 1), (2, 2, 2),
      ],
    );
  });

  test('a pause comes only after the last repeat of each ayah', () {
    final p = listenPlan(ayahs: [5, 6], repeatEach: 3, repeatRange: 1);
    final pauses = [for (final s in p) if (s.pauseAfter) s.ayah];
    expect(pauses, [5, 6]);
    expect(p.where((s) => s.pauseAfter).length, 2);
  });

  test('counts below one are treated as one', () {
    final p = listenPlan(ayahs: [1], repeatEach: 0, repeatRange: 0);
    expect(p.length, 1);
  });

  test('no ayahs means nothing to play', () {
    expect(listenPlan(ayahs: const [], repeatEach: 3, repeatRange: 2), isEmpty);
  });
}
