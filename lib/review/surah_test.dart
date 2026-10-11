import 'dart:math';

import '../quran_data/surahs.dart';

/// How an ayah is cued in the surah test (PLAN 7.8).
enum SurahTestCue { none, firstWord, previous }

/// What the user said after reciting an ayah of the test.
enum SurahTestAnswer { mistake, hint, mastered }

/// The random surah test (PLAN 7.8). Pure; tested.
abstract final class SurahTest {
  /// Up to [count] distinct random ayahs of [surahIdx] (0-based), as
  /// absolute indexes in mushaf order.
  static List<int> pick(int surahIdx, int count, {Random? random}) {
    final n = surahDataForIdx(surahIdx).ayahCount;
    final all = [for (var a = 0; a < n; a++) toAbsoluteAyahOffset(surahIdx, a)]
      ..shuffle(random ?? Random());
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
