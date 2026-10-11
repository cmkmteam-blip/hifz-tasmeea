import '../quran_data/quran_text.dart';
import 'groups.dart';

/// Arabic combining marks (harakat, Quranic signs): ignored when comparing
/// words, so a pause sign or a different vowel mark alone is no difference.
bool _isMark(int u) =>
    (u >= 0x064B && u <= 0x065F) ||
    u == 0x0670 ||
    (u >= 0x06D6 && u <= 0x06ED) ||
    (u >= 0x08D3 && u <= 0x08FF);

String normalizeWord(String w) => String.fromCharCodes(
  w.runes.where((u) => !_isMark(u) && u != 0x0640 && u != 0x200D),
);

/// Words of an ayah text (words are separated by U+200C in the bundled
/// text), without the ayah-end sign.
List<String> wordsOfText(String text) => [
  for (final w in text.split('‌'))
    if (w.trim().isNotEmpty && !w.contains('۝')) w.trim(),
];

/// Words of a span in the loaded mushaf text.
List<String> wordsOfSpan(AyahSpan s) => [
  for (final a in s.ayahs) ...wordsOfText(QuranText.instance.ayahText(a)),
];

/// Which words differ between [a] and [b]: the words outside their longest
/// common subsequence (compared without marks). PLAN 8.2.
(List<bool>, List<bool>) diffWords(List<String> a, List<String> b) {
  final na = [for (final w in a) normalizeWord(w)];
  final nb = [for (final w in b) normalizeWord(w)];
  final n = na.length, m = nb.length;
  // lcs[i][j] = LCS length of na[i..] and nb[j..].
  final lcs = List.generate(n + 1, (_) => List<int>.filled(m + 1, 0));
  for (var i = n - 1; i >= 0; i--) {
    for (var j = m - 1; j >= 0; j--) {
      lcs[i][j] =
          na[i] == nb[j]
              ? lcs[i + 1][j + 1] + 1
              : (lcs[i + 1][j] >= lcs[i][j + 1]
                  ? lcs[i + 1][j]
                  : lcs[i][j + 1]);
    }
  }
  final da = List<bool>.filled(n, true), db = List<bool>.filled(m, true);
  var i = 0, j = 0;
  while (i < n && j < m) {
    if (na[i] == nb[j]) {
      da[i] = false;
      db[j] = false;
      i++;
      j++;
    } else if (lcs[i + 1][j] >= lcs[i][j + 1]) {
      i++;
    } else {
      j++;
    }
  }
  return (da, db);
}

/// Number of leading words [a] and [b] share (compared without marks).
int commonPrefix(List<String> a, List<String> b) {
  var k = 0;
  while (k < a.length &&
      k < b.length &&
      normalizeWord(a[k]) == normalizeWord(b[k])) {
    k++;
  }
  return k;
}
