import 'dart:math';

import '../quran_data/surahs.dart';

/// How an ayah is cued in the surah test (PLAN 7.8).
enum SurahTestCue { none, firstWord, previous }

/// Which part of the surah the test samples from (PLAN 11d: surah splitting).
/// Halves split the ayah count: the first half takes the extra ayah of an odd count.
enum SurahPart { whole, firstHalf, secondHalf }

/// What the user said after reciting an ayah of the test.
enum SurahTestAnswer { mistake, hint, mastered }

/// The random surah test (PLAN 7.8). Pure; tested.
abstract final class SurahTest {
  /// The 0-based ayah range [from, to) of [part] in a surah of [n] ayahs.
  static (int, int) rangeOf(int n, SurahPart part) {
    final half = (n + 1) ~/ 2;
    return switch (part) {
      SurahPart.whole => (0, n),
      SurahPart.firstHalf => (0, half),
      SurahPart.secondHalf => (half, n),
    };
  }

  /// Up to [count] distinct random ayahs of [surahIdx] (0-based), as
  /// absolute indexes in mushaf order, from [part] of the surah.
  static List<int> pick(
    int surahIdx,
    int count, {
    Random? random,
    SurahPart part = SurahPart.whole,
  }) {
    final n = surahDataForIdx(surahIdx).ayahCount;
    final (from, to) = rangeOf(n, part);
    final all = [
      for (var a = from; a < to; a++) toAbsoluteAyahOffset(surahIdx, a),
    ]..shuffle(random ?? Random());
    return all.take(count).toList()..sort();
  }

  /// The ayahs to add to the review: those answered "made a mistake".
  static List<int> weak(Map<int, SurahTestAnswer> answers) => [
    for (final e in answers.entries)
      if (e.value == SurahTestAnswer.mistake) e.key,
  ]..sort();

  static int mastered(Map<int, SurahTestAnswer> answers) =>
      answers.values.where((a) => a == SurahTestAnswer.mastered).length;
}
