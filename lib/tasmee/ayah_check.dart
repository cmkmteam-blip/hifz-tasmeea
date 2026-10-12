import 'arabic_normalize.dart';
import 'word_align.dart';

/// The result of checking one recited ayah against its text (PLAN 11.6).
class AyahCheck {
  const AyahCheck({required this.reference, required this.ops});

  /// The mushaf words of the ayah, in order.
  final List<String> reference;

  /// Word-level alignment, reference order with insertions in place.
  final List<WordOp> ops;

  /// Share of reference words recited correctly, 0–1.
  double get accuracy => WordAlign.accuracy(ops, reference.length);

  /// Mistakes that count (missing, substituted, inserted).
  int get mistakes => WordAlign.mistakes(ops);

  int count(WordResult r) => ops.where((o) => o.result == r).length;
}

/// Aligns what the recognizer heard with the ayah the student chose.
/// Pure; tested. The recognizer's output is diacritized and space-separated;
/// both sides go through [ArabicNormalize] inside [WordAlign].
AyahCheck checkAyah({required String ayahText, required String transcript}) {
  final reference = ArabicNormalize.words(ayahText);
  final heard = [
    for (final w in transcript.split(RegExp(r'\s+')))
      if (w.trim().isNotEmpty) w.trim(),
  ];
  return AyahCheck(
    reference: reference,
    ops: WordAlign.align(reference, heard),
  );
}

/// One reference word of a range, with the ayah it belongs to.
class RangeWord {
  const RangeWord(this.word, this.ayah);

  final String word;

  /// The ayah number inside its surah (1-based).
  final int ayah;
}

/// A recitation of several ayahs checked as one stream of words (PLAN 11.6).
/// The student recites a whole range without seeing it, so the words are
/// aligned as one sequence and then reported per ayah.
class RangeCheck {
  const RangeCheck({required this.words, required this.ops});

  final List<RangeWord> words;

  /// Word-level alignment against [words] (see [WordAlign]).
  final List<WordOp> ops;

  /// Share of reference words recited correctly, 0–1 (insertions count
  /// against it, as in [WordAlign.accuracy]).
  double get accuracy => WordAlign.accuracy(ops, words.length);

  /// Ayah numbers in the range, in order.
  List<int> get ayahs => {for (final w in words) w.ayah}.toList();

  /// Status of every reference word (insertions are not reference words).
  List<WordResult?> get statuses {
    final out = List<WordResult?>.filled(words.length, null);
    for (final op in ops) {
      if (op.result == WordResult.inserted) continue;
      if (op.ref < out.length) out[op.ref] = op.result;
    }
    return out;
  }

  /// Per ayah: counts of correct, missing, substituted and inserted words.
  Map<int, Map<WordResult, int>> perAyah() {
    final out = <int, Map<WordResult, int>>{
      for (final a in ayahs) a: {for (final r in WordResult.values) r: 0},
    };
    for (final op in ops) {
      final at = op.ref < words.length ? op.ref : words.length - 1;
      if (at < 0) continue;
      out[words[at].ayah]![op.result] = out[words[at].ayah]![op.result]! + 1;
    }
    return out;
  }
}

/// Checks [transcript] against the words of [ayahs] (number and text each).
RangeCheck checkRange({
  required List<({int ayah, String text})> ayahs,
  required String transcript,
}) {
  final words = [
    for (final a in ayahs)
      for (final w in ArabicNormalize.words(a.text)) RangeWord(w, a.ayah),
  ];
  final heard = [
    for (final w in transcript.split(RegExp(r'\s+')))
      if (w.trim().isNotEmpty) w.trim(),
  ];
  final ops = WordAlign.align([for (final w in words) w.word], heard);
  return RangeCheck(words: words, ops: ops);
}

/// A mistake that is safe to announce while the student is still reciting:
/// a word that is wrong or missing, followed by at least [after] words that
/// were recited correctly. The last words of a partial recording are never
/// announced, because the recognizer has not heard them yet.
class LiveMistake {
  const LiveMistake(this.index, this.word, this.ayah, this.result);

  /// Index in [RangeCheck.words].
  final int index;
  final String word;
  final int ayah;
  final WordResult result;
}

/// The first announceable mistake whose index is not in [announced], or null.
LiveMistake? nextLiveMistake(
  RangeCheck check, {
  required Set<int> announced,
  int after = 3,
}) {
  final st = check.statuses;
  for (var i = 0; i < st.length; i++) {
    final s = st[i];
    if (s != WordResult.missing && s != WordResult.substituted) continue;
    if (announced.contains(i)) continue;
    if (i + after >= st.length) continue;
    var clean = true;
    for (var k = 1; k <= after; k++) {
      if (st[i + k] != WordResult.correct) {
        clean = false;
        break;
      }
    }
    if (!clean) continue;
    return LiveMistake(i, check.words[i].word, check.words[i].ayah, s!);
  }
  return null;
}
