import 'dart:math';

/// The random recitation on Today (PLAN 11b): pick a surah that has audio in
/// the bundled reciter. Surahs are 1-based here, like the audio index.
/// Pure; tested in test/tasmee/random_recitation_test.dart.
abstract final class RandomRecitation {
  /// A random surah (1..114) with at least one ayah in [present] (keys are
  /// `surah * 1000 + ayah`, as [BundledAudio.load] returns). Never [avoid]
  /// when another choice exists. Null when no surah has audio.
  static int? pickSurah(
    Set<int> present, {
    Random? random,
    int? avoid,
  }) {
    final withAudio = {for (final k in present) k ~/ 1000}.toList()..sort();
    var choices = withAudio.where((s) => s != avoid).toList();
    if (choices.isEmpty) choices = withAudio;
    if (choices.isEmpty) return null;
    return choices[(random ?? Random()).nextInt(choices.length)];
  }

  /// The ayahs of [surah] (1-based) that have audio, in order.
  static List<int> ayahsOf(Set<int> present, int surah) => [
    for (final k in present)
      if (k ~/ 1000 == surah) k % 1000,
  ]..sort();
}
