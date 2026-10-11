/// Arabic text normalization for comparing a recitation with the mushaf
/// (PLAN 11.6.1). Pure; tested.
///
/// Both sides go through [normalize]: the recognizer's diacritized imlaei
/// output and the mushaf's words (the bundled Tanzil "simple" text, which
/// matches the Uthmani layout word for word in all 6236 ayahs, NOTES M9).
abstract final class ArabicNormalize {
  static final _marks = RegExp('[ؐ-ًؚ-ٰٟۖ-ۭـ‌‍]');

  /// Without diacritics, Quranic marks or tatweel; alef and hamza forms
  /// unified, ta marbuta → ha, alef maqsura → ya.
  static String normalize(String word) {
    var s = word.replaceAll(_marks, '');
    s = s
        .replaceAll(RegExp('[أإآٱ]'), 'ا')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه');
    return s.trim();
  }

  /// [normalize] without any alef: absorbs the dagger-alef spellings that
  /// differ between scripts («الرحمان» / «الرحمن», «ذالك» / «ذلك»).
  static String skeleton(String word) => normalize(word).replaceAll('ا', '');

  /// Words of a text, without ayah-end signs and numbers. The mushaf texts
  /// separate words with zero-width non-joiners (a word may contain a
  /// space there); other text is split on spaces.
  static List<String> words(String text) => [
    for (final w in text.split(
      text.contains('\u200C') ? RegExp('\u200C+') : RegExp(r'\s+'),
    ))
      if (w.trim().isNotEmpty &&
          !w.contains('\u06DD') &&
          !RegExp(r'^[0-9\u0660-\u0669]+$').hasMatch(w.trim()))
        w.trim(),
  ];

  /// Whether two words are the same word as recited: equal skeletons. No
  /// looser tolerance: one letter often separates two different words
  /// («العالمين» / «الظالمين»).
  static bool same(String a, String b) => skeleton(a) == skeleton(b);

  /// Levenshtein distance between code-unit strings.
  static int editDistance(String a, String b) {
    if (a == b) return 0;
    var prev = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final cur = List<int>.filled(b.length + 1, 0)..[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
        cur[j] = [
          prev[j] + 1,
          cur[j - 1] + 1,
          prev[j - 1] + cost,
        ].reduce((p, q) => p < q ? p : q);
      }
      prev = cur;
    }
    return prev[b.length];
  }
}
